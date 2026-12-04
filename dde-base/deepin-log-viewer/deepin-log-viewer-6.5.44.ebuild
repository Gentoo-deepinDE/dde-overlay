# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-log-viewer"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/lucene++
	dev-libs/boost
	dev-libs/libltdl
	dev-libs/rapidjson
	dev-libs/xerces-c
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtsvg:6
	kde-frameworks/kcodecs:6
	sys-apps/systemd
	sys-auth/polkit-qt
	sys-libs/minizip-ng
	uos-dde/dtkcore
	uos-dde/dtkdeclarative
	uos-dde/dtkgui
	uos-dde/dtkwidget
	uos-dde/gio-qt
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

src_install() {
	cmake_src_install
	# Some deepin CMake files hardcode DESTINATION "lib"; Gentoo requires lib64.
	if [[ -d ${ED}/usr/lib && ! -L ${ED}/usr/lib ]]; then
		mkdir -p "${ED}/usr/lib64" || die
		cp -a "${ED}"/usr/lib/. "${ED}"/usr/lib64/ || die
		rm -rf "${ED}/usr/lib" || die
	fi
}
