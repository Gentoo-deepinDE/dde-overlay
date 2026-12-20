# dde-overlay

Gentoo overlay for the **Deepin 27 community DDE 6.3.x** desktop on X11 and
Wayland/Treeland.

This overlay packages the community DDE 6.3.1.x stack, the Qt 6 / DTK 6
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
`treeland` 0.12.5 by `13-window-effects-and-gxde-portal.patch`, which
also carries the AI See portal described below.

### GXDE AI See portal (“大爆炸” / big bang)

The portal is a window overview opened by dragging content to the “传送门”
zone of GXDE AI See (`gxde-ai-see`). Hovering a window tile and releasing
performs a native drop into that window, not a clipboard paste. It is
implemented for **both** compositors:

- **Wayland / Treeland:** `treeland` 0.12.5 carries the portal in
  `13-window-effects-and-gxde-portal.patch`. `treeland-sd` registers
  `org.gxde.Portal` on the desktop session bus and proxies it to
  `org.deepin.Compositor1` on the system bus, exposing
  `DragStarted`/`DragEnded`/`PortalDropped`/`PortalClosed`/
  `FullscreenChanged`, `BeginPortal`/`CancelPortal`/`ListWindows`/
  `GetLayout`. Treeland renders the exploded window overview, redirects
  native drops to the hovered window, and filters synthesized Qt Quick
  hover-leave events while the portal is active.
- **X11 (deepin-kwin):** `deepin-kwin` 6.1.70-r1 adds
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
bridge shipped in `dde-session` 6.3.1-r1.  It binds Treeland's
`treeland_output_manager_v2`, `treeland_output_picture_control_v2` and
`treeland_output_uuid_v1` protocols and exposes monitors, primary output,
brightness and color temperature over D-Bus.

| Quick-panel item | Package / change | How it works |
|---|---|---|
| `dde-brightness` | `dde-control-center` 6.3.1-r1 | Reads and writes brightness through the Display1 bridge, which commits the value to each Treeland output's picture control |
| `eye-comfort-mode` | `dde-tray-loader` 6.3.1-r1 | The Wayland blacklist was removed; the plugin switches `ColorTemperatureEnabled`, and the bridge applies 3500 K / 6500 K to every output |
| `wireless-casting` | `dde-control-center` 6.3.1-r2 + `deepin-network-displays` 0.90.5 | Built with `-DENABLE_WIRELESS_CASTING=ON`; the upstream `WIRELESS_CASTING_ENABLED` guard typo is fixed and the `com.deepin.Cooperation.NetworkDisplay` Miracast daemon is packaged so the plugin can activate it through D-Bus. Upstream hides the item when NetworkManager exposes no Wi-Fi P2P interface or no H.264 encoder |
| `network`, `bluetooth`, `airplane-mode`, `dnd-mode`, `clipboard`, `system-monitor`, `sound`, screenshot and media | existing packages | Already provided by the dock plugins; `media` appears while a media player is active by upstream design |

The `dde-treeland-display` unit is enabled through
`dde-session-core.target.wants` and only runs with
`DDE_CURRENT_COMPOSITOR=TreeLand`; X11 keeps the original Display1 service
from `dde-daemon`.

### Language and region switching

`dde-control-center` 6.3.1-r2 keeps the display language and regional format
in sync when a language is selected under **Control Center → Time and date →
Language and region**:

| Setting | Storage | Behavior |
|---|---|---|
| Display language | `LANG` / `LANGUAGE` in `~/.config/locale.conf` and the Accounts user `Locale` property | Changes UI translations after the next login |
| Regional format | DConfig `org.deepin.region-format` (`localeName`, `languageRegion`, `country`, date/time/numeric/currency formats, first day of week) | Read by the tray datetime plugin, calendar and Control Center |
| `LC_*` categories | `~/.config/locale.conf` | Rewritten by `genLocale()` together with the regional format |
| System default | `/etc/locale.conf` | Installer-wide default for system services and the greeter; per-user language changes do not overwrite it |

Changing the display language now resets the default regional format, area
and `LC_*` entries to the new language's region (for example US English sets
`M/d/yy`, `h:mm Ap` 12-hour formats and `en_US`) instead of leaving the
previous language's formats active.  The regional format can still be changed
independently afterwards from the same page.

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
| `dde-base/deepin-terminal` | 6.5.43-r4 | Deepin terminal emulator with Kitty graphics protocol and Sixel image display in the vendored `terminalwidget`, PTY pixel-size reporting and no `libchardet` dependency. Built from its shared snapshot |

