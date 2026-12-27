use super::*;
use tempfile::{TempDir, tempdir};

const VM: &str = "proc/sys/vm/swappiness";
const ZSWAP: &str = "sys/module/zswap/parameters/enabled";
const SSD: &str = "sys/class/nvme/nvme0/power/pm_qos_latency_tolerance_us";

fn put(root: &Path, key: &str, value: &str) {
    let path = root.join(key);
    fs::create_dir_all(path.parent().unwrap()).unwrap();
    fs::write(path, value).unwrap();
}

fn fixture() -> TempDir {
    let root = tempdir().unwrap();
    put(
        root.path(),
        "proc/swaps",
        "Filename Type Size Used Priority\n/swap file 128 0 -1\n",
    );
    put(root.path(), VM, "60");
    put(root.path(), ZSWAP, "N");
    put(root.path(), SSD, "100000");
    put(root.path(), "sys/class/nvme/nvme0/transport", "pcie");
    root
}

fn check(root: &Path, expected: [&str; 3]) {
    for (name, value) in [VM, ZSWAP, SSD].into_iter().zip(expected) {
        assert_eq!(read(&root.join(name)).as_deref(), Some(value), "{name}");
    }
}

#[test]
fn profile_and_power_matrix() {
    for profile in ["balanced", "power-saver", "performance", "unknown"] {
        assert!(!active(profile, true));
        assert_eq!(active(profile, false), profile == "performance");
    }
}

#[test]
fn repeated_signals_and_unplug_restore_originals() {
    let tmp = fixture();
    let root = tmp.path();
    let mut settings = Settings::default();
    for _ in 0..2 {
        settings.reconcile(root, true);
        settings.reconcile(root, true);
        check(root, ["10", "Y", "0"]);
        settings.reconcile(root, false);
        check(root, ["60", "N", "100000"]);
        assert!(settings.original.is_empty());
    }
}

#[test]
fn no_swap_zram_or_mixed_swap_preserves_memory_policy() {
    let tmp = fixture();
    let root = tmp.path();
    let mut settings = Settings::default();
    for devices in ["", "/dev/zram0", "/swap\n/dev/zram1"] {
        put(root, "proc/swaps", &format!("Filename\n{devices}"));
        settings.reconcile(root, true);
        check(root, ["60", "N", "0"]);
    }
}

#[test]
fn keep_existing_and_concurrent_admin_settings() {
    let tmp = fixture();
    let root = tmp.path();
    put(root, VM, "5");
    put(root, ZSWAP, "Y");
    let mut settings = Settings::default();
    settings.reconcile(root, true);
    check(root, ["5", "Y", "0"]);
    put(root, SSD, "250");
    settings.reconcile(root, true);
    settings.reconcile(root, false);
    check(root, ["5", "Y", "250"]);
}

#[test]
fn skip_missing_features_and_remote_controllers() {
    let tmp = fixture();
    let root = tmp.path();
    fs::remove_file(root.join(ZSWAP)).unwrap();
    put(root, "sys/class/nvme/nvme0/transport", "tcp");
    let mut settings = Settings::default();
    settings.reconcile(root, true);
    assert_eq!(read(&root.join(SSD)).unwrap(), "100000");
    assert!(!root.join(ZSWAP).exists());
    assert_eq!(read(&root.join(VM)).unwrap(), "10");
    put(root, "sys/class/nvme/nvme0/transport", "pcie");
    settings.reconcile(root, true);
    assert_eq!(read(&root.join(SSD)).unwrap(), "0");
    fs::remove_file(root.join(SSD)).unwrap();
    settings.reconcile(root, false);
    assert!(!root.join(SSD).exists());
}

#[test]
fn stop_and_profile_service_loss_restore_settings() {
    let tmp = fixture();
    let root = tmp.path();
    let mut settings = Settings::default();
    settings.reconcile(root, true);
    drop(settings);
    check(root, ["60", "N", "100000"]);
}
