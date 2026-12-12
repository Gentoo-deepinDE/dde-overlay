# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit widget library"
HOMEPAGE="https://github.com/linuxdeepin/dtkwidget"
COMMIT="8a34d161dbe12c6bcf3e03872d2b0aafbf1110f4"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${COMMIT}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linuxdeepin-${PN}-${COMMIT:0:7}"

LICENSE="LGPL-3.0-or-later"
SLOT="6"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[concurrent,gui,network,widgets]
	dev-qt/qtsvg:6
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/startup-notification
	x11-libs/xcb-util
	dde-base/dtkcore
	dde-base/dtkgui
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

PATCHES=(
	"${FILESDIR}/01-qt612-no-qcups-private.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DDTK5=OFF
		-DBUILD_DOCS=OFF
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