These packages consume the shared `Gentoo-deepinDE/<package>` release
snapshots (tags `6.0.12`, `0.90.5`, `0.2.12` and `6.5.43-r4`); the overlay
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

`deepin-terminal` 6.5.43-r4 (shared snapshot tag `6.5.43-r4`) adds image
display to the vendored `terminalwidget` library:

| Capability | Behavior |
|---|---|
| Kitty graphics protocol (primary) | APC `G` transmit/display/place/delete/query; chunked uploads (`m=1`/`m=0`), direct stream (`t=d`), temporary file (`t=t`) and regular file (`t=f`) media for RGB/RGBA/PNG (`f=24/32/100`), optional zlib (`o=z`), source rectangles and scaling (`x/y/w/h/c/r`), pixel offsets (`X/Y`), z-order (`z`, drawn below or above text), opacity (`A`), placement/image ids (`p/i/I`) and cursor policy (`C`) |
| Sixel | DCS `q` parser with raster attributes, palette colors, `!` repeats and `$`/`-` movement; text written over a Sixel area clears it and Sixel placements scroll with the screen |
| Scrollback and redraw | Placements track scrolling, including into scrollback, stay anchored across window resize and line reflow and its scrollback history, and only move with the active scroll region (DECSTBM, insert/delete lines); drawings are clipped to their placement cell rectangle and the terminal grid, can be redrawn below or above text, and scale with terminal font size changes (including Ctrl+wheel zoom) |
| Terminal queries | Primary DA advertises Sixel (`CSI ?62;1;4c`); `CSI 14t`/`16t`/`18t` report text-area pixels, cell pixels and character size; the PTY `winsize` carries `ws_xpixel`/`ws_ypixel` (updated on resize and font change) so `kitten icat` detects the window size |
| Build | Snapshot merges `01-no-chardet.patch`, `02-terminal-graphics-protocols.patch`, `03-terminal-graphics-placement-stability.patch`, `04-terminal-graphics-keep-scrollback-placements.patch` and `05-terminal-graphics-clip-and-zoom.patch`; no build-time patch series and no `libchardet` dependency |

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

### 2026-12-20 — Launcher scroll/sort modes and Control Center Launcher page

- `dde-launchpad` 6.3.1-r1 (snapshot tag `6.3.1-r1`) adds the account avatar
  and username in the windowed bottom bar and fullscreen header, plus
  fullscreen scroll direction and sorting settings backed by DConfig keys
  `fullscreenVerticalScroll` and `fullscreenSortMode`. Vertical mode scrolls
  as one continuous page with optional pinyin/Latin first-letter groups whose
  large letters align horizontally with each group's first row. Horizontal
  paged mode adds an exclusive category grouping mode showing category titles
  and only that category's apps per page. Custom mode keeps the plain
  continuous layout without letters. A fullscreen settings popup exposes both
  options, and zh_CN, zh_HK and zh_TW translations are included.
- `dde-control-center` 6.3.1-r3 (snapshot tag `6.3.1-r3`, asset
  `dde-control-center-6.3.1-r3.tar.xz`) adds a dedicated Launcher settings
  category with the same fullscreen scroll/sort options and windowed sorting,
  backed by the launchpad DConfig and live-reloaded in the launcher.

### 2026-12-20 — Current China administrative divisions in weather applet

- `dde-shell-weather-plugin` 1.6.4-r1 replaces the GeoNames-derived China
  city database with current AreaCity administrative divisions (release
  `2025.251231.260403`, updated 2026-04-03, based on the 2025 National Place
  Name Information Database, Ministry of Civil Affairs and Amap/Tencent
  divisions). Obsolete names are corrected across the whole database, for
  example 垦利县 → 垦利区 (东营市), 文登市 → 文登区 (威海市), and
  长岛县/蓬莱市 → 蓬莱区 (烟台市). The generator now consumes the
  AreaCity level-3 divisions and centre coordinates (converted from GCJ-02 to
  WGS-84) with full pinyin, and tests cover the corrected names and abolished
  divisions.

### 2026-12-20 — Fedora DDE sync: treeland 0.12.5-50, dde-wlroots 0.20.2-11

