# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Qt6 platform theme, style and icon integration for DDE"
HOMEPAGE="https://github.com/linuxdeepin/dde-qtintegration"
# Upstream was renamed from linuxdeepin/qt6integration to
# linuxdeepin/dde-qtintegration; 6.7.55 is the Fedora DDE base
# (deepin-qt6integration 6.7.56 (upstream, same-day release), incl. the null ToolButton fix).
SRC_URI="https://github.com/linuxdeepin/dde-qtintegration/archive/${PV}/dde-qtintegration-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/dde-qtintegration-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# The null-widget guard from Fedora: QQC2 ToolButtons pass a null
# QWidget to QStyle for QML controls.
PATCHES=(
	"${FILESDIR}/01-fix-null-toolbutton.patch"
)

RDEPEND="
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	sys-libs/mtdev
	x11-libs/libX11
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DDTK5=OFF
		-DENABLE_QT_XDG_ICON_LOADER=OFF
	)
	cmake_src_configure
}
