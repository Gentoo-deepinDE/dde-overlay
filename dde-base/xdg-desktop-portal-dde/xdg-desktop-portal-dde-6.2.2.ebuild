# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin backend for xdg-desktop-portal"
HOMEPAGE="https://github.com/linuxdeepin/xdg-desktop-portal-dde"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	dev-qt/qtbase:6[dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	sys-apps/xdg-desktop-portal
	x11-libs/libdrm
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/wayland-scanner
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/01-gcc16-portability.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
