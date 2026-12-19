# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Terminal"
HOMEPAGE="https://github.com/linuxdeepin/deepin-terminal"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/6.5.43-r2/${PN}-6.5.43-r2.tar.xz -> ${PN}-6.5.43-r2.tar.xz"

S="${WORKDIR}/${PN}-6.5.43"

# Shared build-ready snapshot (upstream 6.5.43 with optional libchardet and
# Kitty graphics + Sixel support and placement-stability fixes merged, no
# Debian packaging):
# https://github.com/Gentoo-deepinDE/deepin-terminal/tree/6.5.43-r2

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	dev-qt/qtwayland:6
	dev-util/wayland-scanner
	dev-libs/wayland-protocols
	media-libs/fontconfig
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/xcb-util-wm
	sys-apps/dbus
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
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
