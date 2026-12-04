# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin file index/search backend (userland daemon and library)"
HOMEPAGE="https://github.com/linuxdeepin/deepin-anything"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libnl:3
	dev-libs/libpcre2:=
	dev-qt/qtbase:6[concurrent,dbus]
	sys-apps/util-linux
	sys-auth/polkit-qt:6
	sys-kernel/dkms
	uos-dde/udisks2-qt6
	=uos-dde/deepin-anything-dkms-${PV}
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

src_prepare() {
	# The kernel module is packaged separately as deepin-anything-dkms.
	sed -i '/add_subdirectory("kernelmod")/d' src/CMakeLists.txt || die
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "The deepin-anything-server daemon indexes file changes reported by"
		elog "the vfs_monitor kernel module (installed by deepin-anything-dkms)."
		elog "Enable it with:"
		elog "    systemctl enable --now deepin-anything-server.service"
	fi
}
