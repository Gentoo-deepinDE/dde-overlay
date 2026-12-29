# dde-overlay

Gentoo overlay for the **Deepin 27 community DDE 6.3.x** desktop on X11 and
Wayland/Treeland.

This overlay packages the community DDE 6.3.2 stack, the Qt 6 / DTK 6
libraries it depends on, and a set of desktop features maintained here
(window effects, an AI See big-bang portal on both compositors, and the
GXDE AI See / AI Core applications). It targets the community edition only
and does not ship the closed-source Deepin services.

## Target stack

| Component | Choice |
|---|---|
| Release line | Deepin 27 community DDE 6.3.x |
| Toolkit | Qt 6.12, DTK 6.7.57 |
| Compiler | GCC / libstdc++ (userspace only) |
| X11 session | LightDM + `dde-session` + `dde-shell` + `kwin_x11` |
| Wayland session | `ddm` + `treeland` + `dde-shell` |

The kernel is outside this overlay and may still be built with LLVM/clang.

## Features and how they work

### Window effects (Control Center → Personalization → Window Effects)

All switches below are shown in the same Control Center page and are
translated for the shipped locales. X11 uses deepin-kwin, Wayland uses
Treeland.

| Feature | X11 (deepin-kwin) | Wayland/Treeland | Notes |
|---|---|---|---|
| Wobbly windows | Built-in `wobblywindows` KWin effect loaded/unloaded through `org.kde.kwin.Effects` | Compositor wobble effect; DConfig key `effectWindowWobble` | State reflects the real effect state |
| Window close shatter (Fall Apart) | `07-fallapart-over-scale-close.patch` gives the loaded Fall Apart effect ownership of the close animation instead of `kwin4_effect_scale` grabbing `WindowClosedGrabRole` | Close-shatter effect; `15-disable-blur-during-close-shatter.patch` stops the full-size blurred backdrop lingering behind the shards | `effectWindowCloseShatter` on Treeland; X11 loads/unloads `fallapart` |
| Collision push | `kwinrc` `[Windows]` `WindowCollisionPush` | DConfig `effectWindowCollisionPush` | Pushes overlapping windows during interactive move/resize |
| Stacked window avoidance | `kwinrc` `[Windows]` `WindowStackedAvoidance` | DConfig `effectWindowStackedAvoidance` | Depends on Collision push |
| Slide front | `kwinrc` `[Windows]` `WindowSlideFront` | DConfig `effectWindowSlideFront` | Back-to-front slide out-and-back |
| Slide back | `kwinrc` `[Windows]` `WindowSlideBack` | DConfig `effectWindowSlideBack` | Front-to-back slide aside-and-back |
| Per-window drag translucency | — | Treeland effect (`effectWindowDragTranslucency` in DConfig) | Applies only while a window is dragged |

**Window avoidance and slide effects** are built on a bounded global
candidate-grid planner shared by Treeland and deepin-kwin:

- *Collision push* moves overlapping normal windows during an interactive
  move/resize. Targets are clamped to the output work area, stop at pinned
  edges, are restored when the dragged window moves away, and stay in place
  when the drag is committed.
- *Stacked window avoidance* depends on collision push. It slides only the
  normal windows stacked above a raised window aside with a fast critically
  damped spring, leaving the foreground window still.
- *Slide front* slides the raised window out from under covering windows and
  back to its original place; *slide back* slides covering windows aside and
  back behind the raised window. Both use KWin Slide Back geometry (20 px
  gap, nearest side) with a quick continuous out-and-back animation.
- Slide front/back, stacked avoidance and collision push choose among all
  four sides using the work area and other normal windows as obstacles, so
  windows stay on screen (the top edge never leaves the display) and avoid
  landing on each other when space permits.
- Slide front and slide back are mutually exclusive with each other and with
  the avoidance switches. The Control Center page enforces the dependency
  (enabling Stacked avoidance also enables Collision push; disabling
  Collision push disables Stacked avoidance) and ignores QML binding echo
  events so one switch never toggles its sibling.
- On X11 the switches write `kwinrc` and immediately call KWin's
  `reconfigure` D-Bus method. On Treeland they write the DConfig keys and
  Treeland matches the active workspace by workspace ID rather than list
  index.

**Close shatter:** on X11 the Fall Apart effect is selected from the effect
page and the overlay patch guarantees it wins the close-animation grab over
Scale. On Treeland the close-shatter effect is controlled by
`effectWindowCloseShatter`; the blur patch removes the leftover blurred
backdrop while the shards animate.

