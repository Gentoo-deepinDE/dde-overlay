# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo

DESCRIPTION="C ABI wrapper around rofd (OFD reader) for Deepin Reader"
HOMEPAGE="https://github.com/linuxdeepin/rofd"
COMMIT="526fc27bf0b07afd4377f2cca6ffe1be2453a76c"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/archive/${COMMIT}.tar.gz -> ${PN}-${COMMIT}.tar.gz"

S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="Apache-2.0 MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="media-libs/jbig2dec"
DEPEND="${RDEPEND}"
# The snapshot carries a vendored crates tree so the build is offline.
BDEPEND="
	dev-lang/rust-bin
	virtual/pkgconfig
"

src_compile() {
	export CARGO_HOME="${T}/cargo-home"
	cargo build --release --offline --locked -p rofd-ffi || die
}

src_install() {
	local libdir="/usr/$(get_libdir)"
	insinto "${libdir}"
	newins target/release/librofd_ffi.so librofd_ffi.so.0.4.0
	dosym librofd_ffi.so.0.4.0 "${libdir}/librofd_ffi.so.0"
	dosym librofd_ffi.so.0.4.0 "${libdir}/librofd_ffi.so"

	insinto /usr/include
	doins crates/rofd-ffi/include/rofd.h
}
