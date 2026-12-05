# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Deepin file index backend and vfs_monitor DKMS kernel module"
HOMEPAGE="https://github.com/linuxdeepin/deepin-anything"
SRC_URI="https://github.com/linuxdeepin/deepin-anything/archive/${PV}/deepin-anything-${PV}.tar.gz -> deepin-anything-${PV}.tar.gz"

S="${WORKDIR}/deepin-anything-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-cpp/lucene++
	dev-libs/glib:2
	dev-libs/libnl:3
	dev-libs/libpcre2:=
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets,xml]
	kde-frameworks/kidletime:6
	sys-apps/systemd
	sys-apps/util-linux
	sys-kernel/dkms
	dde-base/docparser
	dde-base/dtkcore
	dde-base/util-dfm
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	virtual/pkgconfig
"

MODULE_NAME="deepin-anything"
MODULE_VER="${PV}"
SRC_DIR="/usr/src/${MODULE_NAME}-${MODULE_VER}"

src_prepare() {
	# The kernel module is installed separately below (DKMS sources).
	sed -i '/add_subdirectory("kernelmod")/d' src/CMakeLists.txt || die
	# dtk6ocr is not available in this tree; skip the OCR extractor plugin.
	sed -i '/add_subdirectory(ocr-extractor)/d' src/extractor/plugins/CMakeLists.txt || die
	# Gentoo's lucene++ 3.0.9 predates NGramTokenizer; use the contrib
	# CJKTokenizer (overlapping bigrams for CJK, lowercased Latin) instead.
	local f=src/index/profile/lowercasengramanalyzer.cpp
	sed -i 's#<lucene++/NGramTokenizer.h>#<lucene++/CJKTokenizer.h>#' "${f}" || die
	sed -i 's#Lucene::newLucene<Lucene::NGramTokenizer>(reader, minGram, maxGram)#Lucene::newLucene<Lucene::CJKTokenizer>(reader)#' "${f}" || die
	sed -i 's#Lucene::newLucene<Lucene::NGramTokenizer>(reader, m_minGram, m_maxGram)#Lucene::newLucene<Lucene::CJKTokenizer>(reader)#' "${f}" || die
	sed -i 's#Lucene::NGramTokenizerPtr source;#Lucene::TokenizerPtr source;#' "${f}" || die
	cmake_src_prepare
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR=lib64
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install

	insinto "${SRC_DIR}"
	doins "${S}"/src/kernelmod/*.c "${S}"/src/kernelmod/*.h
	doins "${S}"/src/kernelmod/Makefile

	exeinto "${SRC_DIR}"
	doexe "${FILESDIR}/dkms-make.sh"

	cat > "${T}/dkms.conf" <<-EOF || die
	PACKAGE_NAME="${MODULE_NAME}"
	PACKAGE_VERSION="${MODULE_VER}"
	MAKE[0]="\${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build/dkms-make.sh build \${kernel_source_dir} \${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build"
	CLEAN="\${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build/dkms-make.sh clean \${kernel_source_dir} \${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build"
	DEST_MODULE_LOCATION[0]="/updates/"
	BUILT_MODULE_NAME[0]="vfs_monitor"
	AUTOINSTALL="yes"
	EOF
	insinto "${SRC_DIR}"
	doins "${T}/dkms.conf"

	insinto /usr/lib/modules-load.d
	doins "${S}"/src/kernelmod/anything.conf
}

dkms_build_install() {
	local kv
	for kv in /lib/modules/*; do
		[[ -d ${kv} ]] || continue
		kv=${kv##*/}
		[[ -e /lib/modules/${kv}/build ]] || continue
		ebegin "Building ${MODULE_NAME} ${MODULE_VER} for kernel ${kv}"
		dkms build -m "${MODULE_NAME}" -v "${MODULE_VER}" -k "${kv}" >/dev/null 2>&1
		local rc=$?
		eend ${rc} || ewarn "Kernel module failed to build for ${kv}; check /var/lib/dkms/${MODULE_NAME}/${MODULE_VER}/build/make.log"
		if [[ ${rc} -eq 0 ]]; then
			ebegin "Installing ${MODULE_NAME} ${MODULE_VER} for kernel ${kv}"
			dkms install -m "${MODULE_NAME}" -v "${MODULE_VER}" -k "${kv}" --force >/dev/null 2>&1
			eend $? || ewarn "dkms install failed for ${kv}"
		fi
	done
}

pkg_postinst() {
	# Gentoo exports ARCH=amd64; the kernel build expects ARCH unset or x86.
	unset ARCH
	ebegin "Registering ${MODULE_NAME} ${MODULE_VER} with DKMS"
	dkms add -m "${MODULE_NAME}" -v "${MODULE_VER}" >/dev/null 2>&1 || true
	eend 0
	dkms_build_install || true

	if modprobe -n vfs_monitor 2>/dev/null; then
		modprobe vfs_monitor 2>/dev/null || true
	fi

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "The deepin-anything-server daemon indexes file changes reported by"
		elog "the vfs_monitor kernel module. Enable it with:"
		elog "    systemctl enable --now deepin-anything-server.service"
	fi
	return 0
}

pkg_prerm() {
	unset ARCH
	if [[ ${ROOT} == / ]]; then
		modprobe -r vfs_monitor 2>/dev/null || true
	fi
	local kv
	for kv in /lib/modules/*; do
		[[ -d ${kv} ]] || continue
		kv=${kv##*/}
		dkms remove -m "${MODULE_NAME}" -v "${MODULE_VER}" -k "${kv}" --all >/dev/null 2>&1 || true
	done
	dkms remove -m "${MODULE_NAME}" -v "${MODULE_VER}" --all >/dev/null 2>&1 || true
}