- `treeland` 0.12.5-r2 builds from shared snapshot tag `0.12.5-r2`,
  rebased onto Fedora DDE Remix treeland-enhanced release 50 (`5650caf`,
  upstream 0.12.5 master `596e8d214`). Upstream adds partial Qt Quick damage
  redraws on GLES2 and Vulkan (`WAYLIB_DAMAGE=off` falls back to full
  redraw), the enhanced Vulkan backend with automatic Vulkan → GLES2 → Pixman
  selection (skipping NVIDIA devices with Vulkan API below 1.3 while keeping
  explicit `WLR_RENDERER=vulkan`), per-output damage history and mirror/layout
  rollback fixes, the backlight udev helper and rules, and opt-in prelaunch
  splash. The overlay window-effect, GXDE AI See portal, close-shatter,
  rounded-corner and window-avoidance/slide-planner patches are rebased and
  merged into the snapshot; Qt < 6.11 still disables the Vulkan renderer
  automatically.
- `dde-wlroots` 0.20.2-r8 builds from shared snapshot tag `0.20.2-ca4ef69`
  (Fedora release 11, rebased onto linuxdeepin/dde-wlroots `eefd0ce` /
  Debian 0.20.2.3): `_NET_WM_STATE` clearing,
  ext-image-copy-capture/screencopy pause/resume support, and per-client
  output mode publication when a re-enabled head gains modes. The snapshot
  merges the pixman/Wayland floor relaxations, printf pnpids generator,
  compressed DMA-BUF bounds fix and Wayland-to-XWayland DnD fix, so the
  ebuild no longer applies a build-time patch series.
- `deepin-gtk-theme` 25.3.7-r2 adds `03-maximized-restore-button.patch`,
  showing the restore glyph on maximized GTK 3 windows in both light and dark
  themes (Fedora 25.3.7-4).
- `docs/upstream-refs/` is refreshed to the current Fedora DDE Remix specs
  and gains `fedora-deepin-gtk-theme.spec`. DDM 0.5.0-20 only adds the RPM
  `service(graphical-login)` provide for Anaconda target discovery, recorded
  in the spec reference without a source change.

### 2026-12-20 — GXDE AI See portal icon

- `gxde-ai-see` 1.0.8_beta3-r8 uses snapshot `1.0.8-beta3-dtk6-r4`: the
  AI See application, tray and Web UI icons use the character-in-box logo
  (`67e9c0aad2d080588687b027442fb3b0.png`), while the 传送门
  (`gxde-ai-see-portal.desktop`) entry keeps its dedicated
  `gxde-ai-see-portal` hicolor icon set generated from the portrait image.

### 2026-12-19 — Deepin Terminal displays Kitty and Sixel images

- `deepin-terminal` 6.5.43-r4 builds from the shared snapshot tag
  `6.5.43-r4`, which merges `01-no-chardet.patch`,
  `02-terminal-graphics-protocols.patch`,
  `03-terminal-graphics-placement-stability.patch`,
  `04-terminal-graphics-keep-scrollback-placements.patch` and
  `05-terminal-graphics-clip-and-zoom.patch`. The vendored
  `terminalwidget` now renders images with the Kitty graphics protocol
  (primary) and Sixel, including chunked stream/file transfers,
  placements with z-order below or above text, scrollback tracking,
  deletion and query replies. Primary DA advertises Sixel;
  `CSI 14t`/`16t`/`18t` and PTY `ws_xpixel`/`ws_ypixel` are reported so
  `kitten icat` detects the window size, and `libchardet` is no longer
  required.
- `03-terminal-graphics-placement-stability.patch` keeps placements
  anchored across window resize and line reflow, and limits placement
  movement to the active scroll region (DECSTBM, insert/delete lines),
  fixing images drifting relative to terminal text.
- `04-terminal-graphics-keep-scrollback-placements.patch` preserves
  scrollback-anchored placements during column reflow, so the first
  image printed during shell startup (viu) is no longer dropped when
  the scrollbar appears and reflows the terminal.
- `05-terminal-graphics-clip-and-zoom.patch` maps placement anchors
  through scrollback reflow, records one history line per row when a
  placement scrolls the screen, clips drawings to the placement cell
  rectangle and terminal grid, and scales images with terminal font size
  changes so Ctrl+wheel zoom shrinks or enlarges images together with
  text.
