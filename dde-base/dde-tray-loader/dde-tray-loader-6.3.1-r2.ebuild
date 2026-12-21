# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin dock tray loader and dock plugins"
HOMEPAGE="https://github.com/linuxdeepin/dde-tray-loader"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.1-r1/${PN}-6.3.1-r1.tar.gz -> ${PN}-6.3.1-r1.tar.gz"

S="${WORKDIR}/${PN}-6.3.1-r1"

# Source snapshot with the Wayland eye-comfort-mode plugin blacklist removed so
# the quick-settings entry works with the Treeland Display1 bridge:
# https://github.com/Gentoo-deepinDE/dde-tray-loader/tree/6.3.1-r1

PATCHES=(
	"${FILESDIR}/22-card-widgets-all-modes.patch"
)

LICENSE="GPL-3+ LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	kde-frameworks/kwindowsystem:6[X]
	sys-apps/dbus
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-image
	x11-libs/xcb-util-wm
	dde-base/dde-api
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"


src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DDTL_BUILD_WITH_QT6=ON
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
