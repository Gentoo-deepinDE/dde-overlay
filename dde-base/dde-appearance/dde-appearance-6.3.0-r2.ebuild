# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin appearance and theme service"
HOMEPAGE="https://github.com/linuxdeepin/dde-appearance"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.0-r2/${PN}-6.3.0-r2.tar.gz -> ${PN}-6.3.0-r2.tar.gz"

S="${WORKDIR}/${PN}-6.3.0-r2"

# Source snapshot with the GTK/Wayland and DTK theme patches already merged:
# https://github.com/Gentoo-deepinDE/dde-appearance/tree/6.3.0-r2

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# Fedora DDE 6.2.2-2/-3: write the standard GSettings keys with their
# camelCase names and sync GTK settings.ini on Treeland, so native
# GTK3/GTK4 and Flatpak applications see the DDE appearance instead of
# Adwaita.  03 is the DTK theme sync rebased on top of the Fedora patch
# (02 is the pre-rebase version kept for the 6.2.2 ebuild).
RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-libs/openssl:=
	kde-frameworks/kwindowsystem:6
	media-libs/fontconfig
	net-libs/gnutls
	sys-apps/dbus
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libxcb
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-renderutil
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/gsettings-qt6
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_install() {
	cmake_src_install

	# The appearance service reads the XSettings DConfig schema owned by
	# org.deepin.dde.daemon. Upstream ships it in dde-services; install it
	# here until dde-services is packaged.
	insinto /usr/share/dsg/configs/org.deepin.dde.daemon
	doins "${FILESDIR}"/org.deepin.XSettings.json
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
