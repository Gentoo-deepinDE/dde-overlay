# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="GIO wrapper for Qt"
HOMEPAGE="https://github.com/linuxdeepin/gio-qt"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/glibmm
	dev-libs/glib:2
	dev-qt/qtbase:6[dbus,gui]
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	# Build only the Qt6 library; Qt5 is not needed by DDE 25.
	sed -i '/include(qt5.cmake)/d' gio-qt/CMakeLists.txt || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTS=OFF
		-DBUILD_UTILS=OFF
		-DBUILD_DOCS=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