**Drag translucency and wobble on Treeland** are implemented in
`treeland` 0.12.6 by `13-window-effects-and-gxde-portal.patch`, which
also carries the AI See portal described below.

### GXDE AI See portal (“大爆炸” / big bang)

The portal is a window overview opened by dragging content to the “传送门”
zone of GXDE AI See (`gxde-ai-see`). Hovering a window tile and releasing
performs a native drop into that window, not a clipboard paste. It is
implemented for **both** compositors:

- **Wayland / Treeland:** `treeland` 0.12.6 carries the portal in
  `13-window-effects-and-gxde-portal.patch`. `treeland-sd` registers
  `org.gxde.Portal` on the desktop session bus and proxies it to
  `org.deepin.Compositor1` on the system bus, exposing
  `DragStarted`/`DragEnded`/`PortalDropped`/`PortalClosed`/
  `FullscreenChanged`, `BeginPortal`/`CancelPortal`/`ListWindows`/
  `GetLayout`. Treeland renders the exploded window overview, redirects
  native drops to the hovered window, and filters synthesized Qt Quick
  hover-leave events while the portal is active.
- **X11 (deepin-kwin):** `deepin-kwin` 6.1.72 adds
  `08-multitask-portal.patch`. It reuses KWin's multitask view and exposes
  it as `org.gxde.Portal` on the session bus. While dragging, a full-screen
  `InputOnly`/`XdndAware` overlay forwards `XdndEnter`/`XdndPosition`/
  `XdndDrop` (with coordinates mapped from the tile to the target client
  window and the original source ID) and highlights the hovered tile. The
  view stays open until mouse release/drop; the drag icon stays visible
  (unmanaged/override-redirect windows are painted, including the Qt drag
  icon), `XdndFinished` is delayed by 250 ms so the target can fetch
  selection data, and the target is activated on drop. A small start
  movement gate (18 px) prevents selecting the tile under the AI See panel
  by accident, and there is no hover-dwell auto-switch on X11.

### GXDE AI See (“小埃同学”)

`gxde-ai-see` 1.0.8_beta3 is the DTK 6 port of GXDE AI See
(`Gentoo-deepinDE/gxde-ai-see`). It provides the always-available panel,
portal/big bang, staging area, content factory, todo list and chat/tray,
plus the Java memory manager (`gxde-ai-core`).

- The portal panel and exploded overview use a crisp translucent background
  on both X11 and Wayland/Treeland: the WM blur mask is disabled in
  `PortalPanel::updateBlur()` on both platforms because it caused display
  glitches on both.
- The AI See application, tray and Web UI use the character-in-box logo,
  while the 传送门 desktop entry uses its own dedicated portrait icon
  (snapshot `1.0.8-beta3-dtk6-r4`).
- The X11 portal fallback works even with no other open windows and excludes
  `dde-shell` desktop/dock surfaces from the window grid; the portal window
  grid uses larger tiles and elides long titles.
- `gxde-k9` keeps the daemon alive; the application toggle can disable
  autostart/keep-alive. `gxde-ai-see`'s Java memory manager is built in
  `runtime` mode with `dev-java/openjdk-bin:21` and pre-populated offline
  npm/Gradle caches attached to the `distfiles-2026-12-16` release of
  `Gentoo-deepinDE/gxde-ai-see` (no network at build time).

### Deepin Voice Notes

`deepin-voice-note` 6.6.10 is the Qt 6 / DTK 6 port of Deepin Voice Notes, a
lightweight notes and voice-recording application. It uses the Qt 6
Multimedia capture stack for recording and the `libdmr` audio engine from
`deepin-movie-reborn` for playback on both X11 and Wayland/Treeland, loads
its editor and UI from bundled QML/WebEngine resources, and installs the
`org.deepin.voicenote` D-Bus service, desktop entry, translations and manual
assets. Start it from the application menu or with `deepin-voice-note`.

### Dock modes, notification and tray behaviour

The fourth dock mode, `DeepinV23Beta2 Fashion Mode` (`DockFashionAlignment`
value 3; the three-island layout), is built into `dde-shell`:

