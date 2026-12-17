# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin application manager"
HOMEPAGE="https://github.com/linuxdeepin/dde-application-manager"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.1/${PN}-6.3.1.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-6.3.1"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtwayland:6
	sys-apps/systemd
	dde-base/dde-api
	dde-base/dtkcore
	dde-base/treeland-protocols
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
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
