# Status

This overlay tracks the Deepin 27 community DDE 6.3.1.x stack on Gentoo for
X11 and Wayland sessions.

## Session model

- X11: LightDM + `dde-session` + `dde-shell` + `kwin_x11`
- Wayland: `ddm` + `treeland` + `dde-shell`
- Desktop meta: `dde-base/deepin-desktop-full`
- Config/theme package: `dde-base/deepin-desktop-config`

## Dock modes

`dde-shell` 6.2.2 keeps its three built-in dock alignments (classic, centered
and fashion). The overlay adds a fourth mode, `DeepinV23Beta2 Fashion Mode`
(`DeepinV23Beta2时尚模式`), directly as patches:

- `dde-shell` 6.2.2-r2 applies `13-dock-island-fashion.patch` (new
  `DockFashionAlignment` value 3 and the per-island dock/tray layout) and
  `14-notification-bubble-offset.patch`.
- The mode is selectable from the dock context menu and from Control Center ->
  Personalization -> Desktop and Taskbar -> Mode. `dde-control-center`
  6.2.2-r3 adds the fourth entry.
- The separate `dde-shell-fashion-addon` package is retired; no private QML
  paths or systemd drop-ins are needed.

### Behaviour of the fourth mode

- The dock is drawn as three separate islands (left, center, right), each with
  its own rounded background and rounded content clipping. The right edge of
  the left island is four pixels wider than its content.
- Pointer detection, the hover spotlight and item highlights are clipped per
  island, so they cannot spill into the gaps between islands or outside the
  rounded corners.
- Each island registers its own behind-window blur area. On compositors where
  in-window blur is unavailable, the island backgrounds fall back to the
  translucent island colour.
- The right island stacks the tray icons on top and the clock below. Both rows
  keep their natural size and are centered in the island. The date/time plugin
  is told to use its one-line fashion layout, so the time and date share one
  line.
- The tray stays visible. Task icons shrink to fit the available width instead
  of moving into the overflow popup, matching the classic `dde-dock` fashion
  layout.
- The mode supports the top and bottom dock positions, like the floating
  fashion mode.

### Notification bubble offset

`dde-shell` 6.2.2-r2 applies `14-notification-bubble-offset.patch`, which
moves the bubble layer eight pixels higher, so notifications no longer overlap
the floating dock. Notification bubbles keep their normal card background and
do not enable a window-wide blur.

## Current highlights

- 2026-12-14 official + Fedora DDE Remix update: `dde-shell` 6.3.0-r4
  (Fedora app-menu panel anchor and tray lifecycle fixes on top of the
  three-island/Qt 6.12 series), `dde-session-shell` 6.3.0,
  `dde-session-ui` 6.1.0, `dde-services` 6.3.0, `dde-control-center`
  6.3.0-r2 (Treeland font state), `dde-file-manager` 6.6.13-r5
  (non-grabbing Wayland completer), `dde-calendar` 6.6.13,
  `deepin-screensaver` 6.6.0, `deepin-calculator` 6.6.1,
  `deepin-compressor` 6.5.43, `deepin-pw-check` 6.1.0,
  `deepin-fcitx5configtool-plugin` 6.1.0, `deepin-image-viewer` 6.1.7,
  `deepin-icon-theme` 2026.12.10, `deepin-desktop-theme` 1.2.0,
  `treeland` 0.12.4 (enhanced 49c0ddc, Fedora release 43) and
  `dde-wlroots` 0.20.2-r5 (enhanced 9bb37ab).
- 2026-12-14 wallpapers: `deepin-wallpapers` 1.7.28-r1 now installs the
  full 44-image set (Deepin photo collection, Unsplash set and platform
  defaults) matching Ubuntu; `deepin-wallpapers-classic` 1.0 adds 58
  historical images (Deepin 15/20/23 and UOS Home extras) under
  `/usr/share/wallpapers/deepin-classic` with hash-based deduplication.
- 2026-12-14 `librofd-ffi` 0.4.0 is packaged (vendored Rust OFD library);
  `deepin-reader` now links it and gains OFD support.
- 2026-12-13 Qt 6.12 dock right-click fix: `dde-shell` 6.3.0-r2 makes
  `MenuHelper` accept the platform menu object without a typed `Menu`
  parameter, and loads the dock/app context-menu Loaders eagerly with a
  pending-open fallback.  Under Qt 6.12 the typed parameter coerced the
  valid `QPlatformMenu` to null, so right-clicking dock icons did nothing.
- 2026-12-13 Fedora DDE sync: `dtkcore`/`dtkgui`/`dtkwidget`
  6.7.56 (Fedora 6.7.56), `deepin-service-manager`,
  `dde-application-manager`, `dde-session`, `dde-network-core` and
  `dde-tray-loader` 6.3.0 (Fedora 6.3.0-1), plus
  `dde-file-manager` 6.6.13-r4 (Fedora 6.6.13-3: install
  `dde-property-dialog` as a program; r4 adds the `gnome-base/gvfs`
  runtime dependency required by the trashcore startup probe).  The tray
  loader keeps the
  local clock, start-limit and system-monitor patches and adds Fedora's
  applet-window translucency fix.  `dde-network-core` 6.3.0 has its own
  stock-NetworkManager compat layer, so the old NM `flags` patch is
  retired.
