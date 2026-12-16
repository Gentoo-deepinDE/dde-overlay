# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="GXDE AI Core - GXDE's AI backend based on Gemini CLI and Hachimi CLI"
HOMEPAGE="https://github.com/GXDE-OS/gxde-ai-core"
SRC_URI="
	https://github.com/GXDE-OS/gxde-ai-core/archive/refs/tags/1.0.3-beta2.tar.gz -> ${P}.tar.gz
	https://nodejs.org/dist/v20.19.0/node-v20.19.0-linux-x64.tar.xz -> node-v20.19.0-linux-x64.tar.xz
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-00 -> gxde-ai-npm-cache-20261216.tar.xz.part-00
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-01 -> gxde-ai-npm-cache-20261216.tar.xz.part-01
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-02 -> gxde-ai-npm-cache-20261216.tar.xz.part-02
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-03 -> gxde-ai-npm-cache-20261216.tar.xz.part-03
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-04 -> gxde-ai-npm-cache-20261216.tar.xz.part-04
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-05 -> gxde-ai-npm-cache-20261216.tar.xz.part-05
	https://github.com/Gentoo-deepinDE/dde-overlay/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-postject-20261216.tar.xz -> gxde-ai-npm-cache-postject-20261216.tar.xz
"

S="${WORKDIR}/gxde-ai-core-1.0.3-beta2"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

# Node.js SEA binaries must not be stripped.  npm ci builds from the
# checksum-pinned offline npm cache unpacked in WORKDIR.
RESTRICT="strip"

RDEPEND="
	app-crypt/libsecret
	sys-libs/glibc
"
DEPEND="${RDEPEND}"
BDEPEND="
	app-arch/xz-utils
	net-libs/nodejs
"

src_unpack() {
	unpack "${P}.tar.gz" "node-v20.19.0-linux-x64.tar.xz" || die
	LC_ALL=C cat "${DISTDIR}"/gxde-ai-npm-cache-20261216.tar.xz.part-* > "${T}/npm-cache.tar.xz" || die
	tar -xJf "${T}/npm-cache.tar.xz" -C "${WORKDIR}" || die
	tar -xJf "${DISTDIR}/gxde-ai-npm-cache-postject-20261216.tar.xz" -C "${WORKDIR}" || die
}

src_compile() {
	export PATH="${WORKDIR}/node-v20.19.0-linux-x64/bin:${PATH}"
	export HUSKY=0
	export npm_config_cache="${WORKDIR}/npm-cache"
	export npm_config_offline=true
	npm ci --no-audit --no-fund || die
	node scripts/build_binary.js --skip-install --skip-bundle || die
}

src_install() {
	local nodearch=x64
	case "${ARCH}" in
		amd64) nodearch=x64 ;;
		arm64) nodearch=arm64 ;;
	esac
	[[ -x dist/linux-${nodearch}/gxde-ai-core ]] || die "SEA binary missing"

	insinto /usr/lib/gxde-ai-core
	doins -r dist/linux-${nodearch}/.
	fperms 0755 /usr/lib/gxde-ai-core/gxde-ai-core

	newbin packaging/gxde-ai-core.sh gxde-ai-core
	dosym gxde-ai-core /usr/bin/hachimi
	dodoc LICENSE NOTICE
}
