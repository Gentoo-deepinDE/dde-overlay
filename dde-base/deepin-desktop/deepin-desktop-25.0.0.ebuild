# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for the Deepin Desktop Environment (DDE) Wayland desktop"
HOMEPAGE="
	https://github.com/linuxdeepin/
	https://github.com/orgs/Fedora-Remix-DDE/repositories
	https://github.com/Fedora-DDE-Remix/Deepin-Desktop-Environment
"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"

IUSE="+apps"

# The DDE components are packaged separately in this overlay.  This meta
# package follows the dde-desktop comps group from the Fedora DDE Remix
# specs; it does not build any upstream repository itself.
RDEPEND="
	uos-dde/dtkcommon
	uos-dde/dtklog
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
	uos-dde/dtkdeclarative
	uos-dde/dtksystemsettings

	uos-dde/dde-daemon
	uos-dde/dde-session
	uos-dde/dde-shell
	uos-dde/dde-launchpad
	uos-dde/dde-control-center
	uos-dde/dde-application-manager
	uos-dde/dde-tray-loader
	uos-dde/dde-appearance
	uos-dde/dde-api
	uos-dde/dde-services
	uos-dde/dde-app-services
	uos-dde/dde-seatd
	uos-dde/dde-polkit-agent
	uos-dde/dde-network-core
	uos-dde/deepin-service-manager
	uos-dde/xdg-desktop-portal-dde

	uos-dde/dde-file-manager
	uos-dde/dde-grand-search
	uos-dde/util-dfm
	uos-dde/gio-qt
	uos-dde/gsettings-qt

	uos-dde/deepin-desktop-base
	uos-dde/deepin-desktop-schemas
	uos-dde/deepin-default-settings
	uos-dde/deepin-icon-theme
	uos-dde/deepin-gtk-theme
	uos-dde/deepin-sound-theme
	uos-dde/deepin-account-faces
	uos-dde/deepin-wayland-protocols
	uos-dde/treeland
	uos-dde/treeland-protocols
	uos-dde/ddm

	sys-apps/dbus
	sys-auth/polkit
	sys-fs/udisks:2
	sys-power/upower
	net-misc/networkmanager
	app-crypt/gnome-keyring
	app-i18n/fcitx:5
	media-video/pipewire
	media-video/wireplumber
	sys-apps/xdg-desktop-portal
	sys-apps/xdg-desktop-portal-gtk
	x11-misc/xdg-user-dirs

	apps? (
		uos-dde/dde-calendar
		uos-dde/dde-clipboard
		uos-dde/deepin-terminal
		uos-dde/deepin-editor
		uos-dde/deepin-image-viewer
		uos-dde/deepin-draw
		uos-dde/deepin-reader
		uos-dde/deepin-scanner
		uos-dde/deepin-compressor
		uos-dde/deepin-screen-recorder
		uos-dde/deepin-system-monitor
		uos-dde/deepin-voice-note
		uos-dde/deepin-font-manager
		uos-dde/deepin-music
		uos-dde/deepin-fcitx5configtool-plugin
		uos-dde/deepin-qt6integration
	)
"

S="${WORKDIR}"

pkg_postinst() {
	elog "This is a meta package.  The DDE components are provided by"
	elog "separate uos-dde/* ebuilds in this overlay."
	elog "Start a Wayland session with the treeland or dde session desktop file."
}
