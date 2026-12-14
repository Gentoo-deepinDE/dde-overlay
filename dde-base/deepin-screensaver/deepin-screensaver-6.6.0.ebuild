# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin screensaver viewer and session-lock helpers"
HOMEPAGE="https://github.com/linuxdeepin/deepin-screensaver"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	x11-libs/libxkbcommon
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets,X]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	x11-libs/libX11
	x11-libs/libXScrnSaver
	x11-libs/libXext
	x11-libs/libxcb
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	# Qt >= 6.10 splits private modules into separate CMake packages;
	# upstream only looks up GuiPrivate.
	sed -i 's/find_package(Qt6 REQUIRED COMPONENTS GuiPrivate)/find_package(Qt6 REQUIRED COMPONENTS GuiPrivate WaylandClientPrivate)/' \
		src/CMakeLists.txt || die
	# Qt 6.11 has sendExposeEvent(), not sendRecursiveExposeEvent().
	# Qt 6.11 has no public recursive-expose API; requestUpdate() is enough here.
	sed -i 's/platform->sendRecursiveExposeEvent();/window->requestUpdate();/' \
		src/sessionlock.cpp || die
	# Qt 6.11 no longer exports Qt6_LRELEASE_EXECUTABLE; use the imported target.
	sed -i 's#set(QT_LRELEASE "/lib/qt${QT_VERSION_MAJOR}/bin/lrelease")#set(QT_LRELEASE Qt6::lrelease)#' \
		cmake/translation-generate.cmake || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
