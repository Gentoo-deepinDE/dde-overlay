# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin image visual result (LUT filter) library"
HOMEPAGE="https://github.com/linuxdeepin/image-editor"
SRC_URI="https://github.com/linuxdeepin/image-editor/archive/${PV}/image-editor-${PV}.tar.gz -> image-editor-${PV}.tar.gz"

S="${WORKDIR}/image-editor-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

DEPEND=""
RDEPEND=""
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

PATCHES=(
	"${FILESDIR}/01-qt6-only.patch"
)

src_prepare() {
	# Only build libimagevisualresult here; libimageviewer has extra
	# dependencies and is not needed by deepin-camera.
	sed -i '/add_subdirectory(libimageviewer)/d' CMakeLists.txt || die
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DDOTEST=OFF
	)
	cmake_src_configure
}
