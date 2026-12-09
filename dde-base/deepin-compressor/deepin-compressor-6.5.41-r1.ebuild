# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin desktop application"
HOMEPAGE="https://github.com/linuxdeepin/deepin-compressor"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# Fedora DDE 6.5.41-2: store tiny deflate blocks verbatim, use libzip
# for ZIP reading/extraction instead of the write-only clipzip punzip,
# and add Qt's LibrariesPath to the archive-plugin search path.
PATCHES=(
	"${FILESDIR}/01-fix-small-deflate.patch"
	"${FILESDIR}/02-use-libzip-for-extraction.patch"
	"${FILESDIR}/03-fix-plugin-library-path.patch"
)

RDEPEND="
	app-arch/libarchive
	app-crypt/libsecret
	app-text/poppler[cxx]
	dev-libs/libzip
	dev-libs/openssl:=
	dev-qt/qt5compat:6
	dev-qt/qtbase:6[concurrent,dbus,gui,network,widgets]
	dev-qt/qtsvg:6
	kde-frameworks/karchive:6
	kde-frameworks/kcodecs:6
	sys-apps/util-linux
	sys-fs/lvm2
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/gsettings-qt6
	dde-base/udisks2-qt6
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DBUILD_TESTING=OFF
		-DCMAKE_INSTALL_LIBDIR=lib64
		-DQt6_LRELEASE_EXECUTABLE="$(qmake6 -query QT_INSTALL_BINS)/lrelease"
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	# Upstream installs a relative RUNPATH ("lib64/deepin-compressor/plugins"),
	# which does not resolve from /usr/bin. Register the plugin directory so the
	# loader can find libcompressor-interface.so and the plugins.
	echo "/usr/lib64/deepin-compressor/plugins" > "${T}/deepin-compressor.conf" || die
	insinto /etc/ld.so.conf.d
	doins "${T}/deepin-compressor.conf"
}

pkg_postinst() {
	ebegin "Updating dynamic linker cache"
	ldconfig
	eend $?
}
