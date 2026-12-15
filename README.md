# dde-overlay

Gentoo overlay for the **Deepin 25 community DDE 6.3.x** desktop on X11 and
Wayland.

The overlay packages the community DDE 6.3.x stack and the Qt 6 / DTK 6
libraries it depends on. It targets the community edition only and does not
ship the closed-source Deepin services.  The current snapshot follows the
2026-12-14 Fedora DDE Remix update, with the official 2026-12-15/16 Deepin updates and local window-effect/portal/API additions below.

## Latest update (2026-12-16)

- Official Deepin/DTK sync: `dtkcommon`, `dtklog`, `dtkcore`, `dtkgui`,
  `dtkwidget` and `dtkdeclarative` 6.7.57, `dde-qtplatform-plugins` and
  `deepin-qt6integration` 6.7.57, `deepin-desktop-base` 2026.12.10,
  `dde-file-manager` 6.6.15, `deepin-camera` 6.5.52,
  `deepin-system-monitor` 6.5.53, `deepin-album` 6.0.72,
  `deepin-reader` 6.6.7 and `deepin-image-viewer` 6.1.8.  Upstream fixes
  made the old system-monitor tray-size and image-viewer raw-plugin null
  device patches obsolete.
- `deepin-camera` 6.5.52 carries `01-cmake-minimum-version.patch` through
  `06-ffmpeg9-codec-fields.patch`: CMake 4 compatibility, FFmpeg 8/9
  removed symbol compat wrappers, C23 prototype fixes, the legacy
  `FF_PROFILE_*` aliases, `AVChannelLayout`/`va_x11.h` updates and an
  FFmpeg 9 guard for the removed `AVCodec.sample_fmts` and
  `supported_samplerates` fields (the functions are called through the
  existing `dlopen` loader, not linked directly).  `deepin-system-monitor`
  6.5.53 carries `02-fix-icu-error-name.patch` for ICU 78 headers that no
  longer declare the versioned `u_errorName_78` spelling.
- `treeland` 0.12.4-r5 updates `13-window-effects-and-gxde-portal.patch`
  with per-window drag translucency, Wobbly Windows, window-close shatter
  and the GXDE AI See portal (`org.gxde.Portal`): `treeland-sd` registers
  the service on the desktop session bus and proxies it to
  `org.deepin.Compositor1` on the system bus, exposing
  `DragStarted`/`DragEnded`/`PortalDropped`/`PortalClosed`/
  `FullscreenChanged`, `BeginPortal`/`CancelPortal`/`ListWindows`/
  `GetLayout`, an exploded window overview and native drop redirection.
  Synthesized Qt Quick hover-leave events are filtered while the portal
  is active so they cannot clear the redirected drag focus.
- `dde-control-center` 6.3.0-r4 merges the Treeland effect switches
  (`effectWindowDragTranslucency`, `effectWindowWobble`,
  `effectWindowCloseShatter`) into its snapshot, shows the switches in
  Personalization -> Window effects and loads/unloads the X11 `fallapart`
  effect for close shatter; translations are included for zh_CN, zh_TW
  and zh_HK.  The high effect-level preset in Treeland now contains 35
  switches.
- New `dde-ai-port` 0.1.0: a local OpenAI-compatible HTTP API port on a
  configurable TCP port (`listenPort`, default 17890, DConfig
  `org.deepin.dde.ai`), with configurable upstream endpoint, `openai` or
  `anthropic` protocol, API key and model, pluggable
  `ProtocolAdapter`/`AdapterRegistry`, `DDE_AI_PORT_*` environment
  overrides and `/health`, `/v1/models`, `/v1/chat/completions`
  endpoints.  Source snapshot:
  https://github.com/Gentoo-deepinDE/dde-ai-port tag `0.1.0`.

## Latest update (2026-12-15)

- `treeland` 0.12.4-r4 adds `11-round-xwayland-undecorated-windows.patch`
  and `12-round-undecorated-wayland-toplevels.patch`: managed X-Wayland
  windows that request no server-side border (frameless or
  client-decorated X11 windows such as QQ) keep the compositor corner
  radius when no Decoration.qml item is created, and undecorated Wayland
  xdg-toplevels whose content geometry fills the whole surface (no CSD
  shadow margins, such as Clash Verge with decorations disabled) are
  rounded too.  Override-redirect X11 menus/tooltips, client-side
  decorated Wayland windows and Wayland popups stay square.
- `treeland` 0.12.4-r1 raises `MaxBackgroundBlurRects` in waylib from 64
  to 512 so the three rounded fashion dock islands keep their exact blur
  region instead of falling back to a bounding rectangle that blurred the
  gaps between islands.
- `dde-wlroots` 0.20.2-r6 adds `03-dmabuf-allow-compressed-size.patch`:
  the wlroots `lseek` stride * height bound now only applies to linear or
  implicit DMA-BUFs.  With Intel Xe compressed modifiers (for example
  `4_TILED_MTL_RC_CCS` on small buffers) the GEM allocation can be smaller
  than stride * height, so wlroots rejected a valid Xwayland buffer with a
  Wayland protocol error, Xwayland exited and all X11 clients such as QQ
  crashed with it.  `treeland` 0.12.4-r2 is rebuilt against the patched
  static libdde-wlroots.a.

