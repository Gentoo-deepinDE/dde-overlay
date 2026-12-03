# X11 session notes

## Select the session

`uos-dde/dde-session` installs:

```text
/usr/share/xsessions/dde-x11.desktop
```

The desktop file starts:

```text
/usr/bin/dde-session
```

`dde-session` starts `dde-session.target`, which pulls in
`dde-session@x11.service` only when `XDG_SESSION_TYPE=x11`.

## What starts what

```text
dde-session
└── dde-session.target
    ├── dde-session-pre.target
    │   └── dde-display.service      -> /usr/bin/startdde
    ├── dde-session-initialized.target
    │   ├── dde-keyring-checker.service
    │   └── dde-version-checker.service
    ├── dde-session-manager.service  -> dde-session --systemd-service
    └── dde-session@x11.service      -> /usr/bin/deepin-kwin_x11 --replace
```

`uos-dde/deepin-kwin` installs `deepin-kwin_x11`, which execs upstream
`kwin_x11` from `kde-plasma/kwin-x11` 6.7.6.  KWin 6.8 no longer ships the
X11 binary, so the wrapper intentionally depends on the 6.7 X11 package.

`org.dde.session.Daemon1.service` starts
`/usr/lib/deepin-daemon/dde-session-daemon` when the session D-Bus asks for
`org.deepin.dde.XEventMonitor1`.

## Checking a running session

```bash
systemctl --user status dde-session.target
systemctl --user status dde-session@x11.service
systemctl --user status dde-display.service
systemctl --user status org.dde.session.Daemon1.service
journalctl --user -b -u dde-session@x11.service
journalctl --user -b -u dde-display.service
```

D-Bus checks:

```bash
busctl --user list | grep -E 'deepin|dde'
gsettings get com.deepin.dde.startdde wm-cmd
```

## What is still missing for a complete panel

- `dde-dock` (Qt6 port not finished)
- `dde-desktop` (desktop icons, Qt6 port not finished)
- `dde-lock` / `dde-session-shell`
- `dde-control-center`
- `dde-file-manager`

Until those are packaged, the session core, KWin, the launchpad and the
session dialogs are usable; a login shell or another X11 application can be
used to start programs.
