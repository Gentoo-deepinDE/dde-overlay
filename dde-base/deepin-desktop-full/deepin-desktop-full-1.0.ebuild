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
#
# deepin-camera 也先不放进总 meta：libcam 还在用 FFmpeg 7 已经删掉的
# channels/channel_layout/sample_fmts 一套老 API，需要单独移植，别拖累整体安装。
# 写文本够用、秒开、依赖干净，不伺候 Chromium 这尊大佛。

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
	app-editors/mousepad
	uos-dde/dde-grand-search

	uos-dde/deepin-fcitx5configtool-plugin
	uos-dde/deepin-ocr-plugin-manager
"

pkg_postinst() {
	elog "This meta package pulls in the complete Deepin 25 desktop,"
	elog "including the DDE session, portal, themes and all application"
	elog "packages currently packaged in this overlay."
}
