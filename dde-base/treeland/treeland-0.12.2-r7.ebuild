# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Treeland Wayland compositor for Deepin"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/treeland-enhanced"
# Pin treeland-enhanced master 6d16679 (2026-12-08), matching Fedora DDE
# treeland 0.12.2-31.  Includes the partial-blur-region fix (ebe0c98):
# WSurfaceItem exposes the committed ext-background-effect-v1 region as
# clipped surface-local rects plus a full-surface flag, and the blur/glass
# output is masked inside the RenderBufferBlitter content so the backdrop
# copy stays in the main WBufferRenderer on GLES2 and Vulkan.  Also carries
# the XWayland placement/IME/drag fixes and the renderer fallback chain.
SRC_URI="https://github.com/Fedora-Remix-DDE/treeland-enhanced/archive/6d1667974e8a8c4671284e4790103bf5bc5a8221.tar.gz -> treeland-0.12.2-6d16679.tar.gz"

S="${WORKDIR}/treeland-enhanced-6d1667974e8a8c4671284e4790103bf5bc5a8221"

LICENSE="GPL-3+ LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/03-fix-logo-resource-url.patch"
	"${FILESDIR}/04-guard-vulkan-header.patch"
	"${FILESDIR}/05-fix-gettimeofday.patch"
	# Local (not for upstream): allow an empty password in the lockscreen so
	# /etc/pam.d/login can run pam_howdy first and authenticate by face.
	"${FILESDIR}/07-lockscreen-empty-password.patch"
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