## Latest update (2026-12-14)

- Fedora DDE Remix 2026-12-13 fixes: `dde-shell` 6.3.0-r4 anchors the
  taskbar app menu to the panel window, restores menu/tooltip ownership
  before delegate destruction and hardens tray popups; `dde-file-manager`
  6.6.13-r5 uses a non-grabbing address-bar completer on Wayland;
  `dde-control-center` 6.3.0-r2 reads the Treeland font state and
  `dde-appearance` 6.3.0-r2 normalizes stale font ids at startup.
- Wayland stack moved to `treeland` 0.12.4 (enhanced 49c0ddc) and
  `dde-wlroots` 0.20.2-r5 (enhanced 9bb37ab).
- Official releases: `dde-session-shell` 6.3.0, `dde-session-ui` 6.1.0,
  `dde-services` 6.3.0, `dde-calendar` 6.6.13, `deepin-screensaver` 6.6.0,
  `deepin-calculator` 6.6.1, `deepin-compressor` 6.5.43,
  `deepin-pw-check` 6.1.0, `deepin-fcitx5configtool-plugin` 6.1.0,
  `deepin-image-viewer` 6.1.7, `deepin-icon-theme` 2026.12.10 and
  `deepin-desktop-theme` 1.2.0.
- `deepin-wallpapers` 1.7.28-r1 now installs the full 44-image set that
  Ubuntu ships (Deepin photo collection, Unsplash set and platform
  defaults); `deepin-wallpapers-classic` 1.0-r1 adds 58 historical images from
  Deepin 15/20/23 and the UOS Home extras, installed flat with era
  prefixes so the control center wallpaper picker lists them.
- New `librofd-ffi` 0.4.0 provides the OFD reader ABI; `deepin-reader`
  links it and gains OFD support.

## Target stack

| Component | Choice |
|---|---|
| Release line | Deepin 25 community DDE 6.3.x |
| Toolkit | Qt 6.12, DTK 6.7.56 |
| Compiler | GCC / libstdc++ (userspace only) |
| X11 session | LightDM + `dde-session` + `dde-shell` + `kwin_x11` |
| Wayland session | `ddm` + `treeland` + `dde-shell` |

The kernel is outside this overlay and may still be built with LLVM/clang.

## Wallpapers

See [`docs/wallpapers.md`](docs/wallpapers.md) for the current and
historical wallpaper sets and their sources.

## Upstreams

The overlay receives changes through two paths: directly from Deepin
official, and through the Fedora DDE Remix port.

```text
Deepin official
  https://github.com/linuxdeepin
        │
        ├──────────────────────────────┐
        │ original source              │ original source
        ▼                              │
Fedora DDE Remix                       │
  https://github.com/Fedora-Remix-DDE  │
        │ Qt 6 port, Fedora fixes      │
        ▼                              ▼
Gentoo-deepinDE/dde-overlay  (this repository)
  https://github.com/Gentoo-deepinDE/dde-overlay
        │ versions, snapshots, patches and build decisions
        ▼
Gentoo-deepinDE/ubuntu-dde
  https://github.com/Gentoo-deepinDE/ubuntu-dde
        Debian/Ubuntu packaging + Ubuntu archive Qt 6
```

Versions, source snapshots, patches and build decisions are made in this
overlay first.  `ubuntu-dde` consumes the same snapshots and adds the
Debian/Ubuntu packaging; it does not pull from the upstream projects
independently.

## Installation

### With `eselect-repository`

```bash
eselect repository add dde-overlay git https://github.com/Gentoo-deepinDE/dde-overlay.git
emaint sync -r dde-overlay
```

### With a manual `repos.conf` entry

Create `/etc/portage/repos.conf/dde-overlay.conf`:

```ini
[dde-overlay]
location = /var/db/repos/dde-overlay
sync-type = git
sync-uri = https://github.com/Gentoo-deepinDE/dde-overlay.git
auto-sync = yes
priority = 50
```

Then sync the overlay:

```bash
emaint sync -r dde-overlay
```

### Install the desktop

```bash
emerge --ask dde-base/deepin-desktop-full
```

Individual packages live under `dde-base/`:

```bash
eix --category dde-base
```

## Requirements

- GCC with libstdc++ for every userspace package; clang is unsupported.
- Qt 6.12 and the matching Qt WebEngine (6.140) for the Markdown preview
  in `deepin-editor`.
- `dev-qt/qtwebengine` is a full Chromium build. The first install needs
  significant time, RAM and disk space.

## What is included

- DDE session, shell, launcher, control center, tray and notification stack
- `dde-base/dde-shell` carries the three-island fashion dock as patches
  (`13-dock-island-fashion.patch`, `14-notification-bubble-offset.patch`)
