# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="GXDE K9 user-space script watchdog and timer runner"
HOMEPAGE="https://github.com/GXDE-OS/gxde-k9"
SRC_URI="https://github.com/GXDE-OS/gxde-k9/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/gxde-k9-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip"

RDEPEND="
	app-shells/bash
	sys-apps/coreutils
	sys-process/procps
"

src_install() {
	dobin src/usr/bin/gxde-k9 src/usr/bin/gxde-k9-chocker
	insinto /usr/share/gxde-k9
	doins -r src/usr/share/gxde-k9/.
	insinto /usr/share/bash-completion/completions
	doins src/usr/share/bash-completion/completions/gxde-k9 \
		src/usr/share/bash-completion/completions/gxde-k9-chocker
	insinto /etc/xdg/autostart
	doins src/etc/xdg/autostart/gxde-k9.desktop
	dodoc README.md LICENSE
}
