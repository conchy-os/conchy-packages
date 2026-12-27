//! Apply reversible memory and storage settings to the AC performance profile.
use dbus::blocking::{Connection, stdintf::org_freedesktop_dbus::Properties};
use signal_hook::{consts::TERM_SIGNALS, flag};
use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::sync::{
    Arc,
    atomic::{AtomicBool, Ordering},
};
use std::time::{Duration, Instant};

const POWER: &str = "org.freedesktop.UPower";
const PROFILE: &str = "org.freedesktop.UPower.PowerProfiles";
const POWER_PATH: &str = "/org/freedesktop/UPower";
const PROFILE_PATH: &str = "/org/freedesktop/UPower/PowerProfiles";
const TIMEOUT: Duration = Duration::from_secs(2);

fn active(profile: &str, on_battery: bool) -> bool {
    profile == "performance" && !on_battery
}

fn enabled(bus: &Connection) -> Result<bool, dbus::Error> {
    let profile: String = bus
        .with_proxy(PROFILE, PROFILE_PATH, TIMEOUT)
        .get(PROFILE, "ActiveProfile")?;
    let battery: bool = bus
        .with_proxy(POWER, POWER_PATH, TIMEOUT)
        .get(POWER, "OnBattery")?;
    Ok(active(&profile, battery))
}

fn read(path: &Path) -> Option<String> {
    fs::read_to_string(path).ok().map(|s| s.trim().to_owned())
}

fn disk_swap(root: &Path) -> bool {
    let Some(table) = read(&root.join("proc/swaps")) else {
        return false;
    };
    let mut found = false;
    for device in table
        .lines()
        .skip(1)
        .filter_map(|line| line.split_whitespace().next())
    {
        // Leave zram and mixed priority setups under the administrator's control.
        if device.starts_with("/dev/zram") {
            return false;
        }
        found = true;
    }
    found
}

#[derive(Default)]
struct Settings {
    // Record only successful changes, once per profile activation.
    original: BTreeMap<PathBuf, (String, &'static str)>,
}

impl Settings {
    fn set(&mut self, path: PathBuf, value: &'static str, eligible: impl FnOnce(&str) -> bool) {
        let Some(old) = read(&path) else { return };
        if old == value || self.original.contains_key(&path) || !eligible(&old) {
            return;
        }
        match fs::write(&path, value) {
            Ok(()) => {
                self.original.insert(path, (old, value));
            }
            Err(err) => eprintln!("Cannot set {}: {err}", path.display()),
        }
    }

    fn reconcile(&mut self, root: &Path, performance: bool) {
        let memory = performance && disk_swap(root);
        self.original.retain(|path, (old, applied)| {
            if performance && (memory || path.starts_with(root.join("sys/class/nvme"))) {
                return path.exists();
            }
            // Respect changes made by another tool while Performance was active.
            if read(path).as_deref() == Some(*applied)
                && let Err(err) = fs::write(path, old)
            {
                eprintln!("Cannot restore {}: {err}", path.display());
                return true;
            }
            false
        });
        if !performance {
            return;
        }
        if memory {
            self.set(
                root.join("sys/module/zswap/parameters/enabled"),
                "Y",
                |old| old == "N",
            );
            self.set(root.join("proc/sys/vm/swappiness"), "10", |old| old == "60");
        }
        let Ok(drives) = fs::read_dir(root.join("sys/class/nvme")) else {
            return;
        };
        for drive in drives.flatten() {
            if read(&drive.path().join("transport")).as_deref() == Some("pcie") {
                self.set(
                    drive.path().join("power/pm_qos_latency_tolerance_us"),
                    "0",
                    |old| old.parse::<u32>().is_ok_and(|n| n > 0),
                );
            }
        }
    }
}

impl Drop for Settings {
    fn drop(&mut self) {
        self.reconcile(Path::new("/"), false);
    }
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let stop = Arc::new(AtomicBool::new(false));
    for &sig in TERM_SIGNALS {
        flag::register(sig, stop.clone())?;
    }
    let bus = Connection::new_system()?;
    for (name, path) in [(POWER, POWER_PATH), (PROFILE, PROFILE_PATH)] {
        bus.add_match_no_cb(&format!(
            "type='signal',sender='{name}',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',path='{path}'"
        ))?;
        bus.add_match_no_cb(&format!(
            "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='{name}'"
        ))?;
    }
    bus.add_match_no_cb("type='signal',sender='org.freedesktop.login1',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'")?;
    let mut settings = Settings::default();
    while !stop.load(Ordering::Relaxed) {
        // Always query both authorities. A missing provider means we must release the settings.
        let state = enabled(&bus);
        settings.reconcile(Path::new("/"), matches!(state, Ok(true)));
        let retry = if let Err(err) = state {
            eprintln!("Power state unavailable: {err}");
            Duration::from_secs(5)
        } else {
            // Periodically discover hotplugged controllers and new swap devices.
            Duration::from_secs(60)
        };
        let start = Instant::now();
        while !stop.load(Ordering::Relaxed) && start.elapsed() < retry {
            if bus.process(Duration::from_secs(1))? {
                break;
            }
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests;
