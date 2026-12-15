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
	media-libs/gst-plugins-base
	media-libs/gstreamer
	media-libs/portaudio
	media-video/ffmpeg
	media-video/ffmpegthumbnailer
	virtual/libudev
	x11-libs/libpciaccess
	dde-base/libimagevisualresult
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


src_prepare() {
	# CMake 4 no longer accepts cmake_minimum_required(VERSION 3.0).
	eapply "${FILESDIR}/01-cmake-minimum-version.patch"
	# FFmpeg 7+ removed avcodec_close/avcodec_get_context_defaults3; provide
	# no-op/flush compat wrappers so the runtime loader does not call NULL.
	eapply "${FILESDIR}/02-ffmpeg-removed-symbols.patch"
	# GCC 15 defaults to C23 where empty parameter lists mean (void).
	eapply "${FILESDIR}/03-c23-prototypes.patch"
	# FFmpeg 8 dropped the legacy FF_PROFILE_* aliases.
	eapply "${FILESDIR}/04-ffmpeg8-profile-aliases.patch"
	# FFmpeg 8 removed the old audio channels/channel_layout fields; use
	# AVChannelLayout, and pull vaGetDisplay from va/va_x11.h.
	eapply "${FILESDIR}/05-ffmpeg8-channel-layout.patch"
	# FFmpeg 9 removed AVCodec.sample_fmts/supported_samplerates.
	eapply "${FILESDIR}/06-ffmpeg9-codec-fields.patch"
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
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
