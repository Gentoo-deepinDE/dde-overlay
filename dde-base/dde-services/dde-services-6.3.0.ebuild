# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="DDE service plugins (Qt and sd-bus)"
HOMEPAGE="https://github.com/linuxdeepin/dde-services"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.0/${PN}-6.3.0.tar.gz -> ${PN}-6.3.0.tar.gz"

S="${WORKDIR}/${PN}-6.3.0"

# Snapshot with the Fedora-remix GlobalShortcuts duplicate-trigger fix
# merged: https://github.com/Gentoo-deepinDE/dde-services/tree/6.3.0

LICENSE="LGPL-3+ GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	net-libs/libpcap
	sys-apps/systemd
	sys-auth/polkit-qt
	x11-libs/libX11
	x11-libs/libXScrnSaver
	x11-libs/libxcb
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-wm
	dde-base/dde-qt-dbus-factory
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/treeland-protocols
	dde-base/wlr-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_install() {
	cmake_src_install
	# dde-appearance already owns this schema on Gentoo.
	rm -f "${ED}"/usr/share/dsg/configs/org.deepin.dde.daemon/org.deepin.XSettings.json || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DENABLE_COVERAGE=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