- Three separate rounded floating islands (left, center, right) replace the
  single dock pill. Each island owns its blur region, content clipping,
  hover spotlight and rounded border. The right island stacks the tray icons
  above the clock; the datetime plugin is told to use a one-row height so
  time and date share a line. Every task stays on the dock and icons shrink
  to fit instead of moving to an overflow popup. Top and bottom positions
  are supported.
- Select it from Control Center → Personalization → Desktop and Taskbar →
  Mode → `DeepinV23Beta2 Fashion Mode`, or from the dock context menu. If an
  old `dde-shell-fashion-addon` is installed, remove it
  (`emerge -C dde-base/dde-shell-fashion-addon`) and restart
  `dde-shell@DDE.service`; the add-on's private QML paths and systemd
  drop-in are no longer used.
- Notification bubbles are moved up by 8 px so they do not overlap the
  floating dock; the bubble keeps its card background instead of enabling a
  window-wide blur.
- Tray menus load complete recursive DBusMenu layouts, keep actions/submenus
  alive when exporters regenerate action IDs, align submenus with the active
  menu item, retract submenus cleanly, and keep popup plugin geometry in
  sync when menus move. Post-6.3.0 tray fixes constrain media card layout and
  fonts, hide switch-user in remote sessions and align mail card metrics.
- `dde-shell` also carries layer-shell output-removal survival and wl_surface
  recreation on Qt 6.12, solid dock background/keep-showing options, and the
  post-6.3.0 display-mode OSD over wlr-output-management/Treeland
  output-group protocols.

### Treeland quick settings

On the Wayland/Treeland session DDE now exports the session
`org.deepin.dde.Display1` service through `dde-treeland-display`, a small
bridge shipped in `dde-session` 6.3.2.  It binds Treeland's
`treeland_output_manager_v2`, `treeland_output_picture_control_v2` and
`treeland_output_uuid_v1` protocols and exposes monitors, primary output,
brightness and color temperature over D-Bus.

| Quick-panel item | Package / change | How it works |
|---|---|---|
| `dde-brightness` | `dde-control-center` 6.3.2 | Reads and writes brightness through the Display1 bridge, which commits the value to each Treeland output's picture control |
| `eye-comfort-mode` | `dde-tray-loader` 6.3.2 | The Wayland blacklist was removed; the plugin switches `ColorTemperatureEnabled`, and the bridge applies 3500 K / 6500 K to every output |
| `wireless-casting` | `dde-control-center` 6.3.2 + `deepin-network-displays` 0.90.5 | Built with `-DENABLE_WIRELESS_CASTING=ON`; the upstream `WIRELESS_CASTING_ENABLED` guard typo is fixed and the `com.deepin.Cooperation.NetworkDisplay` Miracast daemon is packaged so the plugin can activate it through D-Bus. Upstream hides the item when NetworkManager exposes no Wi-Fi P2P interface or no H.264 encoder |
| `network`, `bluetooth`, `airplane-mode`, `dnd-mode`, `clipboard`, `system-monitor`, `sound`, screenshot and media | existing packages | Already provided by the dock plugins; `media` appears while a media player is active by upstream design |

The `dde-treeland-display` unit is enabled through
`dde-session-core.target.wants` and only runs with
`DDE_CURRENT_COMPOSITOR=TreeLand`; X11 keeps the original Display1 service
from `dde-daemon`.

### Language and region switching

`dde-control-center` 6.3.2 keeps the display language and regional format
in sync when a language is selected under **Control Center → Time and date →
Language and region**:

| Setting | Storage | Behavior |
|---|---|---|
| Display language | System `/etc/locale.conf` (written through `LocaleHelper.SetLocale()`, with `/etc/default/locale` pointing to it) and the Accounts user `Locale` property | Changes UI translations after the next login; both X11 and Wayland/Treeland sessions read the system locale |
| Regional format | DConfig `org.deepin.region-format` (`localeName`, `languageRegion`, `country`, date/time/numeric/currency formats, first day of week) | Read by the tray datetime plugin, calendar and Control Center |
| `LC_*` categories | System `/etc/locale.conf` at session start | `dde-session` normalizes unset categories from system `LANG`; per-user `~/.config/locale.conf` is not used for the session locale |
| System default | `/etc/locale.conf` | Single source for X11, Wayland/Treeland, greeter and system services |

Changing the display language updates the system locale and resets the default
regional format, area and language entries to the new language's region (for
example US English sets `M/d/yy`, `h:mm Ap` 12-hour formats and `en_US`)
instead of leaving the previous language's formats active.  The regional
format can still be changed independently afterwards from the same page.

