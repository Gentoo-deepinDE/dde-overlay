# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="OCI runtime for Linyaps (Linglong) desktop applications"
HOMEPAGE="https://github.com/OpenAtom-Linyaps/linyaps-box"
SRC_URI="https://github.com/OpenAtom-Linyaps/linyaps-box/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linyaps-box-${PV}"

LICENSE="LGPL-3+ MIT BSD-3-Clause CC0-1.0 CC-BY-4.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/libfmt
	sys-apps/systemd
	sys-libs/libcap
	sys-libs/libseccomp
"
DEPEND="${RDEPEND}
	dev-cpp/cli11
	dev-cpp/nlohmann_json
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-0001-bump-version.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"

	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=Release
		-Dlinyaps-box_OFFLINE_BUILD=ON
		-Dlinyaps-box_ENABLE_UNIT_TESTS=OFF
		-Dlinyaps-box_ENABLE_SMOKE_TESTS=OFF
		-Dlinyaps-box_ENABLE_SYSTEMD_INTEGRATION=ON
		-Dlinyaps-box_MAKE_RELEASE=ON
		-Dlinyaps-box_ENABLE_CPACK=OFF
	)
	cmake_src_configure
}
