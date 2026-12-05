# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Control Center"
HOMEPAGE="https://github.com/linuxdeepin/dde-control-center"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	"${FILESDIR}/01-x11-no-accounts.patch"
	"${FILESDIR}/02-wlr-no-adaptive-sync.patch"
)

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	media-video/ffmpegthumbnailer
	sys-apps/systemd
	sys-auth/polkit-qt
	dde-base/dde-api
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

src_prepare() {
	cmake_src_prepare
	# Restore the third (fashion) dock display mode hidden by upstream.
	sed -i 's#^\s*// ListElement { text: qsTr("Fashion Mode")#        ListElement { text: qsTr("Fashion Mode")#' \
		src/plugin-dock/qml/DockMain.qml || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DENABLE_WARNINGS_AS_ERRORS=OFF
		-DDISABLE_AUTHENTICATION=ON
		-DDISABLE_PRIVACY_PLUGIN=ON
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
