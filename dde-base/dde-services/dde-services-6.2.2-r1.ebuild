# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="DDE service plugins (Qt and sd-bus)"
HOMEPAGE="https://github.com/linuxdeepin/dde-services"
# Fedora DDE 6.2.2-0.5.20261209git2983944: fork commit that resolves
# duplicate triggers inside one GlobalShortcuts Bind request, keeps a
# trigger owned by another live session, and disables stale historical
# IDs instead of failing the whole request.
SRC_URI="https://github.com/Fedora-Remix-DDE/${PN}/archive/29839445d3bc7ce346e8e7f761aeaed4a79ec91e.tar.gz -> ${PN}-2983944.tar.gz"

S="${WORKDIR}/${PN}-29839445d3bc7ce346e8e7f761aeaed4a79ec91e"

LICENSE="LGPL-3+ GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	dev-libs/glib:2
	net-libs/libpcap
	sys-apps/systemd
	x11-libs/libxcb
	x11-libs/xcb-util-keysyms
	dde-base/dde-qt-dbus-factory
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/treeland-protocols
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
