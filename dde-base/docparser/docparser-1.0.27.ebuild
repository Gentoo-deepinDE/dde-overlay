# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Document parser library used by DDE file search"
HOMEPAGE="https://github.com/linuxdeepin/docparser"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-text/poppler[cxx]
	dev-libs/expat
	dev-libs/libxml2
	dev-libs/libzip
	dev-libs/pugixml
	dev-libs/tinyxml2
	media-libs/freetype
	sys-apps/file
	sys-apps/util-linux
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	cp "${FILESDIR}"/cxx98shim.h "${T}"/cxx98shim.h || die
	# binutils 2.47: -pie on a shared library requires a main() symbol.
	sed -i 's/add_link_options(-z noexecstack -pie -fPIC)/add_link_options(-z noexecstack -fPIC)/' CMakeLists.txt || die
	perl -0pi -e 's/std::bind2nd\(\s*std::mem_fun\(&TableCellDef::rightEquals\),\s*\(\*cellDef\)->m_right\s*\)/[&](TableCellDef *d) { return d->rightEquals((*cellDef)->m_right); }/s' \
		3rdparty/libs/fileext/rtf/table.cpp || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTS=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		"-DCMAKE_CXX_FLAGS=-include ${T}/cxx98shim.h"
	)
	cmake_src_configure
}
