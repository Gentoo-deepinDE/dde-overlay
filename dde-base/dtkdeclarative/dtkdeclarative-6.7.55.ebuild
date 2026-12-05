# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit declarative/QML library"
HOMEPAGE="https://github.com/linuxdeepin/dtkdeclarative"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="LGPL-3.0-or-later"
SLOT="6"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[dbus,gui]
	dev-qt/qtdeclarative:6[opengl]
	dev-qt/qtshadertools:6
	dev-qt/qttools:6[linguist]
	media-libs/mesa
	x11-libs/libxkbcommon
	dde-base/dtkcommon
	dde-base/dtkcore
	dde-base/dtkgui
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

PATCHES=(
	"${FILESDIR}/01-qt612-palette.patch"
	"${FILESDIR}/02-drop-unused-qrhivulkan-include.patch"
	"${FILESDIR}/03-guard-null-sgcontext.patch"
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
