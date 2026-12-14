# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin session dialogs and session UI helpers"
HOMEPAGE="https://github.com/linuxdeepin/dde-session-ui"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.1.0/${PN}-6.1.0.tar.gz -> ${PN}-6.1.0.tar.gz"

S="${WORKDIR}/${PN}-6.1.0"

# Snapshot with the overlay's disable-tests patch merged:
# https://github.com/Gentoo-deepinDE/dde-session-ui/tree/6.1.0

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	sys-apps/systemd
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXrandr
	x11-libs/xcb-util-wm
	dde-base/deepin-pw-check
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-cpp/gtest
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/02-lowpower-gui-private.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DDISABLE_SYS_UPDATE=ON
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
