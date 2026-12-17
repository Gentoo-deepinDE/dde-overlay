# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin DConfig and D-Bus service manager"
HOMEPAGE="https://github.com/linuxdeepin/deepin-service-manager"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/6.3.1/${PN}-6.3.1.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-6.3.1"

LICENSE="LGPL-3.0-or-later"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui,widgets]
	sys-apps/systemd
	dde-base/dtkcore
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_install() {
	cmake_src_install

	insinto /usr/lib/systemd/user/deepin-service-manager.service.d
	doins "${FILESDIR}"/10-dde-session-core.conf
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
	)
	cmake_src_configure
}
