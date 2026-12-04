# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-camera"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libusb:1
	dev-qt/qtbase:6[concurrent,dbus,gui,network,opengl,widgets]
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	media-libs/libva[X]
	media-libs/libv4l
	media-libs/libsdl2
	media-libs/portaudio
	media-video/ffmpeg
	media-video/ffmpegthumbnailer
	virtual/libudev
	x11-libs/libpciaccess
	uos-dde/libimagevisualresult
	uos-dde/dtkcore
	uos-dde/dtkgui
	uos-dde/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_prepare() {
	# The bundled libcam prototypes do not match their definitions/callers.
	sed -i 's/v4l2core_time_get_timestamp(my_vd)/v4l2core_time_get_timestamp()/' \
		libcam/libcam/camview.c || die
	sed -i 's/^int start_encoder_thread();/int start_encoder_thread(void *data);/' \
		libcam/libcam/camview.h || die
	sed -i 's/start_encoder_thread();/start_encoder_thread(NULL);/g' \
		libcam/libcam/camview.c src/src/videowidget.cpp || die
	# FFmpeg 7 removed AVFrame/AVCodecContext::channels.
	sed -i 's/->channels/->ch_layout.nb_channels/g' \
		libcam/libcam_encoder/encoder.c || die
	# vaGetDisplay() lives in the X11 libva header.
	sed -i 's|#include <va/va.h>|#include <va/va.h>\n#include <va/va_x11.h>|' \
		libcam/libcam_encoder/encoder.c || die
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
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
