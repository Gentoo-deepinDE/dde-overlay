# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin archive manager"
HOMEPAGE="https://github.com/linuxdeepin/deepin-compressor"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/refs/tags/6.6.0.tar.gz -> ${PF}.tar.gz"

S="${WORKDIR}/${PN}-6.6.0"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-arch/bzip2
	app-arch/libarchive
	app-arch/xz-utils
	dev-libs/glib:2
	dev-libs/libzip
	dev-libs/openssl:=
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	sys-libs/minizip-ng
	sys-libs/zlib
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
		-DUSE_TEST=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DQt6_LRELEASE_EXECUTABLE="$(qmake6 -query QT_INSTALL_BINS)/lrelease"
	)
	cmake_src_configure
}
