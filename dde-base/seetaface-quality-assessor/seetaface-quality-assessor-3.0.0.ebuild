# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CMAKE_BUILD_TYPE=Release

inherit cmake

_COMMIT="4ea33f03e9dac73a21502f1f69fcb0c0f0dd7ce0"
_MY_PN="seetaface-quality-assessor"

DESCRIPTION="SeetaFace image quality assessment module"
HOMEPAGE="https://github.com/linuxdeepin/${_MY_PN}"
SRC_URI="https://github.com/linuxdeepin/${_MY_PN}/archive/${_COMMIT}/${_MY_PN}-${_COMMIT}.tar.gz -> ${_MY_PN}-${_COMMIT}.tar.gz"

S="${WORKDIR}/${_MY_PN}-${_COMMIT}"

LICENSE="BSD-3-Clause"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	uos-dde/seetaface-authorize
	uos-dde/seetaface-common
	uos-dde/seetaface-open-role-zoo
	uos-dde/seetaface-pose-estimation
	uos-dde/seetaface-tennis
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

PATCHES=(
	"${FILESDIR}/01-install-prefix.patch"
)

src_configure() {
	local mycmakeargs=(
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5
		-DPLATFORM=x64
		-DCONFIGURATION=Release
		-DORZ_ROOT_DIR="${EPREFIX}/usr"
		-DCMAKE_MODULE_PATH="${EPREFIX}/usr/share/cmake"
		-DSEETA_AUTHORIZE=ON
		-DSEETA_MODEL_ENCRYPT=ON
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

	# Common headers are provided by seetaface-common.
	rm -rf "${ED}/usr/include/seeta/Common" || die
}
