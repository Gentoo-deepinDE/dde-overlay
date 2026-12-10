# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin network core library and plugins"
HOMEPAGE="https://github.com/linuxdeepin/dde-network-core"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	# NetworkManager 1.58 rejects unknown AddAndActivateConnection2
	# options; DDE's private "flags" entry broke Wi-Fi password submission
	# in the control center while nmtui kept working.
	"${FILESDIR}/01-drop-unsupported-nm-flags-option.patch"
)

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	kde-frameworks/extra-cmake-modules
	kde-frameworks/networkmanager-qt:6
	net-misc/networkmanager
	sys-apps/dbus
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	sed -i '1i find_package(Qt6 COMPONENTS WaylandClientPrivate REQUIRED)' \
		dock-network-plugin/CMakeLists.txt || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTS=OFF
		-DBUILD_EXAMPLE=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
