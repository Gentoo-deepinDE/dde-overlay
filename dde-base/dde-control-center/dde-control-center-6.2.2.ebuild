# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Control Center"
HOMEPAGE="https://github.com/linuxdeepin/dde-control-center"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/01-x11-no-dde-shell.patch"
)

RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	kde-frameworks/extra-cmake-modules
	media-video/ffmpegthumbnailer
	sys-auth/polkit-qt
	sys-apps/dbus
	uos-dde/dde-api
	uos-dde/dde-tray-loader
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
	uos-dde/treeland-protocols
	uos-dde/wlr-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-cpp/gtest
	dev-qt/qttools:6[linguist]
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DUNITTEST=OFF
		-DENABLE_WARNINGS_AS_ERRORS=OFF
		-DEnable_TreelandSupport=OFF
		-DDISABLE_AUTHENTICATION=ON
		-DDISABLE_PRIVACY_PLUGIN=ON
		-DWITH_AIASSISTANT_PLUGIN=OFF
	)
	cmake_src_configure
}
