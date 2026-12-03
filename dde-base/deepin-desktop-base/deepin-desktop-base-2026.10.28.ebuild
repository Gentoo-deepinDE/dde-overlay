# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Base data files for the Deepin desktop (os-version, lsb-release)"
HOMEPAGE="https://github.com/linuxdeepin/deepin-desktop-base"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

src_compile() {
	emake VERSION=25 RELEASE=
}

src_install() {
	emake install DESTDIR="${ED}"
	insinto /etc
	newins files/os-version os-version
}
