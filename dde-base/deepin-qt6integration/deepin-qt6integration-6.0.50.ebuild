# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Qt6 platform theme, style and icon integration for DDE"
HOMEPAGE="https://github.com/linuxdeepin/qt6integration"
SRC_URI="https://github.com/linuxdeepin/qt6integration/archive/${PV}/qt6integration-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/qt6integration-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DBUILD_TESTING=OFF
		-DENABLE_QT_XDG_ICON_LOADER=OFF
	)
	cmake_src_configure
}
