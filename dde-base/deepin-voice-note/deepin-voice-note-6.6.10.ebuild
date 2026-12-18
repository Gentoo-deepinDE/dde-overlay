# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin voice notes and memo application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-voice-note"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/${PV}/${PN}-${PV}.tar.xz -> ${PN}-${PV}.tar.xz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libxml2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtwebchannel:6
	dev-qt/qtwebengine:6
	media-libs/gst-plugins-base
	media-libs/gst-plugins-good
	media-libs/gstreamer
	media-plugins/gst-plugins-pulse
	dde-base/deepin-movie-reborn
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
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
		-DVERSION=${PV}
		-DSUPPROT_DMR=ON
		-DCMAKE_INSTALL_PREFIX=/usr
	)
	cmake_src_configure
}
