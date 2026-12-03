# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Deepin-compatible X11 window manager launcher (uses KWin)"
HOMEPAGE="https://github.com/linuxdeepin/deepin-kwin"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

RDEPEND="
	>=kde-plasma/kwin-6.8[X]
"

src_install() {
	newbin "${FILESDIR}/deepin-kwin_x11" deepin-kwin_x11
}
