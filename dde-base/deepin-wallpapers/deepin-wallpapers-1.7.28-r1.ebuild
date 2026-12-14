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
	# Extra wallpapers shipped by the same upstream tree and by the
	# Ubuntu package: the Deepin photo collection and the Unsplash set.
	insinto /usr/share/wallpapers/deepin
	doins nonfree/deepin-private/*.jpg nonfree/unsplash.com/*.jpg
	# Platform defaults are installed flat, like the Debian/Ubuntu package.
	doins deepin/platform/deepin/*.jpg
	rm -rf "${ED}"/usr/share/wallpapers/deepin/platform \
		"${ED}"/usr/share/wallpapers/deepin-livewallpapers/platform || die
}