- DTK 6 libraries and the DDE service/dbus dependencies
- Deepin 25 applications that have been ported to Qt 6 / DTK 6
- Default settings, themes, icons, wallpapers and portal integration
- `dde-base/deepin-desktop-config` for session and theming defaults
- Meta package `dde-base/deepin-desktop-full` for the complete desktop

## Dock modes and window effects

The fourth dock mode, `DeepinV23Beta2 Fashion Mode` (the three-island
layout), is built from `dde-shell` itself, not from a separate add-on package.  `dde-shell` applies
`13-dock-island-fashion.patch` and `14-notification-bubble-offset.patch`:
the mode adds `DockFashionAlignment` (value 3), draws the left, centre and
right dock areas as separate rounded islands, keeps every task on the dock,
and stacks the tray above the clock.  Select it from Control Center →
Personalization → Desktop and Taskbar → Mode → DeepinV23Beta2 Fashion Mode, or from
the dock context menu.  If an older `dde-shell-fashion-addon` is still
installed, remove it (`emerge -C dde-base/dde-shell-fashion-addon`) and
restart `dde-shell@DDE.service`; the add-on's private QML paths and
systemd drop-in are no longer used.

`dde-control-center` also exposes a "Wobbly windows" switch under
Personalization → Window Effects.  It loads and unloads KWin's built-in
`wobblywindows` effect through `org.kde.kwin.Effects` on X11, and reflects
the real effect state.

## Power mode backend (deepin-power-control)

dde-services applies power modes by exec'ing `/usr/sbin/deepin-power-control`,
an upstream tool this overlay did not package, so the control-center power
plans silently did nothing. `dde-base/deepin-power-control` fills that gap and
picks the backend that answers at call time:

1. `org.freedesktop.UPower.PowerProfiles` on the system bus
2. `/sys/firmware/acpi/platform_profile` (standard kernel interface)

The first install **asks** which backend to pull (no USE default; portage
stops with `exactly-one-of ( ppd tlp tuned sysfs )`):

| USE | Pulls | Who should pick it |
|---|---|---|
| `tlp` | `sys-power/tlp[ppd]` → tlp-pd daemon + tlpctl | **Strongly recommended** for Deepin desktops: the Deepin/UOS power service is built around TLP (it still ships `TlpMode`/`SetTlpMode` for it) |
| `ppd` | `sys-power/power-profiles-daemon` | Stock freedesktop backend |
| `tuned` | `sys-apps/tuned[ppd]` → tuned-ppd | RedHat-style setups |
| `sysfs` | nothing | Third-party or self-managed power setups (e.g. boreas, an out-of-tree tlp): modes go through the kernel `platform_profile` only, zero interference |

If `tlp`, `power-profiles-daemon` or `tuned` is already installed, the ebuild
detects it in `pkg_pretend` and the backend selection is effectively skipped:
the tool talks to the existing daemon over D-Bus automatically, nothing
duplicate is pulled, and only one of the daemons must run at a time.

Switch or confirm the choice later from the control center power page; the
tool also accepts `get` for manual checks.

## Status and documentation

- [`docs/status.md`](docs/status.md) — current state, known gaps and caveats
- [`docs/session.md`](docs/session.md) — session model and useful checks
- [`docs/deepin-app-coverage.md`](docs/deepin-app-coverage.md) — upstream
  application coverage
- [`docs/upstream-refs/`](docs/upstream-refs) — packaging references from Arch
  and Fedora

## Not packaged

Closed-source or otherwise unavailable components are intentionally excluded,
including Deepin ID / cloud sync, the lastore update backend and
`deepin-authenticate`. Qt 5-only applications that have not been ported to the
current stack are also out of scope.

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
GPL-3.0-or-later; see `LICENSE`. The bump from the previous GPL-2.0
statement keeps the wording consistent with the GPL-3+ upstream sources
this overlay derives from (the Fedora DDE Remix specs and patches and
the Deepin community stack). Vendored upstream files keep their own
licenses.

## Upstream and source snapshots

The overlay follows two upstream lines:

- [Deepin official](https://github.com/linuxdeepin) for DDE, DTK and the
  application sources;
- [Fedora DDE Remix](https://github.com/Fedora-Remix-DDE) for the Fedora
  port and the treeland/ddm/dde-seatd/portal fixes tracked here.

Patches are authored and reviewed in this overlay first.  When a package
needs vendored Go modules or a source tree with patches already merged, a
standalone build-ready snapshot is kept under
https://github.com/Gentoo-deepinDE/<package>; the overlay remains the source
of truth for the patch set.  Ubuntu packaging in
https://github.com/Gentoo-deepinDE/ubuntu-dde consumes the same snapshots.

## Acknowledgements

- [Deepin / UnionTech](https://github.com/linuxdeepin) — DDE, DTK and the
  application sources.
- [Fedora DDE Remix](https://github.com/Fedora-Remix-DDE) — many
  treeland/ddm/dde-seatd/portal fixes tracked here originate from their
  specs and patches, which is also what this overlay's GPL-3+ wording
  follows.
