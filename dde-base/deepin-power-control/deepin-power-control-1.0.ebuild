# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Multi-backend power mode control for the DDE power service"
HOMEPAGE="https://github.com/Gentoo-deepinDE/dde-overlay"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-3.0-or-later"
SLOT="0"
KEYWORDS="~amd64"

# dde-services' plugin-power-system execs /usr/sbin/deepin-power-control to
# apply power modes; upstream ships that tool in a package we do not have.
# This stand-in speaks to the first backend that answers:
#
#   1. org.freedesktop.UPower.PowerProfiles (system bus)
#   2. /sys/firmware/acpi/platform_profile (covers boreas and friends)
#
# No USE default: the first install stops in dependency resolution and asks
# the user to pick exactly one backend (REQUIRED_USE). pkg_pretend prints the
# recommendation, and pkg_postinst maps the choice to systemctl lines.
#
#   tlp   - TLP with tlp-pd (daemon) and tlpctl (client), TLP >= 1.9
#           RECOMMENDED for Deepin desktops: the Deepin/UOS power service is
#           built around TLP (it still ships TlpMode/SetTlpMode for it).
#   ppd   - power-profiles-daemon
#   tuned - tuned with the tuned-ppd compatibility daemon
#   sysfs - pull nothing; modes go through the platform_profile sysfs only.
#           For systems that already run their own power tool (boreas, an
#           out-of-tree tlp, ...) - zero interference.

IUSE="ppd tlp tuned sysfs"

REQUIRED_USE="^^ ( ppd tlp tuned sysfs )"

RDEPEND="
	dev-libs/glib:2
	ppd? ( sys-power/power-profiles-daemon )
	tlp? ( sys-power/tlp[ppd] )
	tuned? ( sys-apps/tuned[ppd] )
"

src_install() {
	exeinto /usr/sbin
	doexe "${FILESDIR}"/deepin-power-control
}

pkg_pretend() {
	local tool=""
	if has_version "sys-power/tlp"; then
		tool="sys-power/tlp (tlp-pd/tlpctl)"
	elif has_version "sys-power/power-profiles-daemon"; then
		tool="sys-power/power-profiles-daemon"
	elif has_version "sys-apps/tuned"; then
		tool="sys-apps/tuned (tuned-ppd)"
	fi
	if [[ -n ${tool} ]]; then
		einfo "Existing power tool detected: ${tool}"
		einfo "deepin-power-control talks to it over D-Bus automatically at runtime,"
		einfo "so the backend selection is skipped for you - no duplicate daemon"
		einfo "gets pulled. Only keep one of the daemons running at a time."
	fi
	einfo "deepin-power-control needs exactly one backend USE flag:"
	einfo
	einfo "  tlp    RECOMMENDED - TLP with tlp-pd (daemon) and tlpctl (client);"
	einfo "         the Deepin/UOS power service is built around TLP"
	einfo "  ppd    power-profiles-daemon"
	einfo "  tuned  tuned with tuned-ppd"
	einfo "  sysfs  pull nothing; apply through platform_profile only - pick"
	einfo "         this for third-party or self-managed power setups (boreas,"
	einfo "         out-of-tree tlp, ...)"
	einfo
	einfo "Set it in package.use, e.g."
	einfo "  echo 'dde-base/deepin-power-control tlp' >> /etc/portage/package.use/dde-power"
}

pkg_postinst() {
	elog "deepin-power-control picks the backend that owns"
	elog "org.freedesktop.UPower.PowerProfiles at call time."
	if use ppd; then
		elog
		elog "power-profiles-daemon selected; enable it with:"
		elog "  systemctl enable --now power-profiles-daemon.service"
		elog "Without it the tool falls back to the platform_profile sysfs."
	elif use tlp; then
		elog
		elog "TLP (tlp-pd + tlpctl) selected; enable the daemons with:"
		elog "  systemctl enable --now tlp.service tlp-pd.service"
		elog "tlp-pd and tuned-ppd/power-profiles-daemon must not run together."
	elif use tuned; then
		elog
		elog "tuned (tuned-ppd) selected; enable the daemons with:"
		elog "  systemctl enable --now tuned.service tuned-ppd.service"
		elog "tuned-ppd and tlp-pd/power-profiles-daemon must not run together."
	else
		elog
		elog "sysfs mode: no power tool is pulled in; modes are applied through"
		elog "/sys/firmware/acpi/platform_profile only. Switch later with:"
		elog "  USE=\"-sysfs ppd\" emerge dde-base/deepin-power-control (etc.)"
	fi
	elog "boreas users: boreas masks the D-Bus name; the tool then applies"
	elog "modes through /sys/firmware/acpi/platform_profile."
}
