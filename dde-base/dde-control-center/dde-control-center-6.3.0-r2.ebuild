# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Control Center"
HOMEPAGE="https://github.com/linuxdeepin/dde-control-center"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.0/${PN}-6.3.0.tar.gz -> ${PN}-6.3.0.tar.gz"

S="${WORKDIR}/${PN}-6.3.0"

# Source snapshot with Wobbly, fourth dock mode and Qt 6.10 fixes merged:
# https://github.com/Gentoo-deepinDE/dde-control-center/tree/6.3.0

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	# Read the Treeland font state from the compositor; only commit font
	# size/family changes once the page is initialized.
	"${FILESDIR}/09-treeland-font-state.patch"
)

RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6[qml]
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	media-video/ffmpegthumbnailer
	sys-apps/systemd
	sys-auth/polkit-qt
	dde-base/dde-api
	dde-base/deepin-pw-check
	dde-base/dde-shell
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/treeland-protocols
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
		-DBUILD_TESTING=OFF
		-DENABLE_WARNINGS_AS_ERRORS=OFF
		-DDISABLE_AUTHENTICATION=ON
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
