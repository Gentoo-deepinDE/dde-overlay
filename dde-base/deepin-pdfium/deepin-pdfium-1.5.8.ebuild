# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="PDF rendering library based on PDFium, used by Deepin apps"
HOMEPAGE="https://github.com/linuxdeepin/deepin-pdfium"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	"${FILESDIR}/01-backport-reader-api.patch"
	"${FILESDIR}/02-fix-page-shift-constexpr.patch"
)

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/libchardet
	dev-qt/qtbase:6[gui]
	media-libs/freetype
	media-libs/lcms:2
	media-libs/libjpeg-turbo
	media-libs/libpng
	media-libs/openjpeg
	sys-libs/zlib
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
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
