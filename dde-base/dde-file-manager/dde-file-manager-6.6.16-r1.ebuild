# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin file manager, desktop icons and Treeland desktop plugin"
HOMEPAGE="https://github.com/linuxdeepin/dde-file-manager"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/6.6.16/${PN}-6.6.16.tar.xz -> ${PN}-6.6.16.tar.xz"

S="${WORKDIR}/${PN}-6.6.16"


LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	app-text/poppler[cxx]
	dev-libs/boost
	dev-libs/glib:2
	dev-libs/icu
	media-libs/libheif
	dev-libs/openssl:=
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	gnome-base/gvfs
	kde-frameworks/syntax-highlighting:6
	media-libs/taglib
	sys-apps/systemd
	sys-auth/polkit-qt
	sys-fs/cryptsetup
	sys-fs/lvm2
	x11-libs/libX11
	x11-libs/xcb-util-wm
	dde-base/dde-shell
	dde-base/dde-tray-loader
	dde-base/deepin-pdfium
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/udisks2-qt6
	dde-base/util-dfm
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DOPT_ENABLE_BUILD_UT=OFF
		-DOPT_ENABLE_BUILD_TESTS=OFF
		-DBUILD_TESTING=OFF
		-DOPT_ENABLE_APPIMAGE=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DCMAKE_CXX_FLAGS=-Wno-c++11-narrowing
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	# Upstream installs dfm-trash.sh with install(FILES ...) at 0644.  The
	# desktop Trash entry runs it through a systemd transient unit, which
	# fails with 203/EXEC / permission denied unless it is executable.
	fperms 0755 /usr/bin/dfm-trash.sh
}
