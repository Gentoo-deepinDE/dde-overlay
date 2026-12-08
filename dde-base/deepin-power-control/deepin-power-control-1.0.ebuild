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
# A full backend tool is pulled in via USE; exactly one, because ppd, tlp-pd
# and tuned-ppd all claim the same D-Bus name:
#   tlp   - TLP with tlp-pd (daemon) and tlpctl (client), TLP >= 1.9
#   ppd   - power-profiles-daemon
#   tuned - tuned with the tuned-ppd compatibility daemon
#   sysfs - no tool pulled in; the tool applies modes through the
#           platform_profile sysfs only (boreas users, or systems that
#           manage their power tool outside portage)
# tlp is the default: the Deepin/UOS stack is built around TLP (the power
# service still ships TlpMode/SetTlpMode for it).

IUSE="ppd +tlp tuned sysfs"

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
