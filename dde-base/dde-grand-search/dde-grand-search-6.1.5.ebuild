# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake gnome2-utils xdg-utils

DESCRIPTION="DDE global search service, launcher UI, dock plugin and preview plugins"
HOMEPAGE="https://github.com/linuxdeepin/dde-grand-search"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/lucene++
	dev-libs/boost
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	media-libs/libjpeg-turbo
	media-libs/taglib
	media-video/ffmpeg
	media-video/ffmpegthumbnailer
	dde-base/dde-shell
	dde-base/dde-tray-loader
	dde-base/deepin-desktop-base
	dde-base/deepin-pdfium
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/util-dfm
"
DEPEND="${RDEPEND}
	x11-base/xorg-proto
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DQT_VERSION_MAJOR=6
		-DBUILD_OS_VERSION=25
		-DVERSION=${PV}
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)"
	)
	cmake_src_configure
}

pkg_postinst() {
	gnome2_schemas_update
	xdg_desktop_database_update
	xdg_icon_cache_update
	elog "dde-grand-search provides the tray quick-panel entry (grand-search)."
	elog "Restart dde-tray-loader.target and dde-shell@DDE.service after installation:"
	elog "  systemctl --user restart dde-tray-loader.target"
	elog "  systemctl --user restart dde-shell@DDE.service"
}

pkg_postrm() {
	gnome2_schemas_update
	xdg_desktop_database_update
	xdg_icon_cache_update
}
