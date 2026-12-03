# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin dock tray loader and dock plugins"
HOMEPAGE="https://github.com/linuxdeepin/dde-tray-loader"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+ LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	kde-frameworks/kwindowsystem:6[X]
	sys-apps/dbus
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-image
	x11-libs/xcb-util-wm
	uos-dde/dde-api
	uos-dde/dde-dock
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"

src_install() {
	cmake_src_install

	# dde-dock already installs these; keep its copies to avoid collisions.
	rm -f "${ED}"/usr/include/dde-dock/*.h || die
	rm -f "${ED}"/usr/lib64/pkgconfig/dde-dock.pc || die
	rm -f "${ED}"/usr/lib64/cmake/DdeDock/DdeDockConfig.cmake || die
	rm -rf "${ED}"/usr/share/dde-dock/translations || die

	# The X11 dock already provides onboard/shutdown/media and its own SNI
	# tray handling.  Only add the missing datetime/notification plugins.
	rm -f "${ED}"/usr/lib/dde-dock/plugins/libonboard.so || die
	rm -f "${ED}"/usr/lib/dde-dock/plugins/libshutdown.so || die
	rm -f "${ED}"/usr/lib/dde-dock/plugins/libmedia.so || die
	rm -f "${ED}"/usr/lib/dde-dock/plugins/libapplication-tray.so || die
	rm -rf "${ED}"/usr/lib/dde-dock/plugins/system-trays || die
	rm -rf "${ED}"/usr/libexec/trayplugin-loader || die
	rm -rf "${ED}"/usr/lib/systemd/user/dde-tray-loader* || die
	rm -rf "${ED}"/usr/lib64/qt6/plugins/wayland-shell-integration || die
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DDTL_BUILD_WITH_QT6=ON
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
