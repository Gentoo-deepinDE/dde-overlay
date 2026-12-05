# dde-shell-fashion-addon

Adds the classic three-island fashion mode as a fourth dock mode to
`dde-shell` 6.2.2 without modifying the base `dde-shell` package.

## What it installs

* `/usr/lib64/dde-shell-fashion-addon/plugins/org.deepin.ds.dock.so`
* `/usr/share/dde-shell-fashion-addon/packages/org.deepin.ds.dock/`
* `/usr/share/dde-shell-fashion-addon/packages/org.deepin.ds.dock.taskmanager/`
* `/usr/share/dde-shell-fashion-addon/packages/org.deepin.ds.dock.tray/`
* `/usr/share/dde-shell-fashion-addon/packages/org.deepin.ds.notificationbubble/`
* `/etc/systemd/user/dde-shell@DDE.service.d/50-dde-shell-fashion-addon.conf`

The drop-in prepends the private package and plugin directories through
`DDE_SHELL_PACKAGE_PATH` and `DDE_SHELL_PLUGIN_PATH`. All other dock packages
and plugins continue to come from the installed `dde-shell`.

## Behaviour

* The existing fashion mode keeps its overflow popup and is labelled
  `时尚模式`.
* The new mode is labelled `DeepinV23Beta2时尚模式` and keeps every task on the
  dock, shrinking icons to fit the available width, like the classic
  `dde-dock` fashion mode.
* The new mode draws the left, center and right dock areas as three separate
  rounded islands. Each island owns its behind-window blur area, its pointer
  glow and its rounded content clip, so highlights and blur cannot leak into
  the gaps or outside the corners.
* The right island stacks the tray icons above the clock; both rows keep their
  natural size and are centered in the island. The date/time plugin is told to
  use its one-line fashion layout.
* The tray stays visible in both fashion modes.
* The new mode only supports the top and bottom dock positions, matching the
  floating dock geometry.
* The notification bubble layer is shifted eight pixels higher so popups do
  not overlap the floating dock. Notification bubbles keep their own card
  background and do not enable a window-wide blur.

## Compatibility

The add-on is built from the same upstream sources and the same base patches
as `dde-base/dde-shell-6.2.2`, then installs only the changed dock components.
The ebuild depends on `~dde-base/dde-shell-6.2.2`, so rebuild both when moving
to a new dde-shell version. The same delta can be reused for Fedora or an
official dde-shell build by shipping the patched dock plugin and the private
package/plugin directories, then setting the two environment variables above.
