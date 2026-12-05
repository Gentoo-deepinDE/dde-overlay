# Status

This overlay tracks the Deepin 25 community DDE 6.2.x stack on Gentoo for
X11 and Wayland sessions.

## Session model

- X11: LightDM + `dde-session` + `dde-shell` + `kwin_x11`
- Wayland: `ddm` + `treeland` + `dde-shell`
- Desktop meta: `dde-base/deepin-desktop-full`
- Config/theme package: `dde-base/deepin-desktop-config`

## Current highlights

- Qt 6.11 / DTK 6 stack is in use for the DDE 25 migration.
- `deepin-desktop-config` provides default theming, portal, and session fixes.
- Most Qt6-ported Deepin applications in scope are packaged; coverage is tracked
  in `docs/deepin-app-coverage.md`.

## Known gaps / caveats

- Some features depend on closed-source or Gentoo-missing services:
  `deepin-authenticate/dareader`, Deepin ID, cloud sync, lastore update backend.
- `deepin-devicemanager` is not packaged (QApt dependency unavailable).
- `deepin-voice-note` is not packaged (upstream Qt5/DTK5 only).
- `deepin-editor` is packaged; its Markdown preview pulls QtWebEngine
  (Chromium/nodejs), so first-time builds are heavy on CPU, memory and disk.
- Treeland/Wayland behavior may vary by GPU/driver; re-login is required after
  compositor updates.

## Operational notes

- Use `doas` for privileged Portage operations on this system.
- `profiles/repo_name` is `dde-overlay`.
