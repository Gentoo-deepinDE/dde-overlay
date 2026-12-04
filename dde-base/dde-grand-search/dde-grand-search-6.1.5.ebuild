# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/dde-grand-search"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}/dde-grand-search-6.1.5-libdir.patch"
	"${FILESDIR}/dde-grand-search-6.1.5-wayland-activate.patch"
	"${FILESDIR}/dde-grand-search-6.1.5-wayland-no-close-on-inactive.patch"
)

RDEPEND="
	app-text/poppler[cxx]
	dev-cpp/lucene++
	dev-libs/boost
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	media-libs/libjpeg-turbo
	media-libs/taglib
	media-video/ffmpeg
	media-video/ffmpegthumbnailer
	dde-base/dde-shell
	dde-base/dde-tray-loader
	dde-base/deepin-pdfium
	dde-base/deepin-service-manager
	dde-base/dtkcore
	dde-base/dtkdeclarative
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

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DQt6_LRELEASE_EXECUTABLE="$(qmake6 -query QT_INSTALL_BINS)/lrelease"
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	# Some deepin CMake files hardcode DESTINATION "lib"; Gentoo requires lib64.
	if [[ -d ${ED}/usr/lib && ! -L ${ED}/usr/lib ]]; then
		mkdir -p "${ED}/usr/lib64" || die
		cp -a "${ED}"/usr/lib/. "${ED}"/usr/lib64/ || die
		rm -rf "${ED}/usr/lib" || die
	fi
}