- Verified with `kitty +kitten icat` (stream/file modes, chunked
  uploads, `--place` and `--z-index`), `viu`, ImageMagick Sixel output,
  window resize/reflow, scrollback reflow, placement bounds, Ctrl+wheel
  zoom scaling and scroll-region tests; the ebuild was built with
  `MAKEOPTS="-j20"` and installed.

### 2026-12-19 — Display language syncs regional format

- `dde-control-center` 6.3.1-r2 (snapshot tag `6.3.1-r2`) updates the
  default regional format, area, numeric/date/time/currency formats and
  `LC_*` entries in `~/.config/locale.conf` whenever the display language
  is changed in Control Center → Time and date → Language and region.
  Previously only `LANG`/`LANGUAGE` changed, leaving the dock datetime and
  other regional formats in the previous language (for example Chinese
  `上午 h:mm`/`yyyy/M/d` formats under a US English session).

### 2026-12-18 — Shared snapshots for Deepin applications

- `deepin-picker` 6.0.12, `deepin-network-displays` 0.90.5 and
  `deepin-echoflow` 0.2.12 now build from the shared
  `Gentoo-deepinDE/<package>` release snapshots (tags `6.0.12`, `0.90.5`,
  `0.2.12`). EchoFlow's CrispASR and ggml submodules are vendored in its
  snapshot (no build-time downloads) and the Fcitx5 C++20, systemd
  working-directory and Treeland/Wayland capsule patches are merged. The
  same snapshots are consumed by the Ubuntu packaging; no Debian or Gentoo
  build-time patch series is applied.
- `deepin-picker` installs its D-Bus service, desktop entry, icon,
  translations and manuals; all three packages were rebuilt and verified on
  Gentoo with Qt 6.12 / DTK 6.

### 2026-12-18 — Metapackage coverage

- `dde-base/deepin-desktop-full` now pulls in every Deepin and GXDE
  application package added to this overlay: `deepin-picker`,
  `deepin-echoflow`, `deepin-voice-note`, `deepin-network-displays`,
  `deepin-wallpapers-classic`, `gxde-ai-core`, `gxde-ai-see` and `gxde-k9`
  in addition to the existing DDE and Deepin apps.

### 2026-12-18 — deepin-kwin 6.1.70

- Updated `deepin-kwin` 6.1.69-r6 to `deepin-kwin` 6.1.70-r1: upstream
  adds the `showdamage` effect, tracks selection lifetime during
  verification, fixes invalid X11 resize when frame extents change, and
  updates blur downsample descriptions.  The overlay patch series
  (`04-remove-kwin-wayland-6.1.69`, window avoidance, planner, close
  animation and multitask portal) rebased on 6.1.70 cleanly.

### 2026-12-18 — Linyaps ecosystem tools

- New `app-containers/linglong-dbus-proxy` 1.3.3.10: `ll-dbus-proxy` D-Bus
  permission proxy for sandboxed Linyaps applications, ported to Qt 6
  (`QRegularExpression`, Qt 6 string APIs) and installed alongside
  `/usr/share/permission/policy/linglong/dbus_map_config`.
- New `app-containers/linglong-cmake-pack` 1.0.0 (`e2b0053`):
  `linglong-build-tool` generates `linglong.yaml` for CMake/Meson/Autotools/
  qmake projects and drives `ll-builder`; a patch drops an install rule for a
  helper script absent from the upstream tree.

### 2026-12-18 — Wireless-display backend

- New `deepin-network-displays` 0.90.5 package providing the
  `com.deepin.Cooperation.NetworkDisplay` D-Bus Miracast backend used by the
  `wireless-casting` quick-panel plugin; includes a GCC 16 pointer-cast fix
  and installs its systemd user unit under `/usr/lib/systemd/user`.

### 2026-12-18 — Deepin Picker and EchoFlow

- New `deepin-picker` 6.0.12 color picker built with Qt 6 / DTK 6, including
  its D-Bus activation service, desktop entry and scalable icon.
- New `deepin-echoflow` 0.2.12 offline Fcitx5 voice input packaged with its
  pinned CrispASR and ggml submodule snapshots; the Fcitx5 addon needed a
  C++20 build flag for current Gentoo Fcitx5 headers.  Install enables and
  starts the user services for active sessions and reloads Fcitx5; the
  ebuild requires `media-video/pipewire[extra]` for `pw-record` so holding
  Right Ctrl actually starts microphone capture.
