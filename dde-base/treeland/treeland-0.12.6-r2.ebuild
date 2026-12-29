# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Treeland Wayland compositor for Deepin"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/treeland-enhanced"
# Treeland 0.12.6 on top of the Fedora DDE Remix enhanced tree (040517fd,
# upstream 5cdc6ef0) with the overlay window-effect, GXDE portal and
# avoidance/slide patches rebased and merged.
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/refs/tags/0.12.6-040517fd.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-0.12.6-040517fd"

LICENSE="GPL-3+ LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qthttpserver:6
	dev-qt/qtdeclarative:6
	dev-qt/qtremoteobjects:6
	dev-qt/qtshadertools:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	dev-qt/qtwebsockets:6
	media-libs/lcms:2
	media-libs/libdisplay-info
	media-libs/mesa
	media-libs/vulkan-loader
	sys-apps/hwdata
	sys-apps/systemd
	sys-auth/polkit
	sys-libs/pam
	x11-base/xwayland
	x11-libs/libXau
	x11-libs/libdrm
	dev-libs/libinput
	x11-libs/libxkbcommon
	x11-libs/pixman
	dde-base/dde-wlroots
	dde-base/ddm
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtksystemsettings
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/glslang
	dev-util/vulkan-headers
	dev-util/wayland-scanner
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"


PATCHES=(
	"${FILESDIR}/30-wait-display-gpu.patch"
	"${FILESDIR}/31-fix-wallpaper-output-config.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"

	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DBUILD_TREELAND_EXAMPLES=OFF
		-DBUILD_TREELAND_DEBUG=OFF
		-DWITH_SUBMODULE_WAYLIB=ON
		-DTREELAND_FETCH_DDE_WLROOTS=OFF
		-DDISABLE_DDM=OFF
		-DDISABLE_XWAYLAND=OFF
		-DEXT_SESSION_LOCK_V1=ON
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
