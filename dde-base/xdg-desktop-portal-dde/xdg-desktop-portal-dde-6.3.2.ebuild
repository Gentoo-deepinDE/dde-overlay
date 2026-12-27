# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin backend for xdg-desktop-portal (Fedora DDE enhanced fork)"
HOMEPAGE="https://github.com/Fedora-Remix-DDE/xdg-desktop-portal-dde-enhanced"
# Fedora DDE enhanced 8b28ba86 (2026-12-26), rebased onto upstream 6.3.2:
# GSettings settings passthrough with gtk-im-module forwarding, RemoteDesktop
# portal, appearance sync and screenshot/screencast hardening.
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/refs/tags/6.3.2-8b28ba86.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-6.3.2-8b28ba86"

LICENSE="LGPL-3+ LGPL-2.1+ BSD Apache-2.0 GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	media-libs/mesa
	media-video/pipewire
	x11-libs/libdrm
	x11-libs/libxkbcommon
	sys-apps/xdg-desktop-portal
	sys-apps/xdg-desktop-portal-gtk
	gnome-base/gsettings-desktop-schemas
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkwidget
	dde-base/gsettings-qt6
	dde-base/treeland-protocols
	dde-base/wlr-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-lang/python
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
