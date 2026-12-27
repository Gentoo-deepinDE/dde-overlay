# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin terminal emulator"
HOMEPAGE="https://github.com/linuxdeepin/deepin-terminal"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/refs/tags/6.6.0.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-6.6.0"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	app-i18n/uchardet
	dev-libs/glib:2
	dev-libs/libchardet
	dev-libs/icu
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/xcb-util-wm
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
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
