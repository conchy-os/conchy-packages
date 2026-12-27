# Conchy OS for Arch Linux (`arch/`)

Arch Linux packaging for **Conchy OS** (decision **D8**): Conchy OS publishes **both** a pre-built `pacman` binary repository hosted on GitHub Pages **and** `-git` `PKGBUILD`s for the Arch User Repository (AUR).

> **Note:** Void Linux (`glibc`) remains Conchy OS's primary target (`srcpkgs/`). Arch Linux (`systemd`, `pacman`) is supported as a secondary target.

---

## Option 1: Pre-built `[conchy]` Pacman Repository (Recommended)

Add the `[conchy]` repository to `/etc/pacman.conf`:

```ini
[conchy]
SigLevel = Optional TrustAll
Server = https://conchy-os.github.io/conchy-packages/arch/$arch
```

Then refresh package databases and install the desktop stack:

```sh
sudo pacman -Syu conchy-desktop
```

Optional profiles:

```sh
# Laptop power profiles (power-profiles-daemon, upower, fprintd, brightnessctl)
sudo pacman -S conchy-laptop

# Gaming (requires [multilib] enabled in /etc/pacman.conf)
sudo pacman -S conchy-gaming
```

`conchy-desktop` automatically pulls in `snap-pac`, `snapper`, and `conchy-snap-boot` so every `pacman` upgrade creates a Btrfs pre/post snapshot bootable from Limine.

---

## Option 2: Building from AUR (`-git` Packages)

Every first-party Conchy OS component is packaged as `<pkgname>-git` with `provides=('<pkgname>')` and `conflicts=('<pkgname>')`, so metapackages resolve seamlessly against either the `[conchy]` repo or AUR builds.

Install with an AUR helper (`paru` or `yay`):

```sh
paru -S conchy-desktop
```

Or build an individual component locally from this repository:

```sh
cd arch/conchy-wm-git
makepkg -si
```

---

## Rolling Versioning

Conchy OS has no semantic release numbers. All `-git` PKGBUILDs compute a rolling date-based version via `pkgver()`:

```text
YYYYMMDD.r<commit_count>.<short_sha>
```

Every installed package records its exact upstream commit and build date in `/usr/share/conchy/build-info/<pkgname>`.

---

## Package List

### Components (`-git`)

- `conchy-config-git` — Reactive KDL configuration daemon and CLI
- `conchy-system-git` — Declarative system state and migration runner
- `conchy-snap-boot-git` — Limine Btrfs snapshot boot generator
- `conchy-pkg-git` — Unified update orchestrator and polkit helper
- `conchy-dev-git` — Developer local-override workflow CLI
- `conchy-install-git` — Interactive TUI and unattended installer
- `conchy-doctor-git` — System diagnostics and redacted bug-report collector
- `conchy-lock-git` — Wayland `ext-session-lock` screen locker
- `conchy-greet-git` — Wayland layer-shell greeter for `greetd`
- `conchy-idle-git` — Idle management and pre-sleep locking daemon
- `conchy-shot-git` — Wayland screenshot and annotation tool
- `conchy-draw-git` — Native drawing editor with Excalidraw support
- `conchy-rec-git` — Wayland PipeWire screen recorder CLI
- `conchy-winrun-git` — Windows application and Wine/Proton prefix launcher
- `conchy-skill-git` — Agent skill and desktop automation CLI
- `conchy-vpnx-git` — Mihomo-based VPN client and D-Bus daemon
- `xdg-desktop-portal-conchy-git` — XDG desktop portal backend
- `conchy-files-git` — GPUI file manager and disk analyzer
- `conchy-wm-git` — Scrollable-tiling Wayland compositor
- `conchy-shell-git` — GPUI Wayland desktop shell and control center
- `conchy-session-git` — Wayland user session orchestrator

### Metapackages

- `conchy-base` — Core Wayland compositor, session stack, audio, and networking
- `conchy-desktop` — Full desktop environment + `snap-pac` snapshot-on-upgrade
- `conchy-gaming` — Steam, 32-bit Vulkan/Mesa, Wine/Winetricks, MangoHud, GameMode, Gamescope + sysctl/ulimit tuning
- `conchy-laptop` — `power-profiles-daemon`, `upower`, `fprintd`, `libfprint`, `brightnessctl` (conflicts with `tlp`)

---

## Generating `.SRCINFO` for AUR Publishing

```sh
for dir in arch/*/; do
    (cd "$dir" && makepkg --printsrcinfo > .SRCINFO)
done
```
