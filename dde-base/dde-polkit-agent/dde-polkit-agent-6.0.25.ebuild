# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake systemd

DESCRIPTION="Deepin polkit authentication agent"
HOMEPAGE="https://github.com/linuxdeepin/dde-polkit-agent"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/01-x11-no-dde-shell.patch"
)

RDEPEND="
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	sys-auth/polkit
	sys-auth/polkit-qt
	sys-apps/dbus
	dde-base/dtkcore
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_install() {
	cmake_src_install
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DUSE_DEEPIN_POLKIT=OFF
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
