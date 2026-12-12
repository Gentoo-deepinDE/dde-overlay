# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit GUI library"
HOMEPAGE="https://github.com/linuxdeepin/dtkgui"
COMMIT="8bf397c72e6666aaaf7b134ef464d93a623a7215"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${COMMIT}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linuxdeepin-${PN}-${COMMIT:0:7}"

LICENSE="LGPL-3.0-or-later"
SLOT="6"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	dev-qt/qtbase:6[dbus,gui,network,wayland,widgets]
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	media-libs/libraw
	gnome-base/librsvg
	x11-libs/libX11
	x11-libs/libxkbcommon
	dde-base/dtkcommon
	dde-base/dtkcore
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/wayland-scanner
	kde-frameworks/extra-cmake-modules
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DDTK5=OFF
	)
	cmake_src_configure
}
