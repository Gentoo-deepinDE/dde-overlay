# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin KWin X11 window manager (KWin 5.27 / Qt6 port)"
HOMEPAGE="https://github.com/linuxdeepin/deepin-kwin"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-2+ LGPL-2+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qt5compat:6[qml]
	dev-qt/qtbase:6[concurrent,dbus,gui,network,opengl,widgets,xml,X]
	dev-qt/qtdeclarative:6[opengl]
	dev-qt/qtsensors:6
	dev-qt/qtshadertools:6
	dev-qt/qtsvg:6
	dev-qt/qttools:6[widgets]
	dev-qt/qtwayland:6
	kde-frameworks/kauth:6
	kde-frameworks/kcmutils:6
	kde-frameworks/kcolorscheme:6
	kde-frameworks/kconfig:6[qml]
	kde-frameworks/kconfigwidgets:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/kcrash:6
	kde-frameworks/kdbusaddons:6
	kde-frameworks/kdeclarative:6
	kde-frameworks/kglobalaccel:6
	kde-frameworks/kguiaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/kidletime:6
	kde-frameworks/knewstuff:6
	kde-frameworks/knotifications:6
	kde-frameworks/kpackage:6
	kde-frameworks/kservice:6
	kde-frameworks/ksvg:6
	kde-frameworks/kwidgetsaddons:6
	kde-frameworks/kwindowsystem:6[X]
	kde-frameworks/kxmlgui:6
	kde-plasma/kglobalacceld
	kde-plasma/kwayland:6
	kde-plasma/breeze:6
	kde-plasma/kdecoration:6
	kde-plasma/plasma-activities:6
	media-libs/fontconfig
	media-libs/freetype
	media-libs/lcms:2
	media-libs/libcanberra
	media-libs/libdisplay-info
	media-libs/libepoxy
	media-libs/libglvnd
	media-libs/mesa[opengl,X]
	sys-apps/systemd
	virtual/libudev
	x11-libs/libX11
	x11-libs/libXi
	x11-libs/libdrm
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-wm
	dde-base/deepin-wayland-protocols
	dde-base/gsettings-qt6
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/wayland-scanner
	kde-frameworks/extra-cmake-modules
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/01-disable-kglobalaccel.patch"
	"${FILESDIR}/02-link-gsettings.patch"
	"${FILESDIR}/03-remove-kglobalaccel-link.patch"
	"${FILESDIR}/04-remove-kwin-wayland-6.1.72.patch"
	# Push overlapping windows aside during interactive move and tag the
	# displayed --version string with -halcyon_rain.
	"${FILESDIR}/05-window-avoidance-and-version.patch"
	# Global candidate-grid planner for multi-window avoidance/slide:
	# non-overlapping moved windows, tiled windows, work-area clamping.
	"${FILESDIR}/06-multi-window-avoidance-planner-6.1.69.patch"
	# Let Fall Apart own close animations when loaded instead of Scale.
	"${FILESDIR}/07-fallapart-over-scale-close.patch"
	# Expose the multitask view as org.gxde.Portal for gxde-ai-see.
	"${FILESDIR}/08-multitask-portal.patch"
	# Qt 6.12: QString::arg has no char16_t overload; cast to uint.
	"${FILESDIR}/09-qt612-unicode-arg-cast.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	# GCC 16 no longer pulls <cstdint> in transitively.
	append-cxxflags -include cstdint
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DKWIN_BUILD_XRENDER_COMPOSITING=ON
		-DKWIN_BUILD_KCMS=OFF
		-DBUILD_TESTING=OFF
		# qmlplugindump tries to open /dev/dri/renderD128, denied by sandbox.
		-DECM_DISABLE_QMLPLUGINDUMP=ON
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	newbin "${FILESDIR}/deepin-kwin_x11" deepin-kwin_x11

	# Deepin KWin reads several of its settings through DConfig. Upstream
	# does not ship these schemas in the 6.1.70 tarball.
	insinto /usr/share/dsg/configs/org.kde.kwin
	doins "${FILESDIR}"/org.kde.kwin.compositing.json
	doins "${FILESDIR}"/org.kde.kwin.cursor.json
	doins "${FILESDIR}"/org.kde.kwin.logging.json
	insinto /usr/share/dsg/configs/org.kde.kwin.decoration
	doins "${FILESDIR}"/org.kde.kwin.decoration.titlebar.json

	insinto /etc/xdg
	doins "${FILESDIR}"/kwinrc
}
