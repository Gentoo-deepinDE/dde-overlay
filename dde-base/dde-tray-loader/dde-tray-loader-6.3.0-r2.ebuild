# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin dock tray loader and dock plugins"
HOMEPAGE="https://github.com/linuxdeepin/dde-tray-loader"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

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

PATCHES=(
	# Fedora: keep the applet popup translucent instead of forcing it opaque.
	"${FILESDIR}/05-applet-window-translucency.patch"
	# Keep the old deepin-dock fallback when no panel size is provided.
	"${FILESDIR}/01-applet-size-fallback.patch"
	"${FILESDIR}/02-bound-start-limit.patch"
	"${FILESDIR}/03-datetime-single-line.patch"
	"${FILESDIR}/04-dock-system-monitor.patch"
	# Load complete nested DBusMenu layouts and keep actions/submenus alive
	# when exporters regenerate action ids on refresh.
	"${FILESDIR}/06-dbusmenu-recursive-layout.patch"
	# Align tray submenus with the active item and retract them cleanly.
	"${FILESDIR}/07-tray-submenu-alignment-retract.patch"
	# Post-6.3.0 upstream tray fixes: media card sizing, remote-session
	# switch-user visibility and mail card metrics.
	"${FILESDIR}/08-tray-post-6.3.0-fixes.patch"
)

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
