# uos-dde-overlay

Gentoo overlay for packaging the Deepin Desktop Environment on **X11**,
migrating an old Deepin v23 Beta2 baseline forward to **Qt 6.12 / DTK 6**
without switching the session to Wayland.

## Baseline

- Deepin v23 Beta2 (2023-09-18)
- Qt 6.4.2
- DTK 5.6.17
- X11 session (deepin-kwin 5.25.11)
- dde-dock 6.0.22, dde-daemon 6.0.22, dde-control-center 6.0.28

## Target

- Qt 6.12.1 (Gentoo `dev-qt/*:6`)
- DTK 6.7.55
- X11 only: `QT_QPA_PLATFORM=xcb`
- No Treeland / no Wayland-only components

## Status

The DTK 6 foundation and the first half of the session stack are packaged and
have been built on Qt 6.12 / DTK 6.7.55:

```text
uos-dde/dtkcommon
uos-dde/dtklog
uos-dde/dtkcore
uos-dde/dtkgui
uos-dde/dtkwidget
uos-dde/dtkdeclarative
uos-dde/dtk-qt-dbus-factory
uos-dde/dde-api
uos-dde/dde-daemon
uos-dde/startdde
uos-dde/dde-session
uos-dde/deepin-desktop-schemas
uos-dde/dde-launchpad
uos-dde/dde-session-ui
```

See `docs/status.md` for the exact patch list, remaining blockers and the
planned X11 session path.  The main remaining panel work is `dde-dock`, which
still needs its Qt6 port.

## Policy

- Pull official upstream tags, pin them in `Manifest`.
- Keep local patches in each package's `files/` directory.
- Do not fork upstream repositories unless a component needs long-term
  divergence.
- Keep the X11 path; do not add Wayland dependencies to core DDE packages.
- Each migration step must leave the desktop buildable and usable.
