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
	# The wallpaper picker only scans /usr/share/wallpapers/deepin (one
	# level, files only), so install the historical images flat with an
	# era prefix instead of a separate tree.
	insinto /usr/share/wallpapers/deepin
	local f
	for f in deepin15/*; do
		newins "${f}" "Deepin15-${f##*/}"
	done
	for f in deepin20/*; do
		newins "${f}" "Deepin20-${f##*/}"
	done
	for f in deepin23/*; do
		newins "${f}" "Deepin23-${f##*/}"
	done
	for f in uos-home/*; do
		newins "${f}" "UOSHome-${f##*/}"
	done
	for f in uos/*; do
		newins "${f}" "${f##*/}"
	done
}
