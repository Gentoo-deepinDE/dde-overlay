# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Display Manager"
HOMEPAGE="https://github.com/linuxdeepin/ddm"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${PN}-${PV}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	sys-apps/systemd
	sys-libs/pam
	x11-libs/libXau
	dde-base/dtkcore
	dde-base/treeland-protocols
	dde-base/dde-seatd
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	virtual/pkgconfig
"

# Take over the initial VT from kmscon as well as getty, matching the
# Fedora DDE package.
PATCHES=( "${FILESDIR}/01-kmscon-conflict.patch" )

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_MAN_PAGES=OFF
		-DWERROR=OFF
	)
	cmake_src_configure
}