### Linyaps runtime (Gentoo)

The Linyaps (如意玲珑) runtime is packaged under `app-containers/` and is
available on Gentoo only; the Ubuntu repository has its own implementation.
The overlay follows the GitHub upstream sources (`OpenAtom-Linyaps/linyaps`,
`OpenAtom-Linyaps/linyaps-box`, `OpenAtom-Linyaps/ll-installer`).

| Package | Version | Notes |
|---|---|---|
| `app-containers/linyaps` | 1.14.5 | `ll-cli`, `ll-builder`, `ll-package-manager` and internal libraries, built with `-DBUILD_SHARED_LIBS=OFF` because Gentoo's `cmake.eclass` forces shared libraries while upstream does not install internal `.so` files |
| `app-containers/linyaps-box` | 2.3.6 | `ll-box` OCI runtime, offline build (`-Dlinyaps-box_OFFLINE_BUILD=ON`) |
| `app-containers/ll-installer` | 1.6.8 | `og://` URI handler; the desktop entry is patched to pass `%u` positionally so `main.cpp` reads the app id |
| `app-containers/linglong-dbus-proxy` | 1.3.3.10 | `ll-dbus-proxy` permission proxy, ported from Qt 5 to Qt 6 and installed with `/usr/share/permission/policy/linglong/dbus_map_config` |
| `app-containers/linglong-cmake-pack` | 1.0.0 (e2b0053) | `linglong-build-tool` helper that generates `linglong.yaml` and invokes `ll-builder`; drops an install rule for a script missing from the repository |
| `acct-user/deepin-linglong`, `acct-group/deepin-linglong` | — | Service account (UID/GID 392) owning `/var/lib/linglong` and the polkit policy |
| `app-containers/linglong-store` | 3.7.0 | Linyaps Store Community Edition (`HanHan666666/flutter-linglong-store`) built from source with Flutter 3.50.3; installs `/opt/linglong-store`, `/usr/bin/linglong-store`, `.desktop` entries, icon and AppStream metadata |

Linyaps patches add Deepin export directories, skip mapping already mounted
host paths, bind host font/wallpaper/theme/DSG paths into the container, and
default `/etc/linglong/config.json` to `device_mode: passthru` with
`disable_xdp`, `enable_pipewire` and `enable_atspi` enabled.

```bash
emerge --ask app-containers/linyaps app-containers/linyaps-box \
    app-containers/linglong-dbus-proxy \
    app-containers/ll-installer app-containers/linglong-store \
    app-containers/linglong-cmake-pack
ll-cli --version
ll-builder --version
ll-box --version
ll-dbus-proxy 2>&1 | head -1
linglong-build-tool --help
xdg-mime default space.linglong.Installer.desktop x-scheme-handler/og
```

`linglong-store` is built from the upstream GitHub release source archive
(`HanHan666666/flutter-linglong-store` v3.7.0) using the `dev-lang/flutter-bin`
3.50.3-r1 SDK shipped by this overlay.  Its Dart pub dependencies are
pre-vendored in the `distfiles-2026-12-18` release of `dde-overlay`, so
`flutter pub get --offline` and `flutter build linux --release --no-pub` work
without network access during the ebuild build.  The package installs the
main desktop entry `com.dongpl.linglong-store.v2.desktop`, the hidden compat
entry `linglong-store.desktop` (`x-scheme-handler/og`), the 256 px icon and
`linglong-store.appdata.xml`.

### Additional Deepin ecosystem applications

| Package | Version | Description |
|---|---|---|
| `dde-base/deepin-network-displays` | 0.90.5 | Miracast / Wi-Fi Display daemon and the `com.deepin.Cooperation.NetworkDisplay` D-Bus backend for the wireless-casting quick-panel plugin. Built from its shared snapshot with the install-path and NetworkManager cast fixes merged |
| `dde-base/deepin-picker` | 6.0.12 | Screen color picker with RGB/HEX clipboard output and the `com.deepin.Picker` D-Bus service. Built from its shared snapshot |
| `dde-base/deepin-echoflow` | 0.2.12 | Offline Fcitx5 voice input: `echoflow-service`, `echoflow-ui`, Fcitx5 addon, systemd user units and desktop entry. Built from its shared snapshot with the pinned CrispASR and ggml submodules vendored and the Fcitx5 C++20, systemd working-directory and Treeland capsule patches merged |
| `dde-base/deepin-terminal` | 6.6.0 | Deepin terminal emulator on the rewritten `DTerminal*` widget, with ported Kitty graphics protocol and Sixel image display, PTY pixel-size reporting and TUI mouse reporting |

