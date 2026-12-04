# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Qt MPRIS interface and adaptor (Qt6 port, deepin fork)"
HOMEPAGE="https://github.com/deepin-community/qt6mpris"
SRC_URI="https://github.com/deepin-community/qt6mpris/archive/refs/tags/1.0.0.1-1deepin2.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/qt6mpris-1.0.0.1-1deepin2"

LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,widgets]
	dev-qt/qtdeclarative:6
"
DEPEND="${RDEPEND}"
BDEPEND="dev-qt/qtbase:6"

src_compile() {
	qmake6 mpris-qt.pro || die
	emake
}

src_install() {
	emake INSTALL_ROOT="${ED}" install

	# deepin-music/deepin-movie look for pkg-config name "mpris-qt6".
	if [[ -f ${ED}/usr/lib64/pkgconfig/MprisQt.pc && ! -e ${ED}/usr/lib64/pkgconfig/mpris-qt6.pc ]]; then
		dosym MprisQt.pc /usr/lib64/pkgconfig/mpris-qt6.pc
	fi
}
