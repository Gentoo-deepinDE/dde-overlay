# Build status

Baseline: Deepin v23 Beta2 (2023-09), X11 only.  Target toolchain: Qt 6.12,
DTK 6.7.55, Go 1.27.

## Installed and built in this overlay

| Package | Version | Notes |
| --- | --- | --- |
| `uos-dde/dtkcommon` | 6.7.55 | DTK6 foundation |
| `uos-dde/dtklog` | 6.7.55 | |
| `uos-dde/dtkcore` | 6.7.55 | |
| `uos-dde/dtkgui` | 6.7.55 | |
| `uos-dde/dtkwidget` | 6.7.55 | Qt 6.12 `qcups` private header removed |
| `uos-dde/dtkdeclarative` | 6.7.55 | Qt 6.12 RHI/image API fixes |
| `uos-dde/dtksystemsettings` | 6.6.22 | DTK6 system settings |
| `uos-dde/dde-qt-dbus-factory` | 6.0.0 | local Qt6 `qdbusxml2cpp-fix` |
| `uos-dde/dde-api` | 6.0.7 | Go, `gdk-pixbuf-xlib` removed |
| `uos-dde/dde-daemon` | 6.0.22 | Go, ddcutil 2.x and `gdk-pixbuf-xlib` fixes |
| `uos-dde/startdde` | 6.0.10 | Go, X11 session starter |
| `uos-dde/dde-session` | 1.1.9 | Qt6 port + QGSettings shim; unavailable dock/desktop/lock/osd/polkit wants removed |
| `uos-dde/deepin-desktop-schemas` | 6.0.5 | GSettings schemas |
| `uos-dde/dde-launchpad` | 0.2.1 | built with `PREFER_QT_5=OFF`, internal libs static |
| `uos-dde/dde-session-ui` | 6.0.53 | Qt6-ready upstream; reset-password disabled |
| `uos-dde/deepin-kwin` | 6.7.6 | wrapper around upstream KWin 6.7 X11 |
| `uos-dde/deepin-desktop` | 6.0.0 | X11 session-core meta package |

## Patches that are intentionally maintained

- `dde-qt-dbus-factory`: Qt6 port of the private D-Bus generator and the
  generated custom types.  Drop only when upstream can build with the stock
  Qt 6 generator.
- `go-lib` `gdkpixbuf`: modern gdk-pixbuf no longer ships
  `gdk-pixbuf-xlib`.  The patch keeps the unused X pixmap helpers working
  through plain Xlib.  Shared by `dde-api` and `dde-daemon`.
- `dde-daemon`: `ddcutil` 2.x removed `ddca_set_max_tries`; the removed call
  only tuned retries, defaults are fine.
- `dde-session`: Qt6/DTK6 port, QGSettings shim, generated `SessionPath`
  and `QVariantMap` fixes.
- `dtkwidget`: `QCUPSSupport` private header does not exist unless Qt is
  built with CUPS; use `QPrinter::setColorMode` instead.
- `dtkdeclarative`: Qt 6.12 removed the public RHI Vulkan private header and
  changed `updateDevicePixelRatio`.

## Not built yet

- `dde-dock` 6.0.x is still a Qt5/DTK5 project and needs `dbusmenu-qt5`,
  `gsettings-qt`, Qt5 X11Extras and Wayland.  This is the largest remaining
  panel port.
- `dde-control-center` 6.2.2 is already Qt6, but it requires the newer
  `dde-shell` (DDEShell) and several DDE 25 libraries.  It can be built after
  those libraries are packaged, or with a reduced plugin set.
- `dde-file-manager` and `deepin-kwin` 5.25 are still Qt5-era.
- `dde-session-shell` / `dde-lock` are not in the v23 `dde-session-ui`
  package and need a separate decision.

## Practical X11 session path

1. `uos-dde/deepin-kwin` installs the `deepin-kwin_x11` launcher and depends
   on upstream KWin 6 X11, so the dde-session systemd unit can start it.
2. Use `dde-session` + `startdde` + `dde-daemon` as the session core.
3. Add a panel: either finish the `dde-dock` Qt6 port or temporarily use an
   existing X11 panel.
4. Add `dde-control-center` and `dde-file-manager` after their Qt6 ports.
