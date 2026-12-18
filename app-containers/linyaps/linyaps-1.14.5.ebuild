# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Linyaps (Linglong) cross-distribution application package manager and runtime"
HOMEPAGE="https://github.com/OpenAtom-Linyaps/linyaps"
SRC_URI="https://github.com/OpenAtom-Linyaps/linyaps/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/linyaps-${PV}"

LICENSE="LGPL-3+ GPL-2+ BSD-3-Clause MIT CC0-1.0 CC-BY-4.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=app-containers/linyaps-box-2.3.6
	acct-group/deepin-linglong
	acct-user/deepin-linglong
	dev-libs/glib:2
	dev-libs/libfmt
	dev-libs/openssl:=
	dev-qt/qtbase:6[dbus]
	dev-util/ostree
	net-misc/curl
	sys-apps/shadow
	sys-apps/systemd
	sys-apps/util-linux
	sys-auth/polkit
	sys-fs/erofs-utils[fuse]
	sys-fs/fuse
	sys-fs/fuse-overlayfs
	sys-libs/libcap
	virtual/libelf
"
DEPEND="${RDEPEND}
	dev-cpp/cli11
	dev-cpp/expected
	dev-cpp/nlohmann_json
	dev-cpp/yaml-cpp
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	sys-devel/gettext
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-0001-export-deepin-directories.patch"
	"${FILESDIR}/${P}-0002-skip-mapping-mounted-host-paths.patch"
	"${FILESDIR}/${P}-0003-host-dynamic-paths.patch"
)

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"

	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=Release
		# Gentoo's cmake.eclass forces BUILD_SHARED_LIBS=ON, but
		# upstream expects static internal libraries and does not
		# install every internal shared library.
		-DBUILD_SHARED_LIBS=OFF
		-DLINGLONG_VERSION=${PV}
		-DLINGLONG_RELEASE=ON
		-DENABLE_CPM=OFF
		-DCPM_LOCAL_PACKAGES_ONLY=ON
		-DENABLE_TESTING=OFF
		-DENABLE_LINGLONG_INSTALLER=ON
		-DENABLE_FONT_CACHE_GENERATOR=OFF
		-DLINGLONG_EXPORT_PATH=share
		-DQT_VERSION_MAJOR=6
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install

	insinto /etc/linglong
	doins "${FILESDIR}/config.json"
	keepdir /etc/linglong/config.d

	dodoc README.md README.zh_CN.md
}

pkg_postinst() {
	elog "Linyaps has been installed. The D-Bus/systemd service"
	elog "org.deepin.linglong.PackageManager.service is enabled via"
	elog "D-Bus activation (and the upstream systemd preset)."
	elog "Run 'systemctl daemon-reload' if you want to start it manually now."
}
