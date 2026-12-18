# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg-utils

DESCRIPTION="Linyaps Store Community Edition (Flutter desktop application store)"
HOMEPAGE="https://github.com/HanHan666666/flutter-linglong-store"

# Upstream GitHub release source archive (includes pre-rendered packaging-dist)
# plus the offline Dart pub cache attached to this overlay's distfiles release.
SRC_URI="
	https://github.com/HanHan666666/flutter-linglong-store/releases/download/v${PV}/linglong-store-${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-18/linglong-store-pub-cache-${PV}.tar.gz
		-> linglong-store-pub-cache-${PV}.tar.gz
"

S="${WORKDIR}/linglong-store-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-containers/linyaps
	dev-libs/glib:2
	dev-util/desktop-file-utils
	sys-auth/polkit
	x11-libs/gtk+:3
	x11-misc/xdg-utils
	x11-themes/hicolor-icon-theme
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-lang/flutter-bin
	virtual/pkgconfig
"

src_unpack() {
	default
	mkdir -p "${WORKDIR}/pub-cache" || die
	tar -xzf "${DISTDIR}/linglong-store-pub-cache-${PV}.tar.gz" \
		-C "${WORKDIR}/pub-cache" || die
}

src_compile() {
	export HOME="${T}/home"
	mkdir -p "${HOME}" || die
	# Offline pub cache from SRC_URI; the stamp inside matches
	# dev-lang/flutter-bin-3.50.3-r1 so the launcher does not try to sync the
	# read-only SDK pub cache.
	export PUB_CACHE="${WORKDIR}/pub-cache"
	export FLUTTER_CACHE_DIR="${T}/flutter-cache"
	export FLUTTER_SUPPRESS_ANALYTICS=true
	export CI=true

	flutter --disable-analytics || die
	flutter config --enable-linux-desktop || die
	flutter pub get --offline || die
	flutter build linux --release --no-pub \
		--obfuscate \
		--split-debug-info="${T}/symbols" || die
}

src_install() {
	local bundle="build/linux/x64/release/bundle"

	dodir /opt/linglong-store
	cp -a "${bundle}/." "${ED}/opt/linglong-store/" || die
	fperms 0755 /opt/linglong-store/linglong_store \
		/opt/linglong-store/libexec/linglong_store_helper

	cat > "${T}/linglong-store" <<-EOF || die
		#!/bin/sh
		exec /opt/linglong-store/linglong_store "\$@"
	EOF
	dobin "${T}/linglong-store"

	insinto /usr/share/applications
	doins packaging-dist/com.dongpl.linglong-store.v2.desktop
	doins packaging-dist/compat/linglong-store.desktop

	insinto /usr/share/icons/hicolor/256x256/apps
	newins packaging-dist/icons/linglong-store-256.png linglong-store.png

	insinto /usr/share/metainfo
	doins packaging-dist/metainfo/linglong-store.appdata.xml

	dodoc README.md
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