These packages consume the shared `Gentoo-deepinDE/<package>` release
snapshots (tags `6.0.12`, `0.90.5`, `0.2.12` and `6.6.0`); the overlay
`files/` patches remain the source of truth and are already applied in the
snapshots.

Installation is automatic: `pkg_postinst` walks active local graphical
sessions (`loginctl`), runs `systemctl --user daemon-reload`, enables and
restarts `echoflow.service` and `echoflow-ui.service`, and reloads Fcitx5
(`fcitx5-remote -r`) so `libechoflow.so` is picked up immediately. Speech
models are still downloaded from the EchoFlow settings window.

EchoFlow records through PipeWire's `pw-record`, so the ebuild requires
`media-video/pipewire[extra]`. Without `extra`, holding Right Ctrl reaches
Fcitx5 and logs `START`, but recording fails with
`posix_spawnp pw-record failed: No such file or directory`.

### Deepin Terminal image display

`deepin-terminal` 6.6.0 (shared snapshot tag `6.6.0`) ports image display
to the rewritten `DTerminal*` terminal widget:

| Capability | Behavior |
|---|---|
| Kitty graphics protocol (primary) | APC `G` transmit/display/place/delete/query; chunked uploads (`m=1`/`m=0`), direct stream (`t=d`), temporary file (`t=t`) and regular file (`t=f`) media for RGB/RGBA/PNG (`f=24/32/100`), optional zlib (`o=z`), source rectangles and scaling (`x/y/w/h/c/r`), pixel offsets (`X/Y`), z-order (`z`, drawn below or above text), opacity (`A`), placement/image ids (`p/i/I`) and cursor policy (`C`) |
| Sixel | DCS `q` parser with raster attributes, palette colors, `!` repeats and `$`/`-` movement; text written over a Sixel area clears it and Sixel placements scroll with the screen |
| Scrollback and redraw | Placements track scrolling, including into scrollback, stay anchored across window resize and line reflow and its scrollback history, and only move with the active scroll region (DECSTBM, insert/delete lines); drawings are clipped to their placement cell rectangle and the terminal grid, can be redrawn below or above text, and scale with terminal font size changes (including Ctrl+wheel zoom) |
| Terminal queries | Primary DA advertises Sixel (`CSI ?62;1;4c`); `CSI 14t`/`16t`/`18t` report text-area pixels, cell pixels and character size; the PTY `winsize` carries `ws_xpixel`/`ws_ypixel` (updated on resize and font change) so `kitten icat` detects the window size |
| Build | Snapshot merges pixel-size reporting, graphics placement/scroll/erase hooks, Kitty APC and Sixel rendering plus TUI mouse-mode signal wiring into the 6.6.0 `DTerminal*` widget; no build-time patch series |

Examples inside Deepin Terminal:

```bash
kitty +kitten icat ~/Pictures/example.png    # Kitty graphics protocol
viu -h 20 ~/Pictures/example.png              # Kitty-capable image viewer
magick ~/Pictures/example.png sixel:-         # Sixel output
```

### Power mode backend

`dde-services` applies power modes by executing `/usr/sbin/deepin-power-control`,
which the overlay packages as `deepin-power-control`. It picks the backend
that answers at call time:

1. `org.freedesktop.UPower.PowerProfiles` on the system bus
2. `/sys/firmware/acpi/platform_profile` (standard kernel interface)

The first install **asks** which backend to pull (no USE default; portage
stops with `exactly-one-of ( ppd tlp tuned sysfs )`):

| USE | Pulls | Who should pick it |
|---|---|---|
| `tlp` | `sys-power/tlp[ppd]` → tlp-pd daemon + tlpctl | **Strongly recommended** for Deepin desktops: the Deepin/UOS power service is built around TLP |
| `ppd` | `sys-power/power-profiles-daemon` | Stock freedesktop backend |
| `tuned` | `sys-apps/tuned[ppd]` → tuned-ppd | RedHat-style setups |
| `sysfs` | nothing | Third-party or self-managed power setups: modes go through the kernel `platform_profile` only |

