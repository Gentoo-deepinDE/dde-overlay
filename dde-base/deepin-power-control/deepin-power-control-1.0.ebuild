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
# This stand-in picks the first backend that answers:
#
#   1. org.freedesktop.UPower.PowerProfiles (system bus)
#      - power-profiles-daemon
#      - TLP's tlp-pd daemon / tlpctl client (TLP >= 1.9)
#      - tuned's tuned-ppd (tuned >= 2.23)
#   2. /sys/firmware/acpi/platform_profile (covers boreas and friends)
#
# Optional backends are not hard-wired: install whichever power tool fits.

RDEPEND="dev-libs/glib:2" # gdbus

src_install() {
	exeinto /usr/sbin
	doexe "${FILESDIR}"/deepin-power-control
}
