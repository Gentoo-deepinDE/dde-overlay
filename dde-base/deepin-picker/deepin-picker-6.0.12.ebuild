# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit qmake-utils xdg-utils

DESCRIPTION="Color picker tool for Deepin"
HOMEPAGE="https://github.com/linuxdeepin/deepin-picker"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/${PV}/${PN}-${PV}.tar.xz -> ${P}.tar.xz"

# Shared build-ready snapshot (upstream 6.0.12, Debian packaging removed):
# https://github.com/Gentoo-deepinDE/deepin-picker/tree/${PV}

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,widgets]
	dev-qt/qtsvg:6
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}
	x11-base/xorg-proto
"
BDEPEND="
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	eqmake6 deepin-picker.pro PREFIX=/usr BINDIR=/usr/bin \
		ICONDIR=/usr/share/icons/hicolor/scalable/apps \
		APPDIR=/usr/share/applications \
		DSRDIR=/usr/share/deepin-picker \
		DOCDIR=/usr/share/dman/deepin-picker
}

src_install() {
	emake INSTALL_ROOT="${ED}" install
	dodoc README.md CHANGELOG.md 2>/dev/null || dodoc README.md
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
