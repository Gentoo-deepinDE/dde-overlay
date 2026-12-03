# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Deepin wallpapers"
HOMEPAGE="https://github.com/linuxdeepin/deepin-wallpapers"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

src_compile() { :; }

src_install() {
	insinto /usr/share/wallpapers
	doins -r deepin deepin-livewallpapers deepin-solidwallpapers
	rm -rf "${ED}"/usr/share/wallpapers/deepin/platform \
		"${ED}"/usr/share/wallpapers/deepin-livewallpapers/platform || die
}
