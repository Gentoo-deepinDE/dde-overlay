# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg-utils

DESCRIPTION="Linyaps (Linglong) store URI handler for og:// links"
HOMEPAGE="https://github.com/OpenAtom-Linyaps/ll-installer"

# Upstream release tarball; the local snapshot was taken from the 1.6.8 tag.
SRC_URI="https://github.com/OpenAtom-Linyaps/ll-installer/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linyaps-web-store-installer-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-containers/linyaps
	dev-qt/qtbase:6[gui,widgets]
	x11-misc/xdg-utils
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
"

PATCHES=(
	"${FILESDIR}/${P}-fix-desktop-exec.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=Release
		-DQT_VERSION_MAJOR=6
		-DCMAKE_INSTALL_PREFIX=/usr
	)
	cmake_src_configure
}

pkg_postinst() {
	xdg_desktop_database_update
	elog "To register the linyaps store URI handler for the current user, run:"
	elog "  xdg-mime default space.linglong.Installer.desktop x-scheme-handler/og"
}

pkg_postrm() {
	xdg_desktop_database_update
}
