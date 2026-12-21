# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

COMMIT="4546bd0c9bc0c7356a74ac184d8e0f6ecca0a672"

DESCRIPTION="Weather applet for DDE Shell"
HOMEPAGE="https://github.com/hualet/dde-shell-weather-plugin"
SRC_URI="https://github.com/hualet/${PN}/archive/${COMMIT}.tar.gz -> ${PF}.tar.gz"

S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-3+ CC-BY-4.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtpositioning:6
	dev-qt/qtsvg:6
	dde-base/dde-shell
	dde-base/dtkcore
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
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
