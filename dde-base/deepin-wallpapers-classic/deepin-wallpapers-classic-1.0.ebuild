# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Wallpapers Deepin and UOS shipped earlier and later dropped"
HOMEPAGE="https://github.com/Gentoo-deepinDE/deepin-wallpapers-classic"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/1.0/${PN}-1.0.tar.gz"

S="${WORKDIR}/${PN}-1.0"

LICENSE="GPL-3+ MIT Unsplash"
SLOT="0"
KEYWORDS="~amd64"

src_install() {
	insinto /usr/share/wallpapers/deepin-classic
	doins -r deepin15 deepin20 deepin23 uos-home uos
}