If `tlp`, `power-profiles-daemon` or `tuned` is already installed, the ebuild
detects it in `pkg_pretend` and the backend selection is skipped: the tool
talks to the existing daemon over D-Bus automatically. Switch or confirm the
choice later from the control center power page; the tool also accepts `get`
for manual checks.

## Installation tutorial

### 1. Add the overlay

With `eselect-repository`:

```bash
eselect repository add dde-overlay git https://github.com/Gentoo-deepinDE/dde-overlay.git
emaint sync -r dde-overlay
```

or create `/etc/portage/repos.conf/dde-overlay.conf`:

```ini
[dde-overlay]
location = /var/db/repos/dde-overlay
sync-type = git
sync-uri = https://github.com/Gentoo-deepinDE/dde-overlay.git
auto-sync = yes
priority = 50
```

Then run `emaint sync -r dde-overlay`.

### 2. Install the desktop

```bash
emerge --ask dde-base/deepin-desktop-full
```

Individual packages live under `dde-base/` (`eix --category dde-base`).
Requirements: GCC with libstdc++ (clang is unsupported for userspace
packages); Qt 6.12 and matching Qt WebEngine 6.140 for `deepin-editor`'s
Markdown preview. `dev-qt/qtwebengine` is a full Chromium build and needs
significant time, RAM and disk space.

## Using the desktop features

- Open **Control Center → Personalization → Window Effects** to toggle
  Wobbly windows, close shatter, the avoidance subpage (Collision push,
  Stacked avoidance) and Slide Effects (Slide front, Slide back). On X11
  changes are written to `kwinrc` and KWin is asked to reconfigure
  immediately; on Treeland they go through DConfig.
- For the AI See portal: start `gxde-ai-see --daemon` (or log in with the
  autostart entry), drag a file/text/image over the “传送门” zone, then move
  over a window tile in the exploded overview and release to drop natively
  into that window. On X11 start `gxde-ai-see --show` / `--chat` as usual;
  restart `dde-shell@DDE.service` after changing `dde-shell` or `dde-tray-loader`
  and keep `fcitx5` running in the session.
- The AI See chat window, todo list and staging area are available from the
  panel, tray icon, or the desktop entries `GXDE AI See`, `GXDE Portal` and
  `GXDE Todo`.

## Recent updates (last five days)

### 2026-12-29 — Font clipping, system locale, DDM seat, Treeland GPU wait and wallpaper fixes

- `deepin-terminal` 6.6.0 passes `Qt::TextDontClip` when drawing
  natural-layout runs, so wide Nerd Font fallback icons no longer cause Qt to
  clip the trailing characters of fastfetch key labels.
- Language is system-wide again: `dde-daemon` 6.3.2-r1 `langselector` calls
  `LocaleHelper.SetLocale()` to update the system locale and reads the system
  locale file first. `dde-session` 6.3.2 reads `/etc/locale.conf` (falling
  back to `/etc/default/locale`) for both X11 and Wayland/Treeland sessions,
  normalizes `LANGUAGE` and `LC_*` from the system `LANG`, and drops stale
  `LC_ALL`; per-user `~/.config/locale.conf` is no longer used for language.
- `dde-seatd` 0.9.3-r2 adds `ReadWritePaths=/run` to its systemd unit.
  `ProtectSystem=strict` otherwise blocks creation of
  `/run/dde-seatd*.sock` on systemd 263, which made DDM abort on startup with
  `dde-seatd control event socket error`.
- Ubuntu `dde-control-center` `6.3.2-0ubuntu2` now depends on
  `qml6-module-qtmultimedia`: `WallpaperPreviewItem` imports QtMultimedia,
  and without that QML module the whole Personalization plugin failed to load
  (`MainObjErr`), hiding the Wallpaper page and making the Treeland
  background impossible to change.
- Ubuntu packages updated to `deepin-terminal` `6.6.0-0ubuntu9`,
  `dde-session` `6.3.2-0ubuntu3`, `dde-daemon` `6.3.2-0ubuntu2`,
  `dde-api`/`dde-api-dev` `6.3.2-0ubuntu2` (locale-helper service write
  permissions), `dde-control-center` `6.3.2-0ubuntu2` (and its `-dev`, `-doc`
  and wireless-casting binaries), `dde-seatd` `0.9.3-6` and `treeland`
  `0.12.5-0ubuntu5`; rootfs and live ISO rebuilt (`18eb1b47...e6181038`),
  and the `repo` Release synchronized with 338 files.
