# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit common build helpers"
HOMEPAGE="https://github.com/linuxdeepin/dtkcommon"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="BSD-3-Clause"
SLOT="6"
KEYWORDS="~amd64"

BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	local mycmakeargs=(
		-DDTK5=OFF
	)
	cmake_src_configure
}
