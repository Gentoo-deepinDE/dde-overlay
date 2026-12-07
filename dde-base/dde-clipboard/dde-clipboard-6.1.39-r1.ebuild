# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin clipboard manager and dock plugin (screenshot-copy fix branch)"
HOMEPAGE="https://github.com/LFRon/dde-clipboard-fix"
# Fedora DDE 6.1.39-6.20261203git6c11262: track the LFRon fix branch that
# delivers large screenshot payloads through non-blocking Xwayland
# selection pipes without truncation (HiDPI copy into QQ/WeChat).
SRC_URI="https://github.com/LFRon/dde-clipboard-fix/archive/6c112622355b7bc5a6a706dac1cecda3eead0a50.tar.gz -> dde-clipboard-fix-6c112622.tar.gz"

S="${WORKDIR}/dde-clipboard-fix-6c112622355b7bc5a6a706dac1cecda3eead0a50"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtwayland:6
	dev-qt/qtsvg:6
	sys-apps/systemd
	dde-base/dde-shell
	dde-base/dde-tray-loader
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/gio-qt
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
		-DENABLE_COV=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
