# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-album"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	media-libs/libexif
	media-libs/libheif
	media-libs/libraw
	media-libs/tiff
	dde-base/dtkdeclarative
	dde-base/util-dfm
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
	# FFmpeg 7+ removed AVCodecParameters::channels; use ch_layout.
	sed -i 's/audio_dec_ctx->channels/audio_dec_ctx->ch_layout.nb_channels/' \
		src/src/imageengine/movieservice.cpp || die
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
