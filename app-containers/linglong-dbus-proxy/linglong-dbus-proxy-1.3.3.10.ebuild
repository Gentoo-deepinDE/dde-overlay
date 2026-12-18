# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

MY_PN="dbus-proxy"
MY_PV="${PV}-1"

DESCRIPTION="D-Bus permission proxy for Linyaps (linglong) sandboxed applications"
HOMEPAGE="https://github.com/OpenAtom-Linyaps/dbus-proxy"
SRC_URI="https://github.com/OpenAtom-Linyaps/${MY_PN}/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${MY_PN}-${MY_PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,network]
	sys-apps/dbus
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-qt6.patch"
)

src_configure() {
	# Build only the proxy binary; upstream's Qt5 gtest target is dropped by the patch.
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
	)
	cmake_src_configure
}
