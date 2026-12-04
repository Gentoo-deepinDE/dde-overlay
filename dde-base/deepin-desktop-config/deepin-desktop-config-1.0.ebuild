# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Default Deepin/GTK/portal/session settings used by this overlay"
HOMEPAGE="https://github.com/linuxdeepin/"
SRC_URI=""

S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dde-base/dde-session
	dde-base/deepin-desktop-theme
	dde-base/deepin-gtk-theme
	dde-base/xdg-desktop-portal-dde
	sys-apps/xdg-desktop-portal
"

src_install() {
	# New users get the same GTK defaults as the working session.
	insinto /etc/skel/.config/gtk-3.0
	newins "${FILESDIR}/gtk-3.0-settings.ini" settings.ini

	# GTK2 applications.
	insinto /etc/gtk-2.0
	newins "${FILESDIR}/gtk-2.0-gtkrc" gtkrc

	# Prefer the DDE portal backend, with GTK as fallback for interfaces
	# that the DDE backend does not implement.
	insinto /etc/xdg-desktop-portal
	doins "${FILESDIR}/portals.conf"

	# dde-lock is a foreground daemon; make it Type=simple so it does not
	# block graphical-session.target and, through it, xdg-desktop-portal.
	insinto /usr/lib/systemd/user/dde-lock.service.d
	doins "${FILESDIR}/10-type-simple.conf"

	# Default Xft resources matching the current 1.5x / 144 DPI session.
	insinto /etc/X11/Xresources
	doins "${FILESDIR}/90-deepin-xft"

	# Make the DTK platform theme available to all user sessions.
	insinto /etc/environment.d
	doins "${FILESDIR}/90-deepin-qt.conf"
}

pkg_postinst() {
	# /etc/gtk-3.0/settings.ini belongs to x11-libs/gtk+; update the values
	# in place rather than shipping a colliding file.  Keep user overrides in
	# ~/.config/gtk-3.0/settings.ini untouched.
	local f=/etc/gtk-3.0/settings.ini
	if [[ -f ${f} ]]; then
		sed -i -E \
			-e 's/^gtk-theme-name[[:space:]]*=.*/gtk-theme-name=deepin-dark/' \
			-e 's/^gtk-icon-theme-name[[:space:]]*=.*/gtk-icon-theme-name=macaron/' \
			-e 's/^gtk-cursor-theme-name[[:space:]]*=.*/gtk-cursor-theme-name=macaron/' \
			"${f}"
		grep -q '^gtk-im-module' "${f}" || echo 'gtk-im-module=fcitx' >> "${f}"
	fi

	elog "Installed Deepin GTK/portal/session defaults."
	elog "For the current session, run:"
	elog "    systemctl --user daemon-reload"
	elog "    systemctl --user restart dde-lock.service"
	elog "    systemctl --user restart xdg-desktop-portal.service"
	elog "New logins pick these settings up automatically."
}
