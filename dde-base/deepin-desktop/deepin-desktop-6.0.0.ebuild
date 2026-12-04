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
	dde-base/dtkcommon
	dde-base/dtklog
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/dtkdeclarative
	dde-base/dtksystemsettings

	dde-base/dde-qt-dbus-factory
	dde-base/dde-api
	dde-base/dde-app-services
	dde-base/dde-daemon
	dde-base/dde-session
	dde-base/dde-launchpad
	dde-base/dde-tray-loader
	dde-base/dde-appearance
	dde-base/dde-calendar
	dde-base/dde-polkit-agent
	dde-base/deepin-terminal
	dde-base/dde-control-center
	dde-base/dde-default-settings
	dde-base/dde-session-ui
	dde-base/deepin-desktop-schemas
	dde-base/deepin-wallpapers
	dde-base/deepin-sound-theme
	dde-base/deepin-gtk-theme
	dde-base/deepin-icon-theme
	dde-base/deepin-kwin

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
