# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="wlr-protocols Wayland protocol XML files"
HOMEPAGE="https://github.com/swaywm/wlr-protocols"
SRC_URI="https://github.com/swaywm/wlr-protocols/archive/b010a03648b88d143236de193bddbfea0c08bc84.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/wlr-protocols-b010a03648b88d143236de193bddbfea0c08bc84"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

src_compile() { :; }

src_install() {
	insinto /usr/share/wlr-protocols/unstable
	doins "${S}"/unstable/*.xml
	# wlroots/dde-wlroots v4 wlr-output-management additions (release and
	# adaptive_sync events) required by dde-shell's Wayland display OSD.
	doins "${FILESDIR}"/wlr-output-management-unstable-v1.xml

	sed -e "s:@prefix@:/usr:g" \
		-e "s:@datadir@:/usr/share:g" \
		-e "s:@datarootdir@:/usr/share:g" \
		"${S}"/wlr-protocols.pc.in > "${T}"/wlr-protocols.pc || die
	insinto /usr/share/pkgconfig
	doins "${T}"/wlr-protocols.pc
}
