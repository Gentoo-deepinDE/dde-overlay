# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin file manager, desktop icons and Treeland desktop plugin"
HOMEPAGE="https://github.com/linuxdeepin/dde-file-manager"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	# Upstream installs dfm-trash.sh with install(FILES ...) at 0644; the
	# desktop Trash entry runs it through a systemd transient unit and
	# fails with 203/EXEC (Fedora DDE fix, 2026-12-07).  Make it 0755.
	"${FILESDIR}/01-trash-script-executable.patch"
	"${FILESDIR}/01-fedora-disable-appimage-qt611.patch"
	"${FILESDIR}/02-pc-remove-libappimage.patch"
	"${FILESDIR}/0001-dpf-centralize-event-converter.patch"
	"${FILESDIR}/03-qt612-mutable-mutex.patch"
	# The desktop plugin starts together with the window manager.  Qt can
	# report an empty screen list (or screens with an empty name and 0x0
	# geometry) while the compositor configures XRandR.  ddplugin-core cached
	# that state and never created a canvas surface, so the desktop had no
	# icons and no context menu.  Wait for valid screens and rebuild.
	"${FILESDIR}/04-wait-valid-screens.patch"
	# Fedora 6.6.13-3 also installs dde-property-dialog as executable.
	"${FILESDIR}/05-install-property-dialog.patch"
	# The address-bar completion popup must not grab the keyboard on
	# Wayland; Qt::Popup hides on every edit and can lose the key release.
	"${FILESDIR}/06-wayland-non-grabbing-completer.patch"
)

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
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DCMAKE_CXX_FLAGS=-Wno-c++11-narrowing
	)
	cmake_src_configure
}
