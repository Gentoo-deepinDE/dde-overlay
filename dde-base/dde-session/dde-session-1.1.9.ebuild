# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin session manager and systemd user session glue"
HOMEPAGE="https://github.com/linuxdeepin/dde-session"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	sys-apps/systemd
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	uos-dde/dtkcore
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/01-qt6-port.patch"
)

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install

	# dde-service-manager (and other 6.x components) Requisite this target.
	# It was split out of dde-session in newer releases; provide a compat unit.
	insinto /usr/lib/systemd/user
	doins "${FILESDIR}"/dde-session-core.target
	dosym ../dde-session-core.target /usr/lib/systemd/user/dde-session-pre.target.wants/dde-session-core.target
}
