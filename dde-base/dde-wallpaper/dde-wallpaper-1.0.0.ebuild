# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd toolchain-funcs

DESCRIPTION="Minimal X11 wallpaper and desktop background for the DDE session"
HOMEPAGE="https://github.com/linuxdeepin/"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	media-gfx/feh
	x11-apps/xsetroot
	x11-libs/libX11
"

src_compile() {
	$(tc-getCC) ${CFLAGS} ${CPPFLAGS} ${LDFLAGS} \
		-o dde-desktop-bg "${FILESDIR}"/dde-desktop-bg.c -lX11 || die
}

src_install() {
	newbin dde-desktop-bg dde-desktop-bg
	newbin "${FILESDIR}/dde-wallpaper" dde-wallpaper
	systemd_douserunit "${FILESDIR}/dde-wallpaper.service"
	dosym ../dde-wallpaper.service /usr/lib/systemd/user/dde-session-initialized.target.wants/dde-wallpaper.service
}
