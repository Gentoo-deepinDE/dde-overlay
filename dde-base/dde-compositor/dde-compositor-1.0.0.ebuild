# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd

DESCRIPTION="Lightweight X11 compositor setup for the DDE KWin session"
HOMEPAGE="https://github.com/linuxdeepin/"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
S="${WORKDIR}"

RDEPEND="x11-misc/picom"

src_install() {
	insinto /etc
	doins "${FILESDIR}/picom.conf"
	systemd_douserunit "${FILESDIR}/dde-compositor.service"
	dosym ../dde-compositor.service /usr/lib/systemd/user/dde-session-initialized.target.wants/dde-compositor.service
}