- Treeland's launcher waits for a render-capable DRM card with a connected
  display (`30-wait-display-gpu.patch` in the Gentoo `treeland` 0.12.6-r2
  overlay and the same helper in the Ubuntu 0.12.5 snapshot). On hybrid GPU
  machines DDM can start Treeland while the Intel `xe` driver is still
  probing; starting with only NVIDIA or `simpledrm` makes Treeland fall back
  to pixman and leaves the login screen broken.
- Treeland's wallpaper manager now repairs missing output entries when an
  output is renamed after a kernel/graphics update or when its config is
  loaded after the output was published (`31-fix-wallpaper-output-config.patch`
  in Gentoo `treeland` 0.12.6-r2 and the Ubuntu 0.12.5-0ubuntu5 snapshot).
  Otherwise the saved wallpaper config only listed the stale `eDP-1` output,
  leaving the Control Center wallpaper map empty and ignoring wallpaper
  changes on `eDP-2`. The installed Ubuntu system and its `eDP-2` config entry
  were updated to `treeland` `0.12.5-0ubuntu5`.

### 2026-12-28 — Deepin Terminal 6.6.0 fixes and Ubuntu package refresh

- `deepin-terminal` 6.6.0 restores the full Kitty graphics protocol in the
  rewritten `DTerminalParser`/`DTerminalScreen` (transmit/display/place/delete,
  chunked base64 uploads, file media safeguards, cropping/scaling, zlib,
  placement scrolling/resize anchoring, opacity, ids and cursor policy) and
  reverts Nerd Font fallback glyphs to Qt's natural text layout so wide icons
  are no longer clipped to one cell. TUI mouse reporting now encodes right and
  middle drag motion and button release events correctly.
- Ubuntu packaging rebuilds `deepin-terminal` `6.6.0-0ubuntu8` with the same
  fixes and refreshes the signed APT repository index.
- Ubuntu 26.04 rootfs is upgraded to DDE 6.3.2 / `deepin-terminal`
  `6.6.0-0ubuntu8` and the live ISO is rebuilt (`fadb974c...fc75989`);
  the `repo` GitHub Release is synchronized with all 338 repository files.

### 2026-12-27 — DDE 6.3.2 sync

- DDE 6.3.2 core snapshots updated and built for Gentoo: `dde-appearance`
  6.3.2, `dde-application-manager` 6.3.2, `dde-control-center` 3.3.2
  (9bb8d0a), `dde-file-manager` 6.7.0 (47ddb9e/8c8579c), `dde-launchpad`
  6.3.2, `dde-network-core` 6.3.2, `dde-services` 6.3.2, `dde-session`
  6.3.2, `dde-session-shell` 6.3.2, `dde-session-ui` 6.1.1, `dde-shell`
  6.3.2, `dde-tray-loader` 6.3.2 and `deepin-service-manager` 6.3.2.
  The multi-widget dock layout, drag reorder, Widgets settings section and
  official weather applet remain merged in the snapshots.
- Supporting packages updated: `util-dfm` 1.4.7 (required by the new smart
  directory / search APIs in file manager), `dde-calendar` 6.6.14,
  `deepin-anything-dkms` 7.1.4, `deepin-fcitx5configtool-plugin` 6.1.1 and
  `deepin-pw-check` 6.1.1.
- `deepin-pdfium` 1.6.0 switches to the new self-contained PDF engine (no
  more third-party PDFium patches); the snapshot adds the missing
  `<cstdint>` include for GCC 16.
- `deepin-kwin` 6.1.72 rebases the overlaid patches onto the new upstream
  release (the Wayland executable removal patch is regenerated for 6.1.72)
  and adds a Qt 6.12 `QString::arg(char16_t)` cast fix.
- `deepin-compressor` 6.6.0 adopts the rewritten archive backend: Qt
  Core/DBus/Gui/Widgets/Concurrent/Core5Compat + DtkWidget, libarchive,
  libzip, minizip-ng, bzip2, xz-utils, zlib, glib/gio and OpenSSL; the
  statically built `pzip` helper installs to `/usr/lib/deepin-compressor/pzip`
  and the obsolete compression plugins and `ld.so.conf.d` entry are gone.
- Go stack: `dde-api` 6.3.2 and `dde-daemon` 6.3.2 snapshots update the
  vendored Go modules, keep the overlay Makefile/locale-gen/gdk-pixbuf fixes
  and import the WirePlumber Bluetooth headset loopback input fix; the
  daemon builds against the matching `dde-api` 6.3.2 tree.
