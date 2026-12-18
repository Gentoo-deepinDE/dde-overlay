# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson xdg-utils

DESCRIPTION="Miracast / Wi-Fi Display daemon and D-Bus backend for DDE wireless casting"
HOMEPAGE="https://github.com/linuxdeepin/deepin-network-displays"
SRC_URI="https://github.com/Gentoo-deepinDE/${PN}/releases/download/${PV}/${PN}-${PV}.tar.xz -> ${P}.tar.xz"

# Shared build-ready snapshot (upstream commit ${COMMIT} with the overlay
# install-paths and NetworkManager cast patches merged):
# https://github.com/Gentoo-deepinDE/deepin-network-displays/tree/${PV}
S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/glib:2
	media-libs/gst-plugins-base
	media-libs/gst-rtsp-server
	media-libs/gstreamer
	media-libs/libpulse
	net-dns/avahi[dbus]
	net-misc/networkmanager
	sys-apps/systemd
	x11-libs/gtk+:3
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/meson
	dev-build/ninja
	dev-libs/glib:2
	sys-devel/gettext
	virtual/pkgconfig
"

src_configure() {
	local emesonargs=(
		-Dfirewalld_zone=false
	)
	meson_src_configure
}

reload_network_display_sessions() {
	[[ -z ${ROOT} || ${ROOT} == / ]] || return 0
	command -v loginctl >/dev/null 2>&1 || return 0
	command -v su >/dev/null 2>&1 || return 0
	command -v systemctl >/dev/null 2>&1 || return 0

	local done_uids=" " session session_rest props uid runtime user
	while read -r session session_rest; do
		[[ -n ${session} ]] || continue
		props=$(loginctl show-session "${session}" -p User -p Class \
			-p Type -p Active -p Remote 2>/dev/null) || continue
		uid=$(printf '%s\n' "${props}" | awk -F= '
			{ p[$1] = $2 }
			END {
				if (p["Class"] == "user" && p["Active"] == "yes" &&
				    p["Remote"] == "no" && p["Type"] ~ /^(x11|wayland)$/)
					print p["User"]
			}')
		case "${uid}" in
			""|*[!0-9]*) continue ;;
		esac
		[[ ${uid} -gt 0 ]] || continue
		[[ ${done_uids} == *" ${uid} "* ]] && continue
		runtime="/run/user/${uid}"
		[[ -S ${runtime}/bus ]] || continue
		user=$(id -nu "${uid}") || continue
		local su_env="XDG_RUNTIME_DIR='${runtime}' DBUS_SESSION_BUS_ADDRESS='unix:path=${runtime}/bus'"
		if su -s /bin/sh "${user}" -c "${su_env} systemctl --user daemon-reload" >/dev/null 2>&1; then
			su -s /bin/sh "${user}" -c "${su_env} systemctl --user try-restart dde-tray-loader.target" >/dev/null 2>&1 || true
			einfo "Reloaded user systemd and tray loader for ${user}"
		fi
		done_uids+="${uid} "
	done < <(loginctl list-sessions --no-legend --no-pager 2>/dev/null)
}

pkg_postinst() {
	xdg_desktop_database_update
	reload_network_display_sessions
	elog "deepin-network-displays provides the com.deepin.Cooperation.NetworkDisplay"
	elog "D-Bus service used by the wireless-casting quick-panel plugin. It is"
	elog "activated on demand by the session bus."
	elog "If the quick-panel item does not appear yet, run as your user:"
	elog "  systemctl --user restart dde-tray-loader.target"
	elog "  systemctl --user restart dde-shell@DDE.service"
}

pkg_postrm() {
	xdg_desktop_database_update
}
