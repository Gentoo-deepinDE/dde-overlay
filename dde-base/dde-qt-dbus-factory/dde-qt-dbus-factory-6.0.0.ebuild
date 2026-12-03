# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit qmake-utils

DESCRIPTION="Qt DBus interface library for Deepin software (Qt6 port WIP)"
HOMEPAGE="https://github.com/linuxdeepin/dde-qt-dbus-factory"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/6.0.0/${PN}-6.0.0.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-6.0.0"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="dev-qt/qtbase:6[dbus]"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-lang/python
	dev-qt/qttools:6
"

src_configure() {
	eqmake6 dde-qt-dbus-factory.pro
}

src_compile() {
	emake
}

src_install() {
	emake INSTALL_ROOT="${D}" install
}
