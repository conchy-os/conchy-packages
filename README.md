# conchy-packages

Official package build definitions for **Conchy OS**:

- **Void Linux (`xbps-src` templates — Primary):** Package templates under `srcpkgs/` targeting Void Linux **`glibc`** (`x86_64` only; no `musl` builds).
- **Arch Linux (`PKGBUILD`s — Planned Secondary Target):** Future `arch/<pkg>/PKGBUILD` recipes for installing Conchy OS components on Arch-based distributions (roadmap task `1.3.1`).

> **Status:** Repository initialized. `srcpkgs/` templates and local/CI package builds will be populated in roadmap task [`1.2.1`](https://github.com/conchy-os/conchy-os/blob/main/docs/roadmap.html).

---

## Rolling Release Versioning (`YYYYMMDD`)

Conchy OS is a **continuous rolling release** with no semantic release numbers (roadmap `1.2.2`):

- `version=YYYYMMDD` (date of the build, e.g. `20261126`)
- `version=YYYYMMDD.1` (if a second update is published on the same day)
- `revision` is incremented for template/packaging-only rebuilds without upstream source changes
- Every package records the upstream short git commit hash in its package metadata and `/usr/share/conchy/build-info`

---

## Planned Package Layout & Roadmap

1. **Component Templates (`srcpkgs/`, roadmap `1.2.1`):**
   - `conchy-wm`, `conchy-shell`, `conchy-session`, `conchy-config`, `xdg-desktop-portal-conchy` (`conchy-portal`), `conchy-files`, `conchy-shot`, `conchy-lock`, `conchy-vpnx` (+ `mihomo`), and the Wayland session entry `/usr/share/wayland-sessions/conchy.desktop`.
   - Initial drafts to migrate and validate live in `conchy-portal/packaging/void/`, `conchy-vpnx/packaging/void/`, and `conchy-lock/packaging/pam.d/`.
2. **Metapackages (roadmap `1.2.3`):**
   - `conchy-base` and `conchy-desktop` (plus future profile metapackages `conchy-gaming`, `conchy-laptop`, `conchy-dev`).
3. **Signed XBPS Repository & CI (roadmap `1.2.4`):**
   - Automated container rebuilds on push to `main` across component repositories and signed `xbps-rindex` repository publishing.
4. **Arch Linux `PKGBUILD`s (roadmap `1.3.1`):**
   - Planned `arch/<pkg>/PKGBUILD` definitions as a secondary target once Void packaging is solid.
