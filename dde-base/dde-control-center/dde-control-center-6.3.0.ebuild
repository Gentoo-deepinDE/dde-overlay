# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Control Center"
HOMEPAGE="https://github.com/linuxdeepin/dde-control-center"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

PATCHES=(
	"${FILESDIR}/02-skip-ts-convert.patch"
	"${FILESDIR}/03-treeland-require-wayland.patch"
	"${FILESDIR}/04-fix-systeminfo-values.patch"
	"${FILESDIR}/05-systeminfo-logo-guard.patch"
	"${FILESDIR}/06-eye-comfort-size-policy.patch"
	# Deepin Control Center switch for the built-in KWin wobbly windows
	# effect (X11), with zh_CN/zh_TW/zh_HK translations.  Rebased for 6.3.0.
	"${FILESDIR}/07-wobbly-windows-setting-6.3.0.patch"
	# Fourth dock mode (value 3) matching dde-shell's patched-in
	# three-island fashion layout.  Rebased for 6.3.0.
	"${FILESDIR}/08-dock-three-island-mode-6.3.0.patch"
)

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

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

src_prepare() {
	cmake_src_prepare
	# Bloom icon theme for the Qt6 icon lookup.
	sed -i '/QIcon::setFallbackSearchPaths(fallbacks);/a\    QIcon::setThemeName(QStringLiteral("bloom"));' \
		src/dde-control-center/main.cpp || die
	# Older wlr protocols lack the adaptive-sync member.
	sed -i 's/, &WQt::OutputHead::handleAdaptiveSync//' \
		src/plugin-display/wayland/client/OutputManager.cpp || die
	# The eye-comfort applet has no height on X11 until the dock sends a
	# size message; give it a stable size so the quick panel content is not
	# clipped to the icon.
	sed -i 's/setFixedWidth(Dock::DOCK_POPUP_WIDGET_WIDTH);/setFixedSize(Dock::DOCK_POPUP_WIDGET_WIDTH, 320);/' \
		src/dock-plugins/eye-comfort-mode/eyecomfortmodeapplet.cpp || die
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
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}
