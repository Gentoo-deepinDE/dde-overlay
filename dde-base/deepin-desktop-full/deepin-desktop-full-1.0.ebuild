# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for a complete Deepin 25 desktop (core + all apps)"
HOMEPAGE="https://github.com/linuxdeepin/"
SRC_URI=""

S="${WORKDIR}"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	uos-dde/deepin-desktop
	uos-dde/deepin-desktop-config
	uos-dde/xdg-desktop-portal-dde
	uos-dde/dde-shell
	uos-dde/dde-file-manager
	uos-dde/dde-session-shell
	uos-dde/dde-clipboard
	uos-dde/dde-wallpaper
	uos-dde/dde-network-core
	uos-dde/dde-application-manager
	uos-dde/deepin-desktop-theme
	uos-dde/deepin-service-manager
	uos-dde/deepin-screensaver
	uos-dde/deepin-pdfium
	uos-dde/ddm
	uos-dde/treeland
	uos-dde/deepin-anything-dkms
	uos-dde/libimagevisualresult

	uos-dde/mpris-qt6
	uos-dde/deepin-music
	uos-dde/deepin-movie-reborn
	uos-dde/deepin-album
	uos-dde/deepin-camera
	uos-dde/deepin-image-viewer

	uos-dde/dde-shell-weather-plugin
	uos-dde/deepin-lianliankan
	uos-dde/deepin-gomoku
	uos-dde/deepin-calculator
	uos-dde/deepin-compressor
	uos-dde/deepin-font-manager
	uos-dde/deepin-reader
	uos-dde/deepin-draw
	uos-dde/deepin-screen-recorder
	uos-dde/deepin-log-viewer
	uos-dde/deepin-downloader
	uos-dde/deepin-boot-maker
	uos-dde/deepin-system-monitor
	uos-dde/deepin-diskmanager
	uos-dde/deepin-editor
	uos-dde/dde-grand-search

	uos-dde/deepin-fcitx5configtool-plugin
	uos-dde/deepin-ocr-plugin-manager
"

pkg_postinst() {
	elog "This meta package pulls in the complete Deepin 25 desktop,"
	elog "including the DDE session, portal, themes and all application"
	elog "packages currently packaged in this overlay."
}