- 2026-12-10 Qt 6.12 migration: the overlay now builds against Qt 6.12.1.
  The existing Qt 6.12 patches (dtkdeclarative palette, dtkwidget
  no-qcups-private, dde-launchpad QVariant comparison, dde-file-manager
  mutable mutex) cover the API changes, and `deepin-wayland-protocols`
  now calls `cmake_src_configure` explicitly instead of the no-op
  `default`.  All installed DDE packages were rebuilt against Qt 6.12.1,
  with KF6 6.32 and QtWebEngine 6.140 rebuilt as well.

- Qt 6.12 / DTK 6 stack is in use for the DDE 25 migration.
- `deepin-desktop-config` provides default theming, portal, and session fixes.
- Most Qt6-ported Deepin applications in scope are packaged; coverage is tracked
  in `docs/deepin-app-coverage.md`, which is regenerated by
  `scripts/update-coverage.py` after overlay changes.
- The complete desktop meta pulls in `dde-base/dde-shell-6.2.2-r2` with the fourth dock mode.

## Known gaps / caveats

- Some features depend on closed-source or Gentoo-missing services:
  `deepin-authenticate/dareader`, Deepin ID, cloud sync, lastore update backend.
- `deepin-devicemanager` is not packaged (QApt dependency unavailable).
- `deepin-voice-note` is not packaged (upstream Qt5/DTK5 only).
- `deepin-editor` is packaged; its Markdown preview pulls QtWebEngine
  (Chromium/nodejs), so first-time builds are heavy on CPU, memory and disk.
- Treeland/Wayland behavior may vary by GPU/driver; re-login is required after
  compositor updates.
- The fourth dock mode is not exposed in the control center; use the dock
  context menu to select it.

## Operational notes

- `dde-session-shell-6.2.2-r1`: lightdm greeter shows the password entry
  even though the optional `deepin-authenticate` daemon is not packaged;
  the greeter falls back to PAM authentication at startup.
- `dde-daemon-6.2.2-r1`: third-party wallpaper setting works — the
  system daemon creates its custom-wallpaper cache dirs on demand
  (previously the save failed silently and polluted the wallpaper list).
- `dde-launchpad` / `dde-shell`: X11 layer-shell emulation alignment
  for the fullscreen launchpad is experimental and not shipped yet.
- 2026-12-10 DDE 6.3.0: `dde-shell`, `dde-control-center`,
  `dde-launchpad`, `dde-appearance`, `dde-api` and `dde-daemon` were
  updated to the coordinated 6.3.0 release.  The three-island dock and
  the Wobbly/fourth-mode control-center patches were rebased onto the
  new dock and personalization code, including the zh_CN/zh_HK/zh_TW
  translations.  The whole-dock X11 blur was restored for the non-island
  modes; the island mode keeps one blur region per island.  `dde-daemon`
  builds against the sibling `dde-api`
  6.3.0 source and uses the new `go-wayland-scanner`.  `dde-services`
  stays on the Fedora Remix 6.2.2 fork until Fedora publishes a 6.3.0
  tag.  `dde-tray-loader` remains 6.2.2; its 6.3.0 tag exists, but the
  current tray and datetime plugins work with the 6.3.0 shell.
- 2026-12-10 Fedora DDE sync: `treeland` 0.12.2-r8 follows Fedora
  0.12.2-32 (snapshot e4697ef): the drag thumbnail is torn down from
  `wlr_drag_icon::events.destroy` instead of the client icon surface
  lifetime, so XWayland drags no longer leave a stale thumbnail when the
  source surface outlives the drag.
- 2026-12-09 Fedora DDE sync: `ddm` 0.5.0-r4 (Fedora 0.5.0-18: stop
  the old Treeland before tearing down the user, wait for
  user@UID.service, query the real active VT, and tear down only the
  logging-out UID so other Treeland sessions survive; fixes the black
  screen and false password errors after logout), `dde-appearance`
  6.2.2-r1 (Fedora 6.2.2-3: camelCase GSettings keys and GTK
  settings.ini sync, so GTK3/GTK4 and Flatpak applications follow the
  DDE theme), `deepin-compressor` 6.5.41-r1 (Fedora 6.5.41-2: libzip
  extraction, verbatim tiny deflate blocks, Qt plugin path) and
  `dde-api` 6.2.2-r1 (install the LocaleHelper D-Bus alias directly;
  Fedora uses a preset for the same unit).
- 2026-12-09 Fedora DDE sync: `dde-shell` 6.2.2-r1 (snapshot 3f5184e,
  2026-12-08 master; the wake-up-strip translucency fix is already
  upstream, and the notification/card patch is rebased for the new
  CardLeftDockArea layout).
