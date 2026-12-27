# Conchy desktop packages for Arch Linux

[Conchy Packages](../README.md) · [Void templates](../srcpkgs) · [Arch build workflow](../.github/workflows/arch-build.yml)

Arch Linux is a secondary target. Each directory contains a PKGBUILD for a component or a metapackage. Start with [conchy-desktop](conchy-desktop/PKGBUILD) to see the desktop dependencies or [conchy-wm-git](conchy-wm-git/PKGBUILD) for a single component.

## Build one package

Review its PKGBUILD, then run the following from the root of this repository in an Arch build environment.

```sh
cd arch/conchy-wm-git
makepkg -s
```

## Binary packages and AUR submissions

The build workflow targets `https://conchy-os.github.io/conchy-packages/arch/$arch`. Check that the repository is available for your architecture and verify its signing configuration before using it. The recipes here can also be used to prepare AUR submissions.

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
