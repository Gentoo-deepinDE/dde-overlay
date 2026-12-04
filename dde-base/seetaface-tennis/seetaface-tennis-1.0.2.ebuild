# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CMAKE_BUILD_TYPE=Release

inherit cmake

_COMMIT="c478b19bbd572bc0c2ff61232aa1c3fc935c62c4"
_MY_PN="seetaface-tennis"

DESCRIPTION="TenniS tensor library for SeetaFace"
HOMEPAGE="https://github.com/linuxdeepin/${_MY_PN}"
SRC_URI="https://github.com/linuxdeepin/${_MY_PN}/archive/${_COMMIT}/${_MY_PN}-${_COMMIT}.tar.gz -> ${_MY_PN}-${_COMMIT}.tar.gz"

S="${WORKDIR}/${_MY_PN}-${_COMMIT}"

LICENSE="BSD-3-Clause"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	uos-dde/seetaface-open-role-zoo
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	local mycmakeargs=(
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5
		-DPLATFORM=x64
		-DORZ_ROOT_DIR="${EPREFIX}/usr"
		-DCMAKE_MODULE_PATH="${EPREFIX}/usr/share/cmake"
		-DTS_USE_OPENCV=OFF
		-DTS_BUILD_TEST=OFF
		-DTS_BUILD_TOOLS=OFF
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
