# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CMAKE_BUILD_TYPE=Release

inherit cmake

_COMMIT="52fc4cafd73ebc54d743257852b84cf14a88b8e5"
_MY_PN="seetaface-open-role-zoo"

DESCRIPTION="OpenRoleZoo utility library for SeetaFace"
HOMEPAGE="https://github.com/linuxdeepin/${_MY_PN}"
SRC_URI="https://github.com/linuxdeepin/${_MY_PN}/archive/${_COMMIT}/${_MY_PN}-${_COMMIT}.tar.gz -> ${_MY_PN}-${_COMMIT}.tar.gz"

S="${WORKDIR}/${_MY_PN}-${_COMMIT}"

LICENSE="BSD-3-Clause"
SLOT="0"
KEYWORDS="~amd64"

BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	local mycmakeargs=(
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5
		-DPLATFORM=x64
		-DORZ_INSTALL=ON
		-DCMAKE_CXX_FLAGS="${CXXFLAGS} -include cstdlib -include functional -include memory"
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install

	# Upstream installs its CMake modules into ${prefix}/cmake.
	if [[ -d ${ED}/usr/cmake ]]; then
		dodir /usr/share/cmake
		mv "${ED}"/usr/cmake/* "${ED}"/usr/share/cmake/ || die
		rmdir "${ED}/usr/cmake" || die
	fi
}
