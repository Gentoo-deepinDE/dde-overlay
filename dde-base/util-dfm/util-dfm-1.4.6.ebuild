# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="I/O, mount, burn and search libraries for DDE File Manager"
HOMEPAGE="https://github.com/linuxdeepin/util-dfm"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/lucene++
	dev-libs/boost:=
	dev-libs/glib:2
	dev-libs/libisoburn
	app-crypt/libsecret
	dev-libs/openssl:=
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	media-libs/libmediainfo
	sys-apps/util-linux
	sys-fs/udisks:2
	dde-base/dtkcore
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DOPT_ENABLE_QT6=ON
		-DBUILD_UNIT_TESTS=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
