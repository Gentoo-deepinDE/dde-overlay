# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Treeland Wayland compositor for Deepin"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/treeland-enhanced"
# Pin treeland-enhanced master a2f5591 (2026-12-08), matching Fedora DDE
# treeland 0.12.2-30: rebased onto linuxdeepin/treeland master bbaf294f,
# keeping the local Vulkan render-target/depth hardening, input-method,
# placement and XWayland IME work; fractional XSETTINGS DPI fix kept so
# Electron/Chromium on X11 resolve the exact system scale.  ctest 93/93.
SRC_URI="https://github.com/Fedora-Remix-DDE/treeland-enhanced/archive/a2f5591f09347aaefc36534ec1c477ce2fc54ea4.tar.gz -> treeland-0.12.2-a2f5591.tar.gz"

S="${WORKDIR}/treeland-enhanced-a2f5591f09347aaefc36534ec1c477ce2fc54ea4"

LICENSE="GPL-3+ LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/03-fix-logo-resource-url.patch"
	"${FILESDIR}/04-guard-vulkan-header.patch"
	"${FILESDIR}/05-fix-gettimeofday.patch"
	# SurfaceContent masks the compositor-side blur to the region
	# requested through ext-background-effect-v1, so clients that ask
	# for partial-surface blur (floating panels with gaps between their
	# blurred areas) no longer get their whole surface blurred.
	"${FILESDIR}/06-blur-region-mask.patch"
)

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
	x11-base/xwayland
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
		-DDISABLE_DDM=OFF
		-DDISABLE_XWAYLAND=OFF
		-DEXT_SESSION_LOCK_V1=ON
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
