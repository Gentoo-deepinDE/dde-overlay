# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="wlroots fork used by Treeland and Waylib"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/dde-wlroots-enhanced"
# Pin dde-wlroots-enhanced 48a2276 (release 16, 2026-12-25): rebased onto
# linuxdeepin/dde-wlroots bb17fc4d (Debian 0.20.2.3 plus the XWayland
# allowed-actions API), with the enhanced renderer, explicit sync and output
# mode work.  The shared snapshot merges the pixman/Wayland floor
# relaxations, the printf pnpids generator, the compressed DMA-BUF bounds fix
# and the Wayland-to-XWayland DnD drop/leave fix.
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/refs/tags/0.20.2-48a2276.tar.gz -> ${PN}-0.20.2-48a2276.tar.gz"

S="${WORKDIR}/${PN}-0.20.2-48a2276"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/libliftoff
	dev-libs/libinput
	dev-util/glslang
	media-libs/lcms:2
	media-libs/libdisplay-info
	media-libs/mesa
	media-libs/vulkan-loader
	sys-apps/hwdata
	sys-apps/systemd
	sys-libs/mtdev
	x11-base/xwayland
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/xcb-util
	x11-libs/xcb-util-errors
	x11-libs/xcb-util-renderutil
	x11-libs/xcb-util-wm
	x11-libs/libxkbcommon
	x11-libs/pixman
	dde-base/dde-seatd
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"

	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
