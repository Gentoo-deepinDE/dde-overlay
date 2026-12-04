# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Bootable USB creator for the Deepin desktop"
HOMEPAGE="https://github.com/linuxdeepin/deepin-boot-maker"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtsvg:6
	media-libs/fontconfig
	media-libs/mesa
	sys-auth/polkit-qt
	sys-libs/mtdev
	x11-libs/libX11
	x11-libs/libXrender
	x11-libs/startup-notification
	x11-libs/xcb-util
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-qt/qttools:6[linguist]
"

src_prepare() {
	# Upstream hardcodes the Debian Qt path for lrelease.
	sed -i 's#/usr/lib/qt6/bin/lrelease#$$[QT_INSTALL_BINS]/lrelease#' src/src.pro || die
	default
}

src_compile() {
	qmake6 PREFIX=/usr deepin-boot-maker.pro || die
	emake
}

src_install() {
	emake INSTALL_ROOT="${ED}" install

	# The service binary is installed under /usr/lib, which is not valid for
	# 64-bit ELF on Gentoo. Move it to /usr/lib64 and update the unit.
	if [[ -d ${ED}/usr/lib/deepin-daemon ]]; then
		mkdir -p "${ED}/usr/lib64" || die
		mv "${ED}/usr/lib/deepin-daemon" "${ED}/usr/lib64/" || die
		rmdir "${ED}/usr/lib" 2>/dev/null || true
		sed -i 's#/usr/lib/deepin-daemon/#/usr/lib64/deepin-daemon/#' \
			"${ED}/usr/lib/systemd/system/deepin-boot-maker.service" || die
	fi
}
