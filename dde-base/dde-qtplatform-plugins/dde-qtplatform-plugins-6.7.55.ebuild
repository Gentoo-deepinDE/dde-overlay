# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

QT_PV="6.11.3"

DESCRIPTION="Deepin DTK Qt6 platform plugin (dxcb)"
HOMEPAGE="https://github.com/linuxdeepin/qt5platform-plugins"
SRC_URI="
	https://github.com/linuxdeepin/qt5platform-plugins/archive/${PV}/qt5platform-plugins-${PV}.tar.gz -> ${P}.tar.gz
	https://download.qt.io/official_releases/qt/6.11/${QT_PV}/submodules/qtbase-everywhere-src-${QT_PV}.tar.xz -> qtbase-everywhere-src-${QT_PV}.tar.xz
"

S="${WORKDIR}/dde-qtplatform-plugins-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[dbus,gui,opengl,widgets]
	media-libs/fontconfig
	media-libs/mesa[opengl]
	sys-apps/dbus
	sys-apps/util-linux
	x11-libs/cairo
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/libXrender
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/xcb-util
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-image
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-renderutil
	x11-libs/xcb-util-wm
"
DEPEND="${RDEPEND}
	dev-libs/libinput
	sys-libs/mtdev
	x11-libs/libdrm
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"

src_unpack() {
	mkdir -p "${WORKDIR}/qt-xcb-headers" || die
	tar -xzf "${DISTDIR}/${P}.tar.gz" -C "${WORKDIR}" || die

	# dxcb needs Qt's internal XCB platform headers.  Gentoo does not
	# install them, so extract that directory from the matching Qt source.
	tar -xJf "${DISTDIR}/qtbase-everywhere-src-${QT_PV}.tar.xz" \
		-C "${WORKDIR}/qt-xcb-headers" --strip-components=5 \
		"qtbase-everywhere-src-${QT_PV}/src/plugins/platforms/xcb" || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DDTK5=OFF
		-DBUILD_TESTING=OFF
		-DQT_XCB_PRIVATE_HEADERS="${WORKDIR}/qt-xcb-headers"
	)
	cmake_src_configure
}
