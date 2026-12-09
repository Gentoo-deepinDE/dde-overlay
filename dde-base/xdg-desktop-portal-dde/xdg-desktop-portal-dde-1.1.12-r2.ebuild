# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin backend for xdg-desktop-portal (Fedora DDE enhanced fork)"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/xdg-desktop-portal-dde-enhanced"
# Fedora DDE 1.1.12-4.20261209git3e267cd: ListShortcuts no longer returns
# enabled-but-inactive persisted shortcuts, so Chromium/Electron apps
# (Bilibili) bind their global shortcuts again after logout/relogin.
SRC_URI="https://github.com/Fedora-Remix-DDE/xdg-desktop-portal-dde-enhanced/archive/3e267cd209c1188f03199efe807b109a640b3d14.tar.gz -> xdg-desktop-portal-dde-enhanced-3e267cd.tar.gz"

S="${WORKDIR}/xdg-desktop-portal-dde-enhanced-3e267cd209c1188f03199efe807b109a640b3d14"

LICENSE="LGPL-3+ LGPL-2.1+ BSD Apache-2.0 GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	x11-libs/libdrm
	sys-apps/xdg-desktop-portal
	sys-apps/xdg-desktop-portal-gtk
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkwidget
	dde-base/treeland-protocols
	dde-base/wlr-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
