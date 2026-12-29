# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="Deepin seat management daemon and libseat fork"
HOMEPAGE="https://github.com/linuxdeepin/dde-seatd"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/0.9.3-3/${PN}-0.9.3-3.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-0.9.3-3"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Fedora DDE 0.9.3-7: keep each grouped VT's tty fd open for the
# lifetime of the VT, otherwise logind treats the VT as free and
# autovt@ttyN (kmsconvt) resets KDSKBMODE and VT-switch keys.
PATCHES=(
	"${FILESDIR}/01-hold-group-vt-fd.patch"
	"${FILESDIR}/02-systemd-runtime-writable.patch"
)

RDEPEND="sys-apps/systemd"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/meson
	dev-build/ninja
	app-text/scdoc
	virtual/pkgconfig
"

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local emesonargs=(
		-Dlibseat-seatd=enabled
		-Dlibseat-logind=systemd
		-Dman-pages=disabled
	)
	meson_src_configure
}
