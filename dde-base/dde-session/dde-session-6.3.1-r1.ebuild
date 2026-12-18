# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin session manager and systemd user session"
HOMEPAGE="https://github.com/linuxdeepin/dde-session"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.1-r1/${PN}-6.3.1-r1.tar.gz -> ${PN}-6.3.1-r1.tar.gz"

S="${WORKDIR}/${PN}-6.3.1-r1"

# Source snapshot with the Treeland Display1 bridge (dde-treeland-display)
# merged so the Treeland session exports org.deepin.dde.Display1 for the
# quick-settings dock plugins:
# https://github.com/Gentoo-deepinDE/dde-session/tree/6.3.1-r1

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/wayland
	dev-qt/qtbase:6[dbus,gui,widgets]
	dev-qt/qtwayland:6
	sys-apps/systemd
	sys-libs/libcap-ng
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libxcb
	dde-base/dtkcore
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
