# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Three-island classic fashion mode add-on for dde-shell"
HOMEPAGE="https://github.com/linuxdeepin/dde-shell"
SRC_URI="https://github.com/linuxdeepin/dde-shell/archive/${PV}/dde-shell-${PV}.tar.gz -> dde-shell-${PV}.tar.gz"

S="${WORKDIR}/dde-shell-${PV}"

# The first patches mirror dde-shell/files for 6.2.2. The add-on is built from
# the same patched sources as the base package, so the replacement dock plugin
# stays ABI- and behaviour-compatible. Only the delta is installed by this
# package; dde-shell itself is left untouched.
PATCHES=(
	"${FILESDIR}/12-notification-and-card.patch"
	"${FILESDIR}/01-optional-examples.patch"
	"${FILESDIR}/02-strip-usr-include.patch"
	"${FILESDIR}/03-tray-popup-lifecycle.patch"
	"${FILESDIR}/04-fix-hidden-dock-black-band.patch"
	"${FILESDIR}/08-dock-keep-showing-leave.patch"
	"${FILESDIR}/09-dock-keep-showing-no-fullscreen-hide.patch"
	"${FILESDIR}/10-dock-solid-background-622.patch"
	"${FILESDIR}/11-dock-force-bottom-keep.patch"
	"${FILESDIR}/13-dock-island-fashion.patch"
	"${FILESDIR}/14-notification-bubble-offset.patch"
	# Island mode keeps the window-wide blur and drops the per-island
	# StyledBehindWindowBlur: the per-region path never materializes on the
	# client side (blurArea is only computed once a region exists), so the
	# window blur showing through the islands' rounded backgrounds is the
	# reliable way to keep blur in the islands and out of the gaps.
	"${FILESDIR}/15-dock-island-windowblur.patch"
)

LICENSE="GPL-3+ LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	~dde-base/dde-shell-${PV}
	dev-cpp/yaml-cpp
	dev-libs/glib:2
	dev-libs/icu
	dev-qt/qtbase:6[concurrent,dbus,gui,network,sql,widgets,xml]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6[qml]
	kde-frameworks/extra-cmake-modules
	sys-apps/dbus
	sys-apps/systemd
	x11-libs/libX11
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util
	x11-libs/xcb-util-wm
	dde-base/dde-api
	dde-base/dde-tray-loader
	dde-base/dtkcore
	dde-base/dtkdeclarative
	dde-base/dtkgui
	dde-base/treeland-protocols
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	# Keep the same build fixes as the base dde-shell package.
	sed -i '/^[[:space:]]*DS_LIB$/d' panels/dock/frame/CMakeLists.txt || die
	sed -i 's/WaylandClientPrivate WaylandCompositorPrivate QuickTemplates2Private REQUIRED/WaylandClientPrivate WaylandCompositorPrivate QuickTemplates2Private QuickPrivate REQUIRED/' CMakeLists.txt || die
	sed -i 's/if (valid) {/if (true) {/' panels/dock/package/main.qml || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	append-cxxflags -Wno-error=deprecated-declarations
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_WITH_X11=ON
		-DDS_BUILD_WITH_QT6=ON
		-DBUILD_TESTING=OFF
		-DBUILD_EXAMPLES=OFF
		-DFRAME_BUILD_COVERAGE=OFF
		-DAPPLETS_BUILD_COVERAGE=OFF
		-DDOCK_BUILD_COVERAGE=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}

src_install() {
	local stage="${WORKDIR}/stage"
	DESTDIR="${stage}" cmake_build install

	# Only the dock components changed by this add-on are installed, into a
	# private prefix. dde-shell's own files are never replaced or modified.
	dodir /usr/share/dde-shell-fashion-addon/packages
	cp -a "${stage}/usr/share/dde-shell/org.deepin.ds.dock" \
		"${D}/usr/share/dde-shell-fashion-addon/packages/" || die
	cp -a "${stage}/usr/share/dde-shell/org.deepin.ds.dock.taskmanager" \
		"${D}/usr/share/dde-shell-fashion-addon/packages/" || die
	cp -a "${stage}/usr/share/dde-shell/org.deepin.ds.dock.tray" \
		"${D}/usr/share/dde-shell-fashion-addon/packages/" || die
	cp -a "${stage}/usr/share/dde-shell/org.deepin.ds.notificationbubble" \
		"${D}/usr/share/dde-shell-fashion-addon/packages/" || die

	dodir /usr/lib64/dde-shell-fashion-addon/plugins
	cp -a "${stage}/usr/lib64/dde-shell/org.deepin.ds.dock.so" \
		"${D}/usr/lib64/dde-shell-fashion-addon/plugins/" || die

	# Prepend the private package and plugin directories for dde-shell. The
	# shell then loads the add-on dock package while every other package and
	# plugin keeps coming from the base dde-shell installation.
	insinto /etc/systemd/user/dde-shell@DDE.service.d
	doins "${FILESDIR}/50-dde-shell-fashion-addon.conf"

	dodoc "${FILESDIR}/README.md"
}

pkg_postinst() {
	elog "Three-island fashion mode add-on installed."
	elog "Restart the shell session, or run:"
	elog "  systemctl --user restart dde-shell@DDE.service"
	elog "Then select 'DeepinV23Beta2 Fashion Mode' in the dock Mode menu."
	elog
	elog "For launchers that do not use the systemd user unit, export:"
	elog "  DDE_SHELL_PACKAGE_PATH=/usr/share/dde-shell-fashion-addon/packages"
	elog "  DDE_SHELL_PLUGIN_PATH=/usr/lib64/dde-shell-fashion-addon/plugins"
}
