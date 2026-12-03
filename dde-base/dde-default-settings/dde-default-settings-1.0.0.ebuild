# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome2-utils

DESCRIPTION="Default Deepin desktop settings for the X11 session"
HOMEPAGE="https://github.com/linuxdeepin/"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	uos-dde/dde-appearance
	uos-dde/dde-dock
	uos-dde/deepin-desktop-schemas
"

src_install() {
	insinto /usr/share/glib-2.0/schemas
	doins "${FILESDIR}"/90-deepin-defaults.gschema.override

	insinto /usr/share/dsg/configs/overrides
	doins -r "${FILESDIR}"/overrides/*
}

pkg_postinst() {
	gnome2_utils_schemas_postinst
}

pkg_postrm() {
	gnome2_utils_schemas_postrm
}
