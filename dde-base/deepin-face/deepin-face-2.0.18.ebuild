# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit qmake-utils tmpfiles

DESCRIPTION="Face recognition service for Deepin authentication"
HOMEPAGE="https://github.com/linuxdeepin/deepin-face"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	acct-group/deepin-daemon
	acct-user/deepin-daemon
	dev-qt/qtbase:6[concurrent,dbus,gui]
	dev-qt/qtmultimedia:6
	sys-apps/dbus
	sys-apps/systemd
	uos-dde/dde-api
	uos-dde/dtkcore
	uos-dde/dtklog
	uos-dde/seetaface-anti-spoofing-x
	uos-dde/seetaface-authorize
	uos-dde/seetaface-boxes
	uos-dde/seetaface-common
	uos-dde/seetaface-landmarker
	uos-dde/seetaface-models
	uos-dde/seetaface-open-role-zoo
	uos-dde/seetaface-pose-estimation
	uos-dde/seetaface-quality-assessor
	uos-dde/seetaface-recognizer
	uos-dde/seetaface-tennis
	uos-dde/seetaface-tracker
"
DEPEND="${RDEPEND}"
BDEPEND="
	virtual/pkgconfig
"

src_prepare() {
	default

	# Upstream hard-codes a Debian C++ header path, the Debian libdir and
	# the debug SeetaFace anti-spoofing library name.
	sed -i \
		-e '/^INCLUDEPATH += \/usr\/include\/c++\/8$/d' \
		-e 's/-lSeetaFaceAntiSpoofingX600d/-lSeetaFaceAntiSpoofingX600/' \
		-e "s|-L/usr/lib/auto|-L/usr/$(get_libdir)|" \
		deepin-face.pro || die

	# Upstream installs the unit into /lib/systemd/system.
	sed -i 's|systemd.path = /lib/systemd/system/|systemd.path = /usr/lib/systemd/system/|' \
		deepin-face.pro || die
}

src_configure() {
	eqmake6 deepin-face.pro PREFIX="${EPREFIX}/usr"
}

src_install() {
	emake INSTALL_ROOT="${D}" install

	insinto /usr/lib/tmpfiles.d
	newins debian/tmpfiles deepin-face.conf
}

pkg_postinst() {
	tmpfiles_process deepin-face.conf
}
