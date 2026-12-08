# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit qmake-utils

DESCRIPTION="Qt DBus interface library generated for Deepin software"
HOMEPAGE="https://github.com/linuxdeepin/dde-qt-dbus-factory"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="dev-qt/qtbase:6[dbus]"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-lang/python
	dev-qt/qttools:6
"

PATCHES=(
	"${FILESDIR}/0001-build-for-qt6.patch"
	"${FILESDIR}/0002-qdbusxml2cpp-qt6.patch"
	"${FILESDIR}/0003-libdframeworkdbus-qt6.patch"
)

src_compile() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	# The library generates its proxy code at qmake time and needs the
	# patched qdbusxml2cpp-fix helper to understand Deepin's XML.
	pushd tools/qdbusxml2cpp >/dev/null || die
	eqmake6 qdbusxml2cpp.pro
	emake
	popd >/dev/null || die

	eqmake6 dde-qt-dbus-factory.pro LIB_INSTALL_DIR="/usr/$(get_libdir)"
	emake
}

src_install() {
	emake INSTALL_ROOT="${D}" install
}
