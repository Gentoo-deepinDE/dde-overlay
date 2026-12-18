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

# deepin-editor 的 Markdown 预览依赖 QtWebEngine（Chromium/V8/nodejs）。
# 按需求把它纳入总 meta；首次构建会拖进 nodejs 和整套 Chromium，
# 耗时较长、内存和磁盘占用都很高，构建前请预留足够资源。

# 体验修复通过版本下限锁进 meta：greeter 密码框、HiDPI 剪贴板复制、
# 门户录屏/截图、第三方壁纸，以及 ddm/treeland 的最新同步线。

RDEPEND="
	dde-base/deepin-desktop
	dde-base/deepin-desktop-config
	>=dde-base/xdg-desktop-portal-dde-1.1.12-r1
	>=dde-base/dde-shell-6.2.2-r2
	dde-base/dde-file-manager
	>=dde-base/dde-session-shell-6.2.2-r1
	>=dde-base/dde-clipboard-6.1.39-r1
	dde-base/dde-wallpaper
	dde-base/dde-network-core
	dde-base/dde-application-manager
	dde-base/deepin-desktop-theme
	dde-base/deepin-service-manager
	dde-base/deepin-screensaver
	dde-base/deepin-pdfium
	>=dde-base/dde-daemon-6.2.2-r1
	dde-base/deepin-power-control
	>=dde-base/ddm-0.5.0-r2
	>=dde-base/treeland-0.12.2-r5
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
	dde-base/deepin-editor

	dde-base/deepin-fcitx5configtool-plugin
	dde-base/deepin-ocr-plugin-manager
	dde-base/deepin-picker
	dde-base/deepin-echoflow
	dde-base/deepin-voice-note
	dde-base/deepin-network-displays
	dde-base/deepin-wallpapers-classic

	dde-base/gxde-ai-core
	dde-base/gxde-ai-see
	dde-base/gxde-k9
"

pkg_postinst() {
	elog "This meta package pulls in the complete Deepin 25 desktop,"
	elog "including the DDE session, portal, themes and all application"
	elog "packages currently packaged in this overlay."
}
