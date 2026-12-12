# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin Toolkit core library"
HOMEPAGE="https://github.com/linuxdeepin/dtkcore"
COMMIT="30a9c480372f0fe27a0eccf7001356f7b1667fc0"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${COMMIT}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linuxdeepin-${PN}-${COMMIT:0:7}"

LICENSE="LGPL-3.0-or-later"
SLOT="6"
KEYWORDS="~amd64"

RDEPEND="
	app-i18n/uchardet
	dev-libs/icu:=
	dev-libs/spdlog:=
	dev-qt/qtbase:6[concurrent,dbus,gui,xml]
	sys-apps/systemd
	dde-base/dtkcommon
	dde-base/dtklog
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DDTK5=OFF
		-DBUILD_WITH_SYSTEMD=ON
	)
	cmake_src_configure
}