- `dde-control-center` 6.2.2-r1 adds a "Wobbly windows" switch to the
  Window Effects page (X11).  The effect is built into deepin-kwin; the
  switch loads/unloads it through `org.kde.kwin.Effects` and the page
  follows the real effect state.  zh_CN/zh_TW/zh_HK translations are
  included.
- `dde-shell` 6.2.2-r2 folds the `DeepinV23Beta2 Fashion Mode` and the
  notification-bubble offset into the base package; the separate
  `dde-shell-fashion-addon` is retired.
- `dde-control-center` 6.2.2-r3 adds the fourth Mode entry
  (`DeepinV23Beta2 Fashion Mode`) with zh_CN/zh_TW/zh_HK translations.
- 2026-12-09 upstream sync: `dde-session-shell` 6.2.2-r2 (snipe
  snapshot d287fec, seven commits after 6.2.2: authentication framework
  recovery, session-conflict handling, lock/greeter sync).
- 2026-12-09 Fedora DDE sync: `xdg-desktop-portal-dde` 1.1.12-r2
  (Fedora 1.1.12-4, commit 3e267cd: ListShortcuts no longer returns
  enabled-but-inactive persisted shortcuts, so Chromium/Electron apps
  bind their global shortcuts again after logout/relogin),
  `dde-services` 6.2.2-r1 (Fedora 6.2.2-0.5, commit 2983944: duplicate
  triggers inside one GlobalShortcuts Bind request are resolved, a
  trigger owned by another live session is kept, stale IDs are disabled),
  `deepin-icon-theme` 2026.02.28-r1 (Fedora -2: inherit Adwaita before
  Papirus so GTK4 keeps GNOME's symbolic window and menu icons) and
  `deepin-gtk-theme` 25.3.7-r1 (Fedora -2/-3: GTK3 default client-side
  titlebar button sizing and the current FSF license URL).
- `treeland` 0.12.2-r7 follows Fedora 0.12.2-31 (snapshot 6d16679) and
  keeps the partial ext-background-effect-v1 region support.  It also
  carries a local lockscreen patch that lets an empty password reach
  PAM, so face authentication can run before the password check; that
  patch is not intended for upstream.
- 2026-12-08 Fedora DDE sync: `treeland` 0.12.2-r6 (rebased onto
  linuxdeepin/treeland master bbaf294f, Fedora 0.12.2-30; keeps the
  Vulkan render-target/depth hardening, input-method, placement and
  XWayland IME work, and the fractional XSETTINGS DPI fix), `dde-wlroots`
  0.20.2-r3 (snapshot 9df3c9c, Fedora 0.20.2-7: Vulkan API alignment,
  Qt Quick texture-sync bridge, XEmbed XIM focus retention), `ddm`
  0.5.0-r3 (Fedora 0.5.0-13: wait for the old user manager before
  restarting Treeland, block logins during user-manager teardown) and
  `dde-file-manager` 6.6.13-r1 (dfm-trash.sh installed executable;
  desktop Trash transient unit previously failed with 203/EXEC).
- 2026-12-08 upstream sync: `dtkcommon`/`dtkdeclarative`/`dtklog`
  6.7.56, `deepin-qt6integration` 6.7.56 (upstream repo renamed
  `dde-qtintegration`), `dde-qt-dbus-factory` 6.0.1 and `startdde`
  6.1.6 (go.sum slimmed 239 -> 73 entries upstream).
- 2026-12-07 Fedora DDE sync: `treeland` 0.12.2-r5 (upstream master
  a0232e92, Fedora 0.12.2-25), `dde-clipboard` 6.1.39-r1 (LFRon
  `dde-clipboard-fix` branch 6c112622, HiDPI screenshot copy fix,
  Fedora 6.1.39-6) and `xdg-desktop-portal-dde` 1.1.12-r1 (enhanced
  fork master 367d19e: reliable PipeWire screencast for Kooha,
  hardened screenshot capture, Settings routed to portal-gtk; Fedora
  1.1.12-3). The portal follows the Fedora fork line, so the package
  version moves from the 6.2.2 line down to the fork's 1.1.12 base.
- 2026-12-06 Fedora DDE sync: `treeland` 0.12.2-r4 (upstream master
  0ee66a2c, Fedora 0.12.2-24), `ddm` 0.5.0-r2 (Treeland restart on
  logout + no upgrade restarts, Fedora 0.5.0-11), `dde-seatd`
  0.9.3-r1 (grouped-VT tty fd held open, Fedora 0.9.3-7) and
  `deepin-qt6integration` 6.7.55 (renamed upstream repo
  `linuxdeepin/dde-qtintegration`, null-ToolButton guard, Fedora
  6.7.55-2).
- `ddm` 0.5.0-r2 adopts the Fedora DDE ordering/conflict against
  `kmsconvt@tty1.service`, so `kmscon` cannot keep the initial VT when
  DDM starts.
- Use `doas` for privileged Portage operations on this system.
- `profiles/repo_name` is `dde-overlay`.
