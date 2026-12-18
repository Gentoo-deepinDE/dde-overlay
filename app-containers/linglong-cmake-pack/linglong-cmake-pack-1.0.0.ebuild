# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

COMMIT="e2b0053244b6c5eadb2817215d02986f60512c9e"

DESCRIPTION="CMake packaging tool for Linyaps (linglong) .uab packages"
HOMEPAGE="https://github.com/OpenAtom-Linyaps/linglong-cmake-pack"
SRC_URI="https://github.com/OpenAtom-Linyaps/${PN}/archive/${COMMIT}.tar.gz -> ${P}-e2b0053.tar.gz"

S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-containers/linyaps
	dev-cpp/cli11
	dev-cpp/nlohmann_json
	dev-cpp/yaml-cpp
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-remove-missing-script.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTS=OFF
	)
	cmake_src_configure
}
