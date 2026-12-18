# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="wlroots fork used by Treeland and Waylib"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/dde-wlroots-enhanced"
# Pin dde-wlroots-enhanced 9df3c9c (2026-12-07), matching Fedora DDE
# 0.20.2-7: Vulkan API alignment (first render-buffer acquire from
# UNDEFINED, first DMA-BUF readback from GENERAL, no FOREIGN ownership
# round-trip for internal render-buffer textures, blend image cleared on
# first use), the Qt Quick texture-sync bridge and device-feature
# enablement, XEmbed subwindow X focus retention (XIM in WPS Office), and
# the seat pointer-grab fix.
SRC_URI="https://github.com/Gentoo-deepinDE/dde-wlroots/releases/download/0.20.2-9bb37ab/dde-wlroots-0.20.2.tar.gz"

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

PATCHES=(
	"${FILESDIR}/03-dmabuf-allow-compressed-size.patch"
	# Keep the negotiated drop action without sending XdndLeave right after
	# XdndDrop, so Wayland drags dropped onto XWayland targets (e.g. QQ) work.
	"${FILESDIR}/04-fix-xwayland-dnd-drop-leave.patch"
)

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
