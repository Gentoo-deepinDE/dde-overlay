# dde-overlay

Gentoo overlay for the Deepin Desktop Environment, tracking the Deepin 25
community DDE 6.2.x stack on **X11 and Wayland**.

## Target

- Deepin 25 community DDE 6.2.x
- Qt 6.11 / DTK 6.x (as packaged in the overlay)
- X11: LightDM + `dde-session` + `dde-shell` + `kwin_x11`
- Wayland: `ddm` + `treeland` + `dde-shell`

## What this overlay provides

- Core DDE session and shell packages (`dde-session`, `dde-shell`,
  `dde-session-shell`, `dde-launchpad`, `dde-control-center`, etc.)
- DTK 6 libraries and DDE service dependencies
- Deepin 25 applications and supporting libraries
- Deepin theming/configuration packages:
  - `dde-base/deepin-desktop-config`
  - `dde-base/deepin-desktop-full` (meta package)

## Usage

Add the overlay via Portage `repos.conf`, then sync/install packages as needed.
The full desktop meta package is:

```text
dde-base/deepin-desktop-full
```

## Notes

- This overlay is actively evolving; package versions and patches follow the
  current DDE 25 migration work.
- Some components remain unavailable on Gentoo (e.g. closed-source
  authenticate/lastore/deepinid services, or Qt5-only apps not ported to the
  current stack).
- Userspace packages are built with GCC/libstdc++ only; clang is unsupported.
- See `docs/status.md`, `docs/session.md`, and `docs/deepin-app-coverage.md`
  for current status and coverage details.
