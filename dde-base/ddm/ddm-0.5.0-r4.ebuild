# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Display Manager"
HOMEPAGE="https://github.com/linuxdeepin/ddm"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${PN}-${PV}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	sys-apps/systemd
	sys-libs/pam
	x11-libs/libXau
	dde-base/dtkcore
	dde-base/treeland-protocols
	dde-base/dde-seatd
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-libs/wayland-protocols
	virtual/pkgconfig
"

# Fedora DDE 0.5.0-9..18: the kmscon VT conflict (01), the session
# lifecycle fixes (02) and the logout teardown (03).  0.5.0-14..18 fix
# the black screen and false password errors after logout: stop the old
# Treeland before tearing down the user, wait for user@UID.service to
# disappear, query the real active VT while starting Treeland, and tear
# down only the logging-out UID so other Treeland sessions survive.
PATCHES=(
	"${FILESDIR}/01-kmscon-conflict.patch"
	"${FILESDIR}/02-ddm-session-lifecycle.patch"
	"${FILESDIR}/03-restart-treeland-on-logout.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_MAN_PAGES=OFF
		-DWERROR=OFF
	)
	cmake_src_configure
}