- `ui-host` now creates the recording capsule as a regular toplevel with a
  Treeland DDE shell surface role (`always_on_top`, keyboard focus refused,
  output position hint) instead of a `Qt.ToolTip` popup.  QtWayland rejected
  the popup (`Failed to create popup ... transientParent`) so nothing was
  shown while speaking; the DDE shell surface is also recreated on Show/Hide
  so remapping the capsule never steals focus from the text field (which
  previously made the service receive `BLUR` and discard the recording).

### 2026-12-18 — Linyaps Store Community Edition from source

- New `app-containers/linglong-store` 3.7.0: builds
  `HanHan666666/flutter-linglong-store` v3.7.0 from the official GitHub
  release source archive with the Flutter 3.50.3 SDK instead of repacking a
  prebuilt AppImage/deb.  The Dart pub cache is attached as an offline
  distfile (`distfiles-2026-12-18`); the bundle installs under
  `/opt/linglong-store`, with `linglong-store` wrapper, main and compat
  `.desktop` files, hicolor icon and AppStream metadata.
- `dde-overlay` now carries `dev-lang/flutter-bin` 3.50.3-r1 (vendored from
  `arrans-overlay` with a pub-cache permission fix) so the Flutter SDK is
  available without enabling a second overlay.

### 2026-12-18 — Treeland quick settings and Linyaps runtime

- `dde-session` 6.3.1-r1 adds `dde-treeland-display`, a Treeland session
  service that exports `org.deepin.dde.Display1` (monitors, primary output,
  brightness and color temperature) over D-Bus.  Installed as a user
  service wanted by `dde-session-core.target`.
- `dde-tray-loader` 6.3.1-r1 loads `libeye-comfort-mode.so` on Wayland;
  `dde-control-center` 6.3.1-r1 builds the wireless-casting plugin with
  `ENABLE_WIRELESS_CASTING=ON` and fixes the `WIRELESS_CASTING_ENABLED` typo.
- New `app-containers/linyaps` 1.14.5, `app-containers/linyaps-box` 2.3.6
  and `app-containers/ll-installer` 1.6.8 packages with the Deepin host-path
  patches and `deepin-linglong` service account.
- `deepin-voice-note` 6.6.10 now depends on
  `media-plugins/gst-plugins-pulse` and `media-libs/gst-plugins-good` so
  the voice-note recorder can open a PulseAudio source.

### 2026-12-18 — Deepin Voice Notes Qt 6 / DTK 6 port

- New `deepin-voice-note` 6.6.10 package: ported upstream 6.6.10 to the
  Qt 6 / DTK 6 stack and built against `libdmr` (from
  `deepin-movie-reborn`) as the audio backend instead of VLC 3.  The
  `SUPPROT_DMR` CMake path now finds and links `libdmr` through pkg-config,
  and the VLC headers/function-pointer code is compiled out under
  `MPV_PLAYENGINE`.  Builds on both Qt 6.10 (Ubuntu 26.04) and Qt 6.12
  (Gentoo), including the missing `QJsonDocument`/JSON includes for newer
  Qt releases.
- The build-ready tree is published as the
  `Gentoo-deepinDE/deepin-voice-note` tag `6.6.10` release asset
  `deepin-voice-note-6.6.10.tar.xz` and consumed without build-time patches
  by both `dde-overlay` and `ubuntu-dde`.
- `treeland` 0.12.5 syncs upstream 0.12.5 (move cursor during interactive
  moves, DTK font tiers, mirror-output exclusion and copy-mode fixes,
  cross-output xdg popup constraints, multitaskview output-hotplug survival
  and workspace/multitask fixes) on top of the Fedora DDE Remix enhanced
  base with the overlay window-effect, GXDE portal, close-shatter and
  avoidance/slide-planner patches merged.  Published as the
  `Gentoo-deepinDE/treeland` tag `0.12.5` release asset.
- `xdg-desktop-portal-dde` 1.1.12-r3 updates to Fedora DDE enhanced
  `9deff600`: upstream 6.3.1 appearance sync, hardened Wayland screenshot
  and PipeWire screencast/consent fixes, native DDE appearance preference
  that preserves GTK settings, and the persisted global-shortcuts fix.
- `dde-session-shell` 6.3.1 syncs upstream 6.3.1 (security-question
  password reset in the session shell, auth-type switching after password
  expiry) with the LightDM Qt 6 visibility and greeter PAM fallback fixes
  merged into the shared snapshot.
