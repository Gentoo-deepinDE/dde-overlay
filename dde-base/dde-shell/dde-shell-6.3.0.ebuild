# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin DDE shell (X11 and Wayland panels)"
HOMEPAGE="https://github.com/linuxdeepin/dde-shell"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	# 04-fix-hidden-dock-black-band is upstream in 6.3.0.
	"${FILESDIR}/12-notification-and-card-6.3.0.patch"
	"${FILESDIR}/01-optional-examples.patch"
	"${FILESDIR}/02-strip-usr-include.patch"
	"${FILESDIR}/03-tray-popup-lifecycle.patch"
	"${FILESDIR}/08-dock-keep-showing-leave.patch"
	"${FILESDIR}/09-dock-keep-showing-no-fullscreen-hide.patch"
	"${FILESDIR}/10-dock-solid-background-622.patch"
	"${FILESDIR}/11-dock-force-bottom-keep.patch"
	# Three-island fashion mode, previously shipped by the separate
	# dde-shell-fashion-addon package.  It adds DockFashionAlignment (3)
	# and the per-island dock/tray layout.  Rebased for 6.3.0.
	"${FILESDIR}/13-dock-island-fashion-6.3.0.patch"
	# Keep the notification bubbles clear of the floating dock.
	"${FILESDIR}/14-notification-bubble-offset.patch"
)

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

src_prepare() {
	cmake_src_prepare
	# Arch packaging: the dock frame consumes the library and must not
	# define the export macro.
	sed -i '/^[[:space:]]*DS_LIB$/d' panels/dock/frame/CMakeLists.txt || die
	sed -i 's/WaylandClientPrivate WaylandCompositorPrivate QuickTemplates2Private REQUIRED/WaylandClientPrivate WaylandCompositorPrivate QuickTemplates2Private QuickPrivate REQUIRED/' CMakeLists.txt || die
	# The solid-background replacement keeps the blur-color branch from
	# StyledBehindWindowBlur, whose "valid" property no longer exists.
	sed -i 's/if (valid) {/if (true) {/' panels/dock/package/main.qml || die
}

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
