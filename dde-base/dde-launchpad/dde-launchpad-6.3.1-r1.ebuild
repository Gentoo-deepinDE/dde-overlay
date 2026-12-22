# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

# Shared snapshot 6.3.1-r1 with account avatar/name in the launcher header
# and bottom bar, plus fullscreen continuous vertical scrolling, alignment
# grouping and horizontal category pages with Launcher settings support.

DESCRIPTION="Deepin launcher"
HOMEPAGE="https://github.com/linuxdeepin/dde-launchpad"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.1-r1/${PN}-6.3.1-r1.tar.gz -> ${PF}.tar.gz"

S="${WORKDIR}/${PN}-6.3.1-r1"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/appstream[qt6]
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	sys-apps/systemd
	dde-base/dde-api
	dde-base/dde-shell
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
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
