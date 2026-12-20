# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="wlroots fork used by Treeland and Waylib"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/dde-wlroots-enhanced"
# Pin dde-wlroots-enhanced ca4ef69 (2026-12-18), matching Fedora DDE
# 0.20.2-11: rebased onto linuxdeepin/dde-wlroots eefd0ce (Debian
# 0.20.2.3) with _NET_WM_STATE clearing and ext-image-copy/screencopy
# pause-resume support, plus per-client output mode publication when a
# head is re-enabled or gains a mode.  The shared snapshot also merges the
# pixman/Wayland floor relaxations, the printf pnpids generator, the
# compressed DMA-BUF bounds fix and the Wayland-to-XWayland DnD fix.
SRC_URI="https://github.com/Gentoo-deepinDE/dde-wlroots/releases/download/0.20.2-ca4ef69/dde-wlroots-0.20.2-r8.tar.gz"

S="${WORKDIR}/dde-wlroots-0.20.2"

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
