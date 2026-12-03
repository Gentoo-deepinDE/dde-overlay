# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for the Deepin Desktop Environment on X11 (Qt6 port)"
HOMEPAGE="https://github.com/linuxdeepin/"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"

# Only packages that actually exist in this overlay are listed.  dde-dock,
# dde-control-center and dde-file-manager are added after their Qt6 ports.
RDEPEND="
	uos-dde/dtkcommon
	uos-dde/dtklog
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
	uos-dde/dtkdeclarative
	uos-dde/dtksystemsettings

	uos-dde/dde-qt-dbus-factory
	uos-dde/dde-api
	uos-dde/dde-app-services
	uos-dde/dde-daemon
	uos-dde/startdde
	uos-dde/dde-session
	uos-dde/dde-launchpad
	uos-dde/dde-dock
	uos-dde/dde-tray-loader
	uos-dde/dde-appearance
	uos-dde/dde-calendar
	uos-dde/dde-polkit-agent
	uos-dde/deepin-terminal
	uos-dde/dde-control-center
	uos-dde/dde-default-settings
	uos-dde/dde-session-ui
	uos-dde/deepin-desktop-schemas
	uos-dde/deepin-wallpapers
	uos-dde/deepin-sound-theme
	uos-dde/deepin-gtk-theme
	uos-dde/deepin-icon-theme
	uos-dde/deepin-kwin
	uos-dde/dde-wallpaper

	sys-apps/dbus
	sys-auth/polkit
	sys-fs/udisks:2
	sys-power/upower
	net-misc/networkmanager
	gnome-base/gnome-keyring
	media-video/pipewire
	media-video/wireplumber
	x11-misc/xdg-user-dirs
"

S="${WORKDIR}"

pkg_postinst() {
	elog "This meta package provides the DDE X11 session core."
	elog "Select the 'deepin' X11 session at the display manager."
	elog "dde-dock, dde-control-center and dde-file-manager are still being"
	elog "ported and are not pulled in yet."
}
