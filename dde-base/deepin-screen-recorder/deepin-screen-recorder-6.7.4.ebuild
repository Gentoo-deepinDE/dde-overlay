# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-screen-recorder"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

src_prepare() {
	# Import Qt6::WaylandClientPrivate (private headers ship with qtwayland).
	sed -i '/^add_subdirectory(src)/i find_package(Qt6 REQUIRED COMPONENTS WaylandClientPrivate QUIET)' CMakeLists.txt || die
	# The scroll/merge code uses OpenCV. Upstream links a bundled
	# "opencv_small" library; use the system OpenCV 4 instead.
	sed -i '/^pkg_check_modules(DSR_MAIN_DEPENDENCIES REQUIRED IMPORTED_TARGET/i pkg_check_modules(OpenCV REQUIRED IMPORTED_TARGET opencv4)' src/CMakeLists.txt || die
	sed -i 's#^\(\s*\)find_library(DSR_OPENCV_SMALL NAMES opencv_small REQUIRED)#\1\# & (disabled: use system OpenCV)#' src/CMakeLists.txt || die
	sed -i 's#target_link_libraries(${DSR_MAIN_TARGET} PRIVATE ${DSR_OPENCV_SMALL})#target_link_libraries(${DSR_MAIN_TARGET} PRIVATE PkgConfig::OpenCV)#' src/CMakeLists.txt || die
	cmake_src_prepare
}

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/libusb:1
	dev-qt/qtbase:6[concurrent,dbus,gui,network,opengl,sql,widgets,xml]
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	media-libs/gst-plugins-base
	media-libs/mesa
	media-libs/opencv
	media-video/ffmpeg
	media-video/ffmpegthumbnailer
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXinerama
	x11-libs/libXtst
	x11-libs/libdrm
	x11-libs/xcb-util
	dde-base/dde-tray-loader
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

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DDSR_ENABLE_OCR_SCROLL=ON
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
