# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd

DESCRIPTION="Minimal X11 wallpaper setter for the DDE session"
HOMEPAGE="https://github.com/linuxdeepin/"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	media-gfx/feh
	x11-apps/xsetroot
"

src_install() {
	newbin "${FILESDIR}/dde-wallpaper" dde-wallpaper
	systemd_douserunit "${FILESDIR}/dde-wallpaper.service"
	dosym ../dde-wallpaper.service /usr/lib/systemd/user/dde-session-initialized.target.wants/dde-wallpaper.service
}
