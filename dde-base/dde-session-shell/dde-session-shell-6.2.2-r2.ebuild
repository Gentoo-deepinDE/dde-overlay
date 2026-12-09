# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin session shell (lock screen and LightDM greeter)"
HOMEPAGE="https://github.com/linuxdeepin/dde-session-shell-snipe"
# Snapshot d287fec (2026-11-27), seven commits after the 6.2.2 tag:
# authentication framework recovery (+111 lines in deepinauthframework),
# session-conflict handling, and the lock/greeter sync commits.
SRC_URI="https://github.com/linuxdeepin/${PN}-snipe/archive/d287fec5187f0f795bbd25ef8f7ab322fc9b48ee.tar.gz -> dde-session-shell-6.2.2-d287fec.tar.gz"

S="${WORKDIR}/dde-session-shell-snipe-d287fec5187f0f795bbd25ef8f7ab322fc9b48ee"

LICENSE="GPL-3+ LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# Fedora DDE-remix style fix: the greeter used to show no password
# entry when the optional deepin-authenticate daemon is absent; fall
# back to PAM authentication at startup.
PATCHES=(
	"${FILESDIR}/02-lightdm-qt6-visibility.patch"
	"${FILESDIR}/03-greeter-pam-fallback.patch"
)

# No sudo dependency: privileged desktop operations use polkit/pkexec.
# System elevation on this overlay is doas, not sudo.
RDEPEND="
	app-crypt/libsecret
	dev-libs/glib:2
	dev-libs/openssl:=
	dev-qt/qtbase:6[dbus,gui,network,widgets,xml]
	dev-qt/qtsvg:6
	sys-apps/dbus
	sys-apps/systemd
	sys-auth/polkit
	sys-libs/pam
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/xcb-util-wm
	x11-misc/lightdm[qt6]
	dde-base/dtkcore
	dde-base/dtkwidget
	dde-base/deepin-wallpapers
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
	# LightDM session PAM stack, matching Arch's packaging.
	sed -i 's/common-auth/system-login/' files/pam.d/dde-lock || die
	# Gentoo installs Qt tools under lib64.
	sed -i "s#/usr/lib/qt\${QT_VERSION_MAJOR}/bin#/usr/$(get_libdir)/qt6/bin#" CMakeLists.txt || die
	# Tests are built unconditionally upstream; skip them for the package.
	sed -i 's/^add_subdirectory(tests)/# add_subdirectory(tests)/' CMakeLists.txt || die
}

src_install() {
	cmake_src_install
	# The upstream wrapper expects /usr/libexec/deepin, but CMake installs
	# the binary under /usr/lib/deepin.
	dodir /usr/libexec/deepin
	dosym ../../lib/deepin/dde-lock /usr/libexec/deepin/dde-lock
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DDDE_SESSION_SHELL_SNIPE=ON
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBEXECDIR=lib
		-DCMAKE_INSTALL_SYSCONFDIR=/etc
	)
	cmake_src_configure
}
