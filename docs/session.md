# Session notes

## X11

`dde-base/dde-session` installs:

```text
/usr/share/xsessions/dde-x11.desktop
```

The desktop file starts `dde-session`, which brings up the X11 DDE session
target. The current X11 stack uses `dde-session` + `dde-shell` +
`kwin_x11` (with LightDM as display manager).

## Wayland

The Wayland path uses `ddm` + `treeland` + `dde-shell`. After updating
`treeland` or related session components, re-login before validating.

## Useful checks

```bash
systemctl --user status dde-session.target
systemctl --user status dde-session@x11.service
journalctl --user -b -u dde-session@x11.service
busctl --user list | grep -E 'deepin|dde'
```

## Notes

- `dde-shell` provides the modern shell/dock/tray experience for DDE 25.
- Some optional components may be unavailable depending on packaging state and
  hardware/backend support.
