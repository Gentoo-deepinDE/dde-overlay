# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin DDE shell (X11 and Wayland panels)"
HOMEPAGE="https://github.com/linuxdeepin/dde-shell"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.0-r4/${PN}-6.3.0-r4.tar.gz -> ${PN}-6.3.0-r4.tar.gz"

S="${WORKDIR}/${PN}-6.3.0-r4"

# Source snapshot with all overlay patches merged:
# https://github.com/Gentoo-deepinDE/dde-shell/tree/6.3.0-r4

LICENSE="GPL-3+ LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/yaml-cpp
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6[qml]
	kde-frameworks/extra-cmake-modules
	sys-apps/dbus
	sys-apps/systemd
	x11-libs/libX11
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util
	x11-libs/xcb-util-wm
	dde-base/dde-api
	dde-base/dde-tray-loader
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

PATCHES=(
	# Close tray popup hosts when their plugin surfaces are destroyed (the
	# lifecycle fix was not folded into the 6.3.0-r4 snapshot).
	"${FILESDIR}/03-tray-popup-lifecycle.patch"
	# Keep layer-shell panels alive across output removal (VT switch/suspend)
	# and recreate their wl_surface before reinit on Qt 6.12.
	"${FILESDIR}/19-layer-shell-screen-recreate-6.3.0.patch"
	# Retract tray submenus when the pointer leaves the menu windows and keep
	# popup plugin geometry in sync so submenus align with the active item.
	"${FILESDIR}/20-tray-submenu-autohide-and-geometry-6.3.0.patch"
	# Post-6.3.0 upstream fixes: display-mode OSD over Wayland, EGL
	# workaround scoping, hover edge activation and XIO teardown guard.
	"${FILESDIR}/21-dde-shell-post-6.3.0-updates.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	# Qt 6.11 deprecates QSortFilterProxyModel::invalidateFilter();
	# keep the upstream source building without turning warnings into errors.
	append-cxxflags -Wno-error=deprecated-declarations
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_WITH_X11=ON
		-DDS_BUILD_WITH_QT6=ON
		-DBUILD_TESTING=OFF
		-DBUILD_EXAMPLES=OFF
		-DFRAME_BUILD_COVERAGE=OFF
		-DAPPLETS_BUILD_COVERAGE=OFF
		-DDOCK_BUILD_COVERAGE=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
