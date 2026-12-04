# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-reader"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-text/djvu
	app-text/libgxps
	app-text/poppler[cxx]
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtsvg:6
	uos-dde/deepin-pdfium
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DQt6_LRELEASE_EXECUTABLE="$(qmake6 -query QT_INSTALL_BINS)/lrelease"
	)
	cmake_src_configure
}
