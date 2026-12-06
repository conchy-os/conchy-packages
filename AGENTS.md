# AGENTS.md — Conchy OS (`conchy-packages`)

Shared instructions and packaging-specific guidance for contributors and AI agents working in `conchy-os/conchy-packages`.

---

## 1. Shared Conchy OS Rules

These rules apply across all `conchy-os` repositories:

1. **Rolling release, no version numbers:** Conchy OS has no semantic release numbers. Packages use rolling date-based versioning (`YYYYMMDD`, `YYYYMMDD.1` for a second release the same day, `revision` for packaging-only rebuilds), and ISOs are named by date.
2. **Fresh install equals updated system:** Changes merged to `main` must reach existing systems via normal updates (`conchy-update` / `xbps-install -Su`), relying on layered KDL defaults (`/usr/share/conchy/defaults/*.kdl` + `~/.config/conchy/*.kdl`), declarative system state, and idempotent migrations.
3. **Void Linux first, Arch second (`glibc` only):** The primary target is Void Linux (`runit`, `xbps`, **`glibc` only** — no `musl` builds because Steam, NVIDIA, and Proton require `glibc`). Arch Linux compatibility is a secondary goal.
4. **First-party code in Rust only:** Write all Conchy OS components in Rust without GTK or Qt. Follow "one utility = one task" (composable UNIX tools). External CLI/runtime dependencies are allowed only as deliberate architectural choices.
5. **Single branch `main`:** Only `main` lives on GitHub in every repository. Delete short-lived PR/topic branches immediately after merging into `main`.
6. **Code quality & comment style (Rust repos):**
   - In Rust repositories, run `cargo fmt --check`, `cargo clippy --all-targets` (no new warnings), and `cargo test`.
   - Match the existing comment/docstring language of each repository and preserve unrelated comments.
7. **Roadmap workflow:**
   - Tasks are tracked by ID (for example `1.2.1`, `1.2.2`, `1.2.3`, `1.2.4`, `1.3.1`) in `conchy-os/ROADMAP.md` and `conchy-os/roadmap.json` (and `conchy-os/docs/roadmap.html` `<script id="roadmap-data">` before `0.2.3` completes).
   - Before starting a task, check its `depends` and any referenced `decisions[]` (`affects`). If a dependency is incomplete or a required decision is unresolved, stop and ask the user.
   - Read `AGENTS.md` in every repository touched by the task.
   - Verify every item in `done_when` and report concrete verification results.
   - When finishing a roadmap task, update its `status` in `conchy-os/roadmap.json` in the same PR/change, and follow [`../conchy-os/.agents/skills/conchy-dev/SKILL.md`](../conchy-os/.agents/skills/conchy-dev/SKILL.md).

---

## 2. Mandatory Safety Rules

- **Never touch the user's live desktop session:** Do not restart, reload, or kill the running compositor, shell, or portal daemons (no `hyprctl reload`, no `conchy-wm`/`conchy-shell` restarts, no starting daemons on the host user D-Bus session).
- **Never use `pkill -f` with a pattern that matches your own command line.**
- **Sandbox `XDG_*` paths carefully:** Only override `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, or `XDG_STATE_HOME` inside isolated temporary directories (e.g. `mktemp -d`), remembering the `dconf`/`gsettings` trap.
- **Never load or install untrusted binaries or host artifacts:** Do not load unverified `.so` libraries, and **never install untested packages, binaries, PAM configs, udev rules, D-Bus services, or post-install hooks onto the host `/`**.
- **Stay within scope:** Only modify files in the repository assigned to your task; never alter unrelated sibling repositories or `~/.config` / `~/.local`.

---

## 3. Repository-Specific Packaging Rules (`conchy-packages`)

- **Symlink convention:** `CLAUDE.md` must remain a relative symlink to `AGENTS.md` (`CLAUDE.md -> AGENTS.md`) so instructions are never duplicated.
- **Void `xbps-src` first:**
  - Primary templates live under `srcpkgs/<pkgname>/template` and are built cleanly in an isolated `xbps-src` masterdir (`./xbps-src pkg <pkgname>`).
  - Arch Linux `arch/<pkgname>/PKGBUILD` packaging belongs to roadmap task `1.3.1` (after Void packaging and `conchy-system` are ready).
- **`glibc` only:** Never add `musl` targets or `musl`-specific workarounds for Conchy packages.
- **Rolling `version=YYYYMMDD` with commit hash metadata (`1.2.2`):**
  - Use `version=YYYYMMDD` (or `YYYYMMDD.1` for a second build on the same day; bump `revision` for packaging-only rebuilds without upstream code changes).
  - Include the upstream short commit hash in the package description/metadata and `/usr/share/conchy/build-info` so any installed package traces cleanly back to its exact `main` commit.
  - Replace any legacy `version=0.1.0` or `v${version}.tar.gz` placeholders when migrating drafts.
- **Existing packaging drafts to check when starting roadmap task `1.2.1`:**
  - `conchy-portal/packaging/void/xdg-desktop-portal-conchy/template` (draft, not build-tested; note its `../conchy-config` path dependency and `usr/libexec` + D-Bus/portal file installs).
  - `conchy-vpnx/packaging/void/conchy-vpnx/template` and `conchy-vpnx/packaging/void/mihomo/template` (note `mihomo` and `libcap-progs` runtime dependencies).
  - `conchy-lock/packaging/pam.d/` (PAM rules required by `conchy-lock`).
- **Cargo git/path dependencies & runtime environment (`1.2.1`):**
  - Check how `build_style=cargo` in `xbps-src` handles git dependencies (such as GPUI and the `conchy-os/smithay` fork) and local path dependencies (such as `conchy-config`); prepare vendored distfiles (`cargo vendor`) where offline masterdir builds require them.
  - Ensure runtime dependencies cover Wayland/desktop requirements (`vulkan-loader`, `mesa`, `pipewire`, `wireplumber`, `xdg-desktop-portal`, `polkit`, `elogind`, `seatd`, `dbus`, etc. as needed by each package) and ship `/usr/share/wayland-sessions/conchy.desktop` (`Exec=conchy-session`).
- **Testing & isolation:**
  - Never test templates by running `xbps-install`, `make install`, or copying files/hooks onto the host `/`. Validate templates with `xbps-src` in an isolated masterdir/container and test installation inside a container or disposable VM (`3.3.x` / `3.4.1`).
