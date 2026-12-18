# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop xdg-utils

CRISPASR_COMMIT="5d7d8dd00c533213376fa7f910852ffc48762393"
GGML_COMMIT="c36dab89b662838f0f5d4826c399198c0b90bbfc"

DESCRIPTION="EchoFlow offline voice input method for Fcitx5"
HOMEPAGE="https://github.com/linuxdeepin/deepin-echoflow"
SRC_URI="
	https://github.com/linuxdeepin/${PN}/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/hualet/CrispASR/archive/${CRISPASR_COMMIT}.tar.gz
		-> CrispASR-${CRISPASR_COMMIT}.tar.gz
	https://github.com/CrispStrobe/ggml/archive/${GGML_COMMIT}.tar.gz
		-> ggml-${GGML_COMMIT}.tar.gz
"

S="${WORKDIR}/deepin-echoflow-${PV}"

LICENSE="GPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-i18n/fcitx
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	media-libs/libpulse
	media-video/pipewire
	sci-libs/openblas
	x11-libs/libxcb
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}
	x11-base/xorg-proto
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-fcitx5-cxx20.patch"
	"${FILESDIR}/${P}-systemd-workingdir.patch"
)

src_unpack() {
	default
	rm -rf "${S}/third_party/crispasr" || die
	mv "${WORKDIR}/CrispASR-${CRISPASR_COMMIT}" "${S}/third_party/crispasr" || die
	rm -rf "${S}/third_party/crispasr/ggml" || die
	mv "${WORKDIR}/ggml-${GGML_COMMIT}" "${S}/third_party/crispasr/ggml" || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)"
		-DECHOFLOW_BUILD_TESTS=OFF
		-DECHOFLOW_CPU_TARGET=native
	)
	cmake_src_configure
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
	elog "EchoFlow installs a Fcitx5 addon and per-user systemd services."
	elog "Enable them for your graphical session with:"
	elog "  systemctl --user daemon-reload"
	elog "  systemctl --user enable --now echoflow.service echoflow-ui.service"
	elog "  fcitx5 -rd"
	elog "Speech models are downloaded from the EchoFlow settings window."
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
