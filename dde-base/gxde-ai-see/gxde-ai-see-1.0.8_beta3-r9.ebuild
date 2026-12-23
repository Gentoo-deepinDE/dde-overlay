# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="GXDE AI See - 小埃同学, ported from GXTK7 to DTK 6"
HOMEPAGE="https://github.com/Gentoo-deepinDE/gxde-ai-see"
# Tagged DTK 6 port of GXDE-OS/gxde-ai-see v1.0.8-beta3.
# The npm and Gradle caches are checksum-pinned build inputs hosted on the
# gxde-ai-see release so the ebuild builds with no network access.
SRC_URI="
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/1.0.8-beta3-dtk6-r4/gxde-ai-see-1.0.8_beta3-r8.tar.gz -> gxde-ai-see-1.0.8_beta3-r8.tar.gz
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-00 -> gxde-ai-npm-cache-20261216.tar.xz.part-00
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-01 -> gxde-ai-npm-cache-20261216.tar.xz.part-01
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-02 -> gxde-ai-npm-cache-20261216.tar.xz.part-02
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-03 -> gxde-ai-npm-cache-20261216.tar.xz.part-03
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-04 -> gxde-ai-npm-cache-20261216.tar.xz.part-04
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-20261216.tar.xz.part-05 -> gxde-ai-npm-cache-20261216.tar.xz.part-05
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-00 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-00
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-01 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-01
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-02 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-02
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-03 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-03
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-04 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-04
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-05 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-05
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-06 -> gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-06
	https://github.com/Gentoo-deepinDE/gxde-ai-see/releases/download/distfiles-2026-12-16/gxde-ai-npm-cache-postject-20261216.tar.xz -> gxde-ai-npm-cache-postject-20261216.tar.xz
"

S="${WORKDIR}/gxde-ai-see-1.0.8-beta3-dtk6-r4"

src_unpack() {
	unpack "gxde-ai-see-1.0.8_beta3-r8.tar.gz" || die
	LC_ALL=C cat "${DISTDIR}"/gxde-ai-npm-cache-20261216.tar.xz.part-* > "${T}/npm-cache.tar.xz" || die
	tar -xJf "${T}/npm-cache.tar.xz" -C "${WORKDIR}" || die
	tar -xJf "${DISTDIR}/gxde-ai-npm-cache-postject-20261216.tar.xz" -C "${WORKDIR}" || die
	LC_ALL=C cat "${DISTDIR}"/gxde-ai-see-gradle-cache-1.0.8-beta3-dtk6.tar.xz.part-* > "${T}/gradle-cache.tar.xz" || die
	tar -xJf "${T}/gradle-cache.tar.xz" -C "${WORKDIR}" || die
}

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# The memory manager is packaged in runtime mode with OpenJDK 21 (no GraalVM
# download) and builds from the prepopulated offline Gradle cache.  The WebUI
# is built from the prepopulated offline npm cache.  The downloaded SEA/runtime
# binaries are not stripped.
RESTRICT="strip"

RDEPEND="
	dev-libs/icu:=
	dev-libs/wayland
	dev-qt/qtbase:6[concurrent,dbus,gui,network,opengl,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	dev-qt/qtwayland:6
	dev-qt/qtwebchannel:6[qml]
	dev-qt/qtwebengine:6[qml]
	kde-plasma/layer-shell-qt
	x11-libs/libxcb
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
	dde-base/dtkdeclarative
	dde-base/gxde-ai-core
	dde-base/gxde-k9
"
DEPEND="${RDEPEND}"
BDEPEND="
	app-arch/xz-utils
	app-misc/ca-certificates
	dev-build/cmake
	dev-build/ninja
	dev-java/openjdk-bin:21
	dev-lang/python:3.14
	sys-libs/zlib
	dev-util/wayland-scanner
	net-libs/nodejs[npm]
	sys-devel/gcc
	virtual/pkgconfig
"

# The 1.0.8-beta3-dtk6-r4 snapshot gives the AI See application its
# character-in-box logo and the 传送门 entry a dedicated portrait icon; the
# Gradle test skip, X11 portal fixes, X11/Wayland blur guard and larger
# window-grid patches remain merged.  r9 fixes the settings dialog layout and
# opaque background under Treeland with portal blur disabled.
src_prepare() {
	eapply "${FILESDIR}/05-settings-dialog-layout.patch"
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	# Build the WebUI and Java memory manager fully offline from the
	# checksum-pinned caches unpacked in WORKDIR.
	export npm_config_cache="${WORKDIR}/npm-cache"
	export npm_config_offline=true
	export GRADLE_USER_HOME="${WORKDIR}/gradle-cache"
	export GXDE_MEMORY_GRADLE_OFFLINE=1
	# Package the Java memory manager with a private runtime built from the
	# patched system OpenJDK 21 instead of fetching GraalVM for Native Image.
	export GXDE_MEMORY_JAVA_HOME="${EPREFIX}/opt/openjdk-bin-21"
	[[ -x ${GXDE_MEMORY_JAVA_HOME}/bin/jlink ]] || die "OpenJDK 21 (dev-java/openjdk-bin:21) not found"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib
		-DGXDE_MEMORY_BUILD_MODE=runtime
	)
	cmake_src_configure
}
