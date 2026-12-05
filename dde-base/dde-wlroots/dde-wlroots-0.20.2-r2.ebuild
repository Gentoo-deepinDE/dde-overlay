# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="wlroots fork used by Treeland and Waylib"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/dde-wlroots-enhanced"
SRC_URI="https://github.com/Fedora-Remix-DDE/dde-wlroots-enhanced/archive/3898363dd77cc165cbd09e821ffb93ab1cc706bb.tar.gz -> dde-wlroots-0.20.2-3898363.tar.gz"

S="${WORKDIR}/dde-wlroots-enhanced-3898363dd77cc165cbd09e821ffb93ab1cc706bb"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/01-relax-pixman.patch"
	"${FILESDIR}/02-pnpids-no-heredoc.patch"
)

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