- `dde-clipboard` 6.2.1 follows the LFRon `f213fe0` branch (large XWayland
  screenshot payload retry/SIGPIPE handling).
- `dde-wlroots` 0.20.2-r9 follows enhanced release 16 (`48a2276`, rebased on
  `linuxdeepin/dde-wlroots` `bb17fc4d` with XWayland allowed-actions),
  merging the overlay pixman/Wayland floor relaxations, compressed DMA-BUF
  bounds fix, Xdnd drop/leave fix and a `VK_KHR_portability_subset` guard
  for Vulkan headers without beta subset types.
- `xdg-desktop-portal-dde` 6.3.2 (enhanced `8b28ba86`) adds GSettings
  settings passthrough, `gtk-im-module` forwarding for GTK4 input methods,
  the upstream RemoteDesktop portal and appearance sync; the ebuild adds
  `gsettings-qt6`, `libxkbcommon` and `gsettings-desktop-schemas`.
- `treeland` 0.12.6 (enhanced `040517fd`, upstream `5cdc6ef0`) rebases the
  overlay window effects, GXDE portal, rounded undecorated windows, window
  avoidance/slide planner and lockscreen/capture fixes onto the new tree;
  it builds against `dde-wlroots` 0.20.2-r9.
- `deepin-terminal` 6.6.0 is adopted on the rewritten `DTerminal*` widget:
  the overlay snapshot ports pixel-size reporting, graphics placements and
  Sixel/Kitty image rendering, fixes TUI mouse-mode reporting
  (`programUsesMouseChanged` wiring/state) and confines automatically sized
  images to the terminal column width.

## Wallpapers and documentation

- [`docs/wallpapers.md`](docs/wallpapers.md) — current and historical
  wallpaper sets and their sources.
- [`docs/status.md`](docs/status.md) — current state, known gaps and caveats.
- [`docs/session.md`](docs/session.md) — session model and useful checks.
- [`docs/deepin-app-coverage.md`](docs/deepin-app-coverage.md) — upstream
  application coverage.
- [`docs/upstream-refs/`](docs/upstream-refs) — packaging references from
  Arch and Fedora.

## Upstream and source snapshots

The overlay follows two upstream lines:

- [Deepin official](https://github.com/linuxdeepin) for DDE, DTK and the
  application sources;
- [Fedora DDE Remix](https://github.com/Fedora-Remix-DDE) for the Fedora
  port and the treeland/ddm/dde-seatd/portal fixes tracked here.

Patches are authored and reviewed in this overlay first. When a package
needs vendored Go modules or a source tree with patches already merged, a
standalone build-ready snapshot is kept under
`https://github.com/Gentoo-deepinDE/<package>` and tagged for the upstream
release (for example `6.3.2`, `6.7.0`, `6.6.0`, `1.0.8-beta3-dtk6-r2`). Ebuilds and
`ubuntu-dde` consume those tags directly; the snapshots contain no `debian/`
directory and no longer require build-time patch series.

## Not packaged

Closed-source or otherwise unavailable components are intentionally excluded,
including Deepin ID / cloud sync, the lastore update backend,
`deepin-authenticate` and the proprietary Deepin Browser (which additionally
requires vendor authorization). Qt 5-only applications that have not been
ported to the current stack are also out of scope.

## Repository layout

```text
acct-group/     service groups
acct-user/      service users
dde-base/       DDE packages and the desktop meta package
docs/           status, session and coverage documentation
metadata/       overlay metadata
patches/        shared patches
profiles/       overlay profile
scripts/        helper scripts
```

## License

The overlay's ebuilds, patches and documentation are distributed under
GPL-3.0-or-later; see `LICENSE`. Vendored upstream files keep their own
licenses.

## Acknowledgements

- [Deepin / UnionTech](https://github.com/linuxdeepin) — DDE, DTK and the
  application sources.
- [GXDE OS Team](https://github.com/GXDE-OS) — GXDE AI See and GXDE AI
  Core, the drag-and-drop AI hub and its backend ported here to DTK 6 /
  DDE 6.3.
- [Fedora DDE Remix](https://github.com/Fedora-Remix-DDE) — many
  treeland/ddm/dde-seatd/portal fixes tracked here originate from their
  specs and patches.
