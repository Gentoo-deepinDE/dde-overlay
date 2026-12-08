# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit logging library"
HOMEPAGE="https://github.com/linuxdeepin/dtklog"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="LGPL-2.1-or-later"
SLOT="6"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/spdlog:=
	dev-qt/qtbase:6
	sys-apps/systemd
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DDTK5=OFF
		-DBUILD_WITH_SYSTEMD=ON
	)
	cmake_src_configure
}
