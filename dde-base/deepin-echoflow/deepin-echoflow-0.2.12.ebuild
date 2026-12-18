# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop xdg-utils

CRISPASR_COMMIT="5d7d8dd00c533213376fa7f910852ffc48762393"
GGML_COMMIT="c36dab89b662838f0f5d4826c399198c0b90bbfc"

DESCRIPTION="EchoFlow offline voice input method for Fcitx5"
HOMEPAGE="https://github.com/linuxdeepin/deepin-echoflow"
SRC_URI="
	https://github.com/linuxdeepin/${PN}/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/hualet/CrispASR/archive/${CRISPASR_COMMIT}.tar.gz
		-> CrispASR-${CRISPASR_COMMIT}.tar.gz
	https://github.com/CrispStrobe/ggml/archive/${GGML_COMMIT}.tar.gz
		-> ggml-${GGML_COMMIT}.tar.gz
"

S="${WORKDIR}/deepin-echoflow-${PV}"

LICENSE="GPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"

# EchoFlow records through pw-record, which Gentoo ships only with USE=extra.
RDEPEND="
	app-i18n/fcitx
	dev-qt/qtbase:6[dbus,gui,network,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	media-libs/libpulse
	media-video/pipewire[extra]
	sci-libs/openblas
	x11-libs/libxcb
	dde-base/dtkcore
	dde-base/dtkgui
	dde-base/dtkwidget
"
DEPEND="${RDEPEND}
	x11-base/xorg-proto
"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-qt/qttools:6[linguist]
	dev-util/wayland-scanner
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-fcitx5-cxx20.patch"
	"${FILESDIR}/${P}-systemd-workingdir.patch"
	# Treeland/Wayland capsule window policy: regular toplevel + DDE shell
	# surface role/position hint so recording UI is visible and cannot steal focus.
	"${FILESDIR}/${P}-wayland-capsule-display.patch"
)

src_unpack() {
	default
	rm -rf "${S}/third_party/crispasr" || die
	mv "${WORKDIR}/CrispASR-${CRISPASR_COMMIT}" "${S}/third_party/crispasr" || die
	rm -rf "${S}/third_party/crispasr/ggml" || die
	mv "${WORKDIR}/ggml-${GGML_COMMIT}" "${S}/third_party/crispasr/ggml" || die
}

src_configure() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	local mycmakeargs=(
		-DCMAKE_BUILD_TYPE=RelWithDebInfo
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)"
		-DECHOFLOW_BUILD_TESTS=OFF
		-DECHOFLOW_CPU_TARGET=native
	)
	cmake_src_configure
}

# Enable and start EchoFlow for every active local graphical login, and reload
# its Fcitx5 addon, so a fresh emerge just works for the logged-in desktop user.
enable_echoflow_sessions() {
	[[ -z ${ROOT} || ${ROOT} == / ]] || return 0
	command -v loginctl >/dev/null 2>&1 || return 0
	command -v su >/dev/null 2>&1 || return 0
	command -v systemctl >/dev/null 2>&1 || return 0

	local done_uids=" " session session_rest props uid gid runtime home user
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
		gid=$(id -g -- "${uid}") || continue
		home=$(getent passwd "${uid}" | cut -d: -f6) || continue
		[[ -n ${home} ]] || continue

		install -d -o "${uid}" -g "${gid}" "${home}/.local/share/echoflow" || true

		user=$(id -nu "${uid}") || continue
		local su_env="XDG_RUNTIME_DIR='${runtime}' DBUS_SESSION_BUS_ADDRESS='unix:path=${runtime}/bus'"
		if su -s /bin/sh "${user}" -c "${su_env} systemctl --user daemon-reload" >/dev/null 2>&1; then
			if su -s /bin/sh "${user}" -c "${su_env} systemctl --user enable echoflow.service echoflow-ui.service" >/dev/null 2>&1; then
				if su -s /bin/sh "${user}" -c "${su_env} systemctl --user restart echoflow.service echoflow-ui.service" >/dev/null 2>&1; then
					einfo "Started EchoFlow services for user ${user}"
				else
					ewarn "Could not start EchoFlow services for user ${user}; they will start at next login."
				fi
			else
				ewarn "Could not enable EchoFlow services for user ${user}."
			fi
		fi

		if su -s /bin/sh "${user}" -c "${su_env} fcitx5-remote -r" >/dev/null 2>&1; then
			einfo "Reloaded Fcitx5 for user ${user}"
		fi

		done_uids+="${uid} "
	done < <(loginctl list-sessions --no-legend --no-pager 2>/dev/null)
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
	enable_echoflow_sessions
	elog "EchoFlow installs a Fcitx5 addon and per-user systemd services."
	elog "The installer tries to enable and start them for active local graphical"
	elog "sessions automatically. For a session that was not active, run:"
	elog "  systemctl --user daemon-reload"
	elog "  systemctl --user enable --now echoflow.service echoflow-ui.service"
	elog "  fcitx5 -rd"
	elog "Speech models are downloaded from the EchoFlow settings window."
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
