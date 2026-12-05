# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake gnome2-utils

DESCRIPTION="Deepin Dock (Qt6 core port, X11)"
HOMEPAGE="https://github.com/linuxdeepin/dde-dock"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,X]
	dev-qt/qtsvg:6
	dev-qt/qttools:6
	sys-apps/dbus
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXres
	x11-libs/libXtst
	x11-libs/libXcursor
	x11-libs/libxkbcommon
	x11-libs/xcb-util
	x11-libs/xcb-util-image
	x11-libs/xcb-util-wm
	x11-libs/xcb-util-keysyms
	dde-base/dde-app-services
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

IUSE="dual-panel"

PATCHES=(
	"${FILESDIR}/01-qt6-core.patch"
	"${FILESDIR}/03-icon-theme.patch"
)

src_prepare() {
	# Optional legacy two-panel/rounded dock implementation.
	use dual-panel && eapply "${FILESDIR}/02-dock-radius.patch"
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	# Headers are provided by dde-tray-loader (newer API).
	rm -rf "${ED}"/usr/include/dde-dock || die

	if [[ -d ${ED}/usr/etc ]]; then
		dodir /etc
		cp -a "${ED}/usr/etc/." "${ED}/etc/" || die
		rm -rf "${ED}/usr/etc" || die
	fi

	dosym ../dde-dock.service /usr/lib/systemd/user/dde-session-initialized.target.wants/dde-dock.service
}

pkg_postinst() {
	gnome2_schemas_update
}

pkg_postrm() {
	gnome2_schemas_update
}