- `dde-wlroots` 0.20.2-r7 and `treeland` 0.12.5-r1 fix Wayland → XWayland
  drag-and-drop under Treeland (for example dragging files onto QQ): stop
  sending `XdndLeave` or clearing the negotiated action when `wlr_drag`
  clears its focus after `XdndDrop`, which made X11 targets cancel the drop.
  Treeland is rebuilt so its statically linked wlroots carries the fix.

### 2026-12-17 — Deepin 27 / DDE 6.3.1 sync

- Synced the Deepin 27 DDE 6.3.1 suite: `dde-api`, `dde-appearance`,
  `dde-application-manager`, `dde-control-center`, `dde-daemon`,
  `dde-launchpad`, `dde-network-core`, `dde-services`, `dde-session`,
  `dde-shell`, `dde-tray-loader` and `deepin-service-manager` 6.3.1, plus
  `dde-file-manager` 6.6.16. `dde-control-center` 6.3.1 adds
  `dde-security-question-helper` (built with `libcrypt` and DTK Gui);
  `dde-daemon` 6.3.1 adds accounts security-question support and audio
  event fixes; `dde-shell` 6.3.1 follows the Fedora Remix `fix/crash`
  branch (`bc45065f`); `dde-services` 6.3.1 follows `ff9326c`.
- All overlay patch series for these packages are merged into their
  standalone `Gentoo-deepinDE` snapshots (tags `6.3.1` / `6.6.16`), so the
  ebuilds and Ubuntu packaging consume one build-ready tree. Large snapshot
  archives are attached as `.tar.xz` release assets; the Go snapshots carry
  vendor trees (`dde-api` also carries the Gentoo locale-gen and go-lib
  gdk-pixbuf fixes; `dde-daemon` carries the timezone/wallpaper/config
  fixes and vendored dde-api/wayland).
- `gxde-ai-see` 1.0.8_beta3-r6 uses the merged
  `1.0.8-beta3-dtk6-r2` snapshot: portal blur disabled on both X11 and
  Wayland/Treeland, X11 portal fixes, larger window grid, Gradle test skip,
  and the new rounded logo for the app, portal/tray and Web UI.
- The AI See big-bang portal is available in both compositors: Treeland
  0.12.5 (`13-window-effects-and-gxde-portal.patch`, `treeland-sd`
  proxying `org.gxde.Portal`) and deepin-kwin 6.1.70-r1
  (`08-multitask-portal.patch`, `07-fallapart-over-scale-close.patch` for
  X11 sessions).
- Window-effect persistence: the avoidance/slide switches respect their
  dependency (Stacked avoidance depends on Collision push), X11 writes
  reconfigure KWin immediately, and Qt reports the X11 platform as `xcb`.

### 2026-12-16

- `deepin-kwin` 6.1.61-r1 and `treeland` 0.12.4-r6 add window avoidance and
  slide effects for normal windows: collision push, stacked avoidance,
  slide front/back, work-area clamping (top edge never leaves the screen),
  obstacle avoidance and multi-window packing. Treeland matches the active
  workspace by workspace ID. `dde-control-center` 6.3.0-r5 exposes the
  avoidance subpage and Slide Effects section with translations.
- New `gxde-ai-core` 1.0.3_beta2 and `gxde-ai-see` 1.0.8_beta3-r1 package
  GXDE AI Core and the DTK 6 port of GXDE AI See; `dde-daemon` gets the
  missing-`/etc/timezone` fix; `treeland` 0.12.4-r5 adds per-window drag
  translucency, Wobbly windows, close shatter and the GXDE AI See portal.
- Official Deepin/DTK sync: `dtkcommon`, `dtklog`, `dtkcore`, `dtkgui`,
  `dtkwidget`, `dtkdeclarative`, `dde-qtplatform-plugins`,
  `deepin-qt6integration` 6.7.57, `deepin-desktop-base` 2026.12.10,
  `dde-file-manager` 6.6.15, `deepin-camera` 6.5.52,
  `deepin-system-monitor` 6.5.53, `deepin-album` 6.0.72,
  `deepin-reader` 6.6.7 and `deepin-image-viewer` 6.1.8.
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
release (for example `6.3.1`, `6.6.16`, `1.0.8-beta3-dtk6-r2`). Ebuilds and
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
