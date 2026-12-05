# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="System monitor for the Deepin desktop"
HOMEPAGE="https://github.com/linuxdeepin/deepin-system-monitor"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/icu:=
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	sys-auth/polkit-qt
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/01-skip-ts-convert.patch"
	"${FILESDIR}/02-tray-icon-size.patch"
)

src_prepare() {
	# ICU 78 no longer provides the versioned u_errorName_78 symbol that
	# this file's local UERRORNAME macro expands to.
	sed -i 's/^#define UERRORNAME .*/#define UERRORNAME u_errorName/' \
		deepin-system-monitor-main/common/han_latin.cpp || die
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
