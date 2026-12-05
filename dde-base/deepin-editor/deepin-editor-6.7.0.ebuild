# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="Text editor for the Deepin Desktop Environment"
HOMEPAGE="https://github.com/linuxdeepin/deepin-editor"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-i18n/uchardet
	dev-libs/icu
	dev-libs/libchardet
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,opengl,widgets,xml]
	dev-qt/qtsvg:6
	dev-qt/qtwebchannel:6
	dev-qt/qtwebengine:6[opengl,widgets]
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	kde-frameworks/kcodecs:6
	kde-frameworks/syntax-highlighting:6
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"

	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DVERSION=${PV}
		-DBUILD_TESTS=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
