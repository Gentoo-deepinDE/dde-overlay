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

The first batch is the DTK 6 foundation:

```text
uos-dde/dtkcommon
uos-dde/dtklog
uos-dde/dtkcore
uos-dde/dtkgui
uos-dde/dtkwidget
uos-dde/dtkdeclarative
uos-dde/dtksystemsettings
uos-dde/treeland-protocols
uos-dde/deepin-wayland-protocols
```

`dtkdeclarative` carries the Qt 6.12 `QQuickPalette` patch in
`files/01-qt612-palette.patch`.

## Policy

- Pull official upstream tags, pin them in `Manifest`.
- Keep local patches in each package's `files/` directory.
- Do not fork upstream repositories unless a component needs long-term
  divergence.
- Keep the X11 path; do not add Wayland dependencies to core DDE packages.
- Each migration step must leave the desktop buildable and usable.
