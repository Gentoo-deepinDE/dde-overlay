# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="DKMS kernel module (vfs_monitor) for deepin-anything"
HOMEPAGE="https://github.com/linuxdeepin/deepin-anything"
SRC_URI="https://github.com/linuxdeepin/deepin-anything/archive/${PV}/deepin-anything-${PV}.tar.gz -> deepin-anything-${PV}.tar.gz"

S="${WORKDIR}/deepin-anything-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-kernel/dkms"
DEPEND=""

MODULE_NAME="deepin-anything"
MODULE_VER="${PV}"
SRC_DIR="/usr/src/${MODULE_NAME}-${MODULE_VER}"

src_install() {
	insinto "${SRC_DIR}"
	doins "${S}"/src/kernelmod/*.c "${S}"/src/kernelmod/*.h
	doins "${S}"/src/kernelmod/Makefile

	cat > "${T}/dkms.conf" <<-EOF || die
	PACKAGE_NAME="${MODULE_NAME}"
	PACKAGE_VERSION="${MODULE_VER}"
	MAKE[0]="make -C \${kernel_source_dir} KBUILD_EXTMOD=\${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build LLVM=1 modules"
	CLEAN="make -C \${kernel_source_dir} KBUILD_EXTMOD=\${dkms_tree}/\${PACKAGE_NAME}/\${PACKAGE_VERSION}/build LLVM=1 clean"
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
	ebegin "Registering ${MODULE_NAME} ${MODULE_VER} with DKMS"
	dkms add -m "${MODULE_NAME}" -v "${MODULE_VER}" >/dev/null 2>&1 || true
	eend 0
	dkms_build_install || true

	if modprobe -n vfs_monitor 2>/dev/null; then
		modprobe vfs_monitor 2>/dev/null || true
	fi
}

pkg_prerm() {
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
