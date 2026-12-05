# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="OCR plugin manager used by the Deepin image viewer"
HOMEPAGE="https://github.com/linuxdeepin/deepin-ocr-plugin-manager"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0/1"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/01-fedora-ocr-deps.patch"
)

RDEPEND="
	dev-libs/ncnn
	media-libs/opencv
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=Release
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
