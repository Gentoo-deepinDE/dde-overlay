# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Fcitx5 configuration plugin for the Deepin control center"
HOMEPAGE="https://github.com/linuxdeepin/deepin-fcitx5configtool-plugin"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-i18n/fcitx-qt:5
	app-text/iso-codes
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	kde-frameworks/kitemviews:6
	kde-frameworks/kwidgetsaddons:6
	sys-auth/polkit-qt
	x11-libs/libX11
	x11-libs/libxkbfile
	x11-misc/xkeyboard-config
	dde-base/dde-control-center
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	kde-frameworks/extra-cmake-modules
	sys-devel/gettext
	virtual/pkgconfig
"

src_prepare() {
	# Current fcitx5 headers use std::span/std::ranges/std::string_view
	# methods, so the whole plugin must be built as C++20.
	# fcitx-qt 5.1.16's optionwidget.cpp uses stringutils::joinPath but
	# does not include the header itself.
	sed -i '/#include "varianthelper.h"/a #include <fcitx-utils/stringutils.h>' \
		src/lib/configwidgetslib/optionwidget.cpp || die
	sed -i 's/set(CMAKE_CXX_STANDARD 17)/set(CMAKE_CXX_STANDARD 20)/' \
		src/CMakeLists.txt \
		src/fcitx5helper/CMakeLists.txt \
		src/dcc-fcitx5configtool/CMakeLists.txt \
		src/dcc-fcitx5configtool-exec/CMakeLists.txt || die
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DCMAKE_CXX_STANDARD=20
		-DENABLE_CONFIG_QT=ON
		-DENABLE_TEST=OFF
	)
	cmake_src_configure
}
