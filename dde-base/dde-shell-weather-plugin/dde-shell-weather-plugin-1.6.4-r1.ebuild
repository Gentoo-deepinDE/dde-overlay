# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Weather applet for DDE Shell"
HOMEPAGE="https://github.com/hualet/dde-shell-weather-plugin"
SRC_URI="https://github.com/hualet/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtpositioning:6
	dev-qt/qtsvg:6
	dde-base/dde-shell
	dde-base/dtkcore
	dde-base/dtkwidget
"
# Replace the GeoNames-derived China city database with current AreaCity
# administrative divisions (release 2025.251231.260403) and the matching
# generator/tests.
PATCHES=(
	"${FILESDIR}/01-current-china-administrative-divisions.patch"
)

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
