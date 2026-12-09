# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Deepin Bloom icon themes"
HOMEPAGE="https://github.com/linuxdeepin/deepin-icon-theme"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# Fedora DDE 2026.02.28-2: inherit Adwaita before Papirus.  GTK4 window
# controls use symbolic icon names; Bloom ships only the plain glyphs, so
# without the Adwaita fallback GTK4 windows show Bloom's window buttons and
# menu icon instead of GNOME's symbolic ones.
PATCHES=(
	"${FILESDIR}/02-inherit-adwaita.patch"
)

src_compile() { :; }

src_install() {
	emake DESTDIR="${D}" PREFIX=/usr install
}
