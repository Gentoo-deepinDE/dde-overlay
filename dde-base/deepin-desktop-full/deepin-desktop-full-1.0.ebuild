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

# 去他丫的 QtWebEngine。
# 就为了 deepin-editor 一个 Markdown 预览，CMake 直接拖进来一整套
# Chromium/V8/Google 工具链：nodejs 几千个目标、Chromium 几万个目标，
# 编译几小时，内存干到 30G 附近，磁盘再啃掉几个 G。
# 这不是装编辑器，这是给电脑上刑，还是给 Google 免费当编译农场。
# 所以 deepin-editor 直接踢出总 meta，编辑器用本机 app-editors/mousepad：
## 写文本够用、秒开、依赖干净，不伺候 Chromium 这尊大佛。

RDEPEND="
	dde-base/deepin-desktop
	dde-base/deepin-desktop-config
	dde-base/xdg-desktop-portal-dde
	dde-base/dde-shell
	dde-base/dde-file-manager
	dde-base/dde-session-shell
	dde-base/dde-clipboard
	dde-base/dde-wallpaper
	dde-base/dde-network-core
	dde-base/dde-application-manager
	dde-base/deepin-desktop-theme
	dde-base/deepin-service-manager
	dde-base/deepin-screensaver
	dde-base/deepin-pdfium
	dde-base/ddm
	dde-base/treeland
	dde-base/deepin-anything-dkms
	dde-base/libimagevisualresult

	dde-base/mpris-qt6
	dde-base/deepin-music
	dde-base/deepin-movie-reborn
	dde-base/deepin-album
	dde-base/deepin-camera
	dde-base/deepin-image-viewer

	dde-base/dde-shell-weather-plugin
	dde-base/deepin-lianliankan
	dde-base/deepin-gomoku
	dde-base/deepin-calculator
	dde-base/deepin-compressor
	dde-base/deepin-font-manager
	dde-base/deepin-reader
	dde-base/deepin-draw
	dde-base/deepin-screen-recorder
	dde-base/deepin-log-viewer
	dde-base/deepin-downloader
	dde-base/deepin-boot-maker
	dde-base/deepin-system-monitor
	dde-base/deepin-diskmanager
	app-editors/mousepad
	dde-base/dde-grand-search

	dde-base/deepin-fcitx5configtool-plugin
	dde-base/deepin-ocr-plugin-manager
"

pkg_postinst() {
	elog "This meta package pulls in the complete Deepin 25 desktop,"
	elog "including the DDE session, portal, themes and all application"
	elog "packages currently packaged in this overlay."
}
