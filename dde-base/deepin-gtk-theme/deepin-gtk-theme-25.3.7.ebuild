# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Deepin GTK themes"
HOMEPAGE="https://github.com/linuxdeepin/deepin-gtk-theme"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

src_compile() { :; }

src_install() {
	emake DESTDIR="${D}" PREFIX=/usr install
}
