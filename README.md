# Conchy Packages

Build the Conchy OS desktop from package recipes. [Void Linux templates](srcpkgs) target x86_64 glibc. [Arch Linux recipes](arch/README.md) are maintained separately.

[Conchy OS](https://github.com/conchy-os/conchy-os) · [Updater](https://github.com/conchy-os/conchy-pkg) · [Developer tools](https://github.com/conchy-os/conchy-dev) · [Installer](https://github.com/conchy-os/conchy-install)

## Start with a metapackage

| Recipe | What it brings in |
| --- | --- |
| [conchy-base](srcpkgs/conchy-base/template) | Base system packages |
| [conchy-de](srcpkgs/conchy-de/template) | Wayland desktop services |
| [conchy-desktop](srcpkgs/conchy-desktop/template) | Desktop applications, fonts, tools and file associations |
| [conchy-laptop](srcpkgs/conchy-laptop/template) | Power profiles, battery, fingerprint and backlight support |

For a local component override, use [Conchy Dev](https://github.com/conchy-os/conchy-dev). For a clean build, follow the [XBPS workflow](.github/workflows/build.yml).

### Performance on external power

The Void `conchy-laptop` package enables [conchy-performance](srcpkgs/conchy-laptop/files/performance) through `conchy-system`. It follows the active profile and UPower's battery status on the system bus. It never selects a profile, inspects running games or changes CPU affinity.

While Performance is selected on external power, it requests zero wake latency on local PCIe NVMe controllers with a positive latency tolerance. This can increase power use and drive temperature. With active disk swap it enables zswap when available and lowers the kernel's default swappiness from 60 to 10. It leaves custom swappiness values and systems using zram alone. It never cycles swap or flushes caches.

Switching profiles, unplugging, losing a power service or stopping the helper restores the values it changed, unless another tool has since changed them. Existing compressed pages can remain in RAM after zswap is disabled. To opt out, set `service "conchy-performance" enabled=false` in a local override under `/etc/conchy/system.d/` and run `conchy-system apply`.

## Selected components

| Package | Upstream Source | Notes |
|---|---|---|
| `conchy-config` | `conchy-os/conchy-config` | `org.conchy.Config` KDL daemon and CLI |
| `conchy-wm` | `conchy-os/conchy-wm` + `conchy-os/smithay` | Scrollable-tiling Wayland compositor, completions, `default-config.kdl` |
| `conchy-shell` | `conchy-os/conchy-shell` (+ sibling crates) | GPUI shell, polkit agent, control center, `ShellHost` |
| `conchy-session` | `conchy-os/conchy-session` + `conchy-config` | Session supervisor + `/usr/share/wayland-sessions/conchy.desktop` |
| `xdg-desktop-portal-conchy` | `conchy-os/conchy-portal` + `conchy-config` | Portal daemon in `/usr/libexec`, `.portal`, `conchy-portals.conf`, D-Bus `.service` files |
| `conchy-files` | `conchy-os/conchy-files` + `conchy-config` + `conchy-portal` | File manager, `.desktop`, `org.freedesktop.FileManager1.service` |
| `conchy-view` | `conchy-os/conchy-view` + `conchy-shell` | Image viewer including AVIF, JPEG XL and camera RAW |
| `conchy-draw` | [`conchy-os/conchy-draw`](https://github.com/conchy-os/conchy-draw) + `conchy-shell` | Native GPUI drawing editor, default handler for .excalidraw |
| `conchy-play` | `conchy-os/conchy-play` + `conchy-shell` + `rpv` | Video player for MP4, M4V, MOV, MKV and WebM with Vulkan Video, Intel VA-API and software decoding |
| `conchy-shot` | `conchy-os/conchy-shot` | Screenshot and annotation utility |
| `conchy-lock` | `conchy-os/conchy-lock` | `ext-session-lock-v1` locker + `/etc/pam.d/conchy-lock` |
| `conchy-vpnx` | `conchy-os/conchy-vpnx` | `conchy-vpnxd`, `conchy-vpnx`, `conchy-vpnx-tun`, D-Bus & runit helpers |
| `mihomo` | `MetaCubeX/mihomo` | Proxy kernel with `INSTALL` capability-reapply hook |

---

## Rolling Release Metadata

Conchy OS is a **continuous rolling release** with no semantic version numbers:

- Date-based versions use `YYYYMMDD`, an optional same-day counter and source revision metadata. Packaging-only rebuilds increment `revision`.
- Upstream commit hashes are pinned via `_commit`, recorded in `short_desc`, and written to `/usr/share/conchy/build-info/<pkgname>`

---

## Building Locally with `xbps-src`

Copy `srcpkgs/*` into a `void-packages` checkout and build in dependency order (leaf packages first, then `conchy-vpnx`, `xdg-desktop-portal-conchy`, and `conchy-session`):

```sh
cp -a srcpkgs/* /path/to/void-packages/srcpkgs/
cd /path/to/void-packages

for pkg in \
  conchy-config \
  conchy-lock \
  conchy-shot \
  mihomo \
  conchy-vpnx \
  conchy-files \
  conchy-view \
  conchy-draw \
  conchy-play \
  conchy-wm \
  conchy-shell \
  xdg-desktop-portal-conchy \
  conchy-session
do
  ./xbps-src -Q pkg "$pkg"
done
```

Install from the generated local repository onto a clean Void Linux system:

```sh
xbps-install --repository=/path/to/void-packages/hostdir/binpkgs \
  conchy-session conchy-lock conchy-shot xdg-desktop-portal-conchy conchy-vpnx conchy-files conchy-view conchy-play conchy-draw
```

## Desktop media defaults on Void

`conchy-desktop` installs Conchy View and Conchy Play. FFplay, already pulled in by the recording stack via FFmpeg, handles standalone audio and legacy video containers. Its desktop entry is hidden from the launcher. HEIC and HEIF are left to an installed capable viewer.

Upgrades keep manually installed players and per-user MIME preferences. If XBPS preserves a modified `/etc/xdg/mimeapps.list`, merge the media section from the new configuration supplied by XBPS. Before removing unused players, check their reverse dependencies with `xbps-query -X`.
