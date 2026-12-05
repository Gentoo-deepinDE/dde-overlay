# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Qt6 GSettings bindings used by Deepin components"
HOMEPAGE="https://github.com/linuxdeepin/"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6
"
DEPEND="${RDEPEND}"
BDEPEND="dev-build/cmake dev-build/ninja virtual/pkgconfig"

S="${WORKDIR}"

src_unpack() {
	mkdir -p "${S}" || die
	cp -a "${FILESDIR}"/CMakeLists.txt "${FILESDIR}"/gsettings-qt6.pc.in "${FILESDIR}"/QGSettings.h "${FILESDIR}"/qgsettings.cpp "${S}"/ || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(-DCMAKE_BUILD_TYPE=RelWithDebInfo)
	cmake_src_configure
}
