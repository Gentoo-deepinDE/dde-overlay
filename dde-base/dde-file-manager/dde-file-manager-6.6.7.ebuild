# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin file manager, desktop icons and Treeland desktop plugin"
HOMEPAGE="https://github.com/linuxdeepin/dde-file-manager"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	"${FILESDIR}/01-fedora-disable-appimage-qt611.patch"
	"${FILESDIR}/02-pc-remove-libappimage.patch"
	"${FILESDIR}/03-qt612-mutable-mutex.patch"
)

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/icu
	media-libs/libheif
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	kde-frameworks/syntax-highlighting:6
	sys-apps/systemd
	sys-auth/polkit-qt
	x11-libs/libX11
	x11-libs/xcb-util-wm
	dde-base/dde-shell
	dde-base/dde-tray-loader
	dde-base/deepin-pdfium
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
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
	# Qt 6 / clang 23: qsizetype -> int narrowing in braced initialisers.
	sed -i 's/int count { currentClass->subWidgets().size() }/int count { static_cast<int>(currentClass->subWidgets().size()) }/' \
		src/plugins/desktop/ddplugin-organizer/options/organizationgroup.cpp || die
	sed -i 's/int windowCount { FMWindowsIns.windowIdList().size() }/int windowCount { static_cast<int>(FMWindowsIns.windowIdList().size()) }/' \
		src/plugins/filemanager/dfmplugin-core/utils/corehelper.cpp || die
	sed -i 's/int lazyCount { DPF_NAMESPACE::LifeCycle::lazyLoadList().size() }/int lazyCount { static_cast<int>(DPF_NAMESPACE::LifeCycle::lazyLoadList().size()) }/' \
		src/plugins/filemanager/dfmplugin-core/utils/corehelper.cpp || die
	sed -i 's/int size { urlList.size() }/int size { static_cast<int>(urlList.size()) }/' \
		src/plugins/daemon/tag/tagdbhandler.cpp || die
	# Qt 6.11+ QString::arg no longer accepts char16_t directly.
	sed -i 's/ch.unicode(), 2, 16/static_cast<uint>(ch.unicode()), 2, 16/' \
		src/plugins/filemanager/dfmplugin-disk-encrypt-entry/utils/encryptutils.cpp || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_CXX_FLAGS=-Wno-c++11-narrowing
		-DOPT_ENABLE_BUILD_UT=OFF
		-DOPT_ENABLE_BUILD_TESTS=OFF
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
