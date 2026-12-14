# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

_GOMODULE_GOPROXY_BASEURI="https://proxy.golang.org"

inherit go-module gnome2-utils toolchain-funcs

EGO_SUM=(
	"github.com/alecthomas/template v0.0.0-20190718012654-fb15b899a751/go.mod"
	"github.com/alecthomas/units v0.0.0-20211218093645-b94a6e3cc137/go.mod"
	"github.com/davecgh/go-spew v1.1.0/go.mod"
	"github.com/davecgh/go-spew v1.1.1"
	"github.com/davecgh/go-spew v1.1.1/go.mod"
	"github.com/fsnotify/fsnotify v1.5.4/go.mod"
	"github.com/fsnotify/fsnotify v1.6.0"
	"github.com/fsnotify/fsnotify v1.6.0/go.mod"
	"github.com/godbus/dbus/v5 v5.1.0"
	"github.com/godbus/dbus/v5 v5.1.0/go.mod"
	"github.com/google/go-cmp v0.5.6/go.mod"
	"github.com/gopherjs/gopherjs v0.0.0-20181017120253-0766667cb4d1/go.mod"
	"github.com/jtolds/gls v4.20.0+incompatible/go.mod"
	"github.com/kr/pretty v0.2.1"
	"github.com/kr/pretty v0.2.1/go.mod"
	"github.com/kr/pty v1.1.1/go.mod"
	"github.com/kr/text v0.1.0"
	"github.com/kr/text v0.1.0/go.mod"
	"github.com/linuxdeepin/dde-api v0.0.0-20241128100002-d1fb4aa471f5"
	"github.com/linuxdeepin/dde-api v0.0.0-20241128100002-d1fb4aa471f5/go.mod"
	"github.com/linuxdeepin/go-dbus-factory v0.0.0-20241205055755-b43db97ea584"
	"github.com/linuxdeepin/go-dbus-factory v0.0.0-20241205055755-b43db97ea584/go.mod"
	"github.com/linuxdeepin/go-gir v0.0.0-20230331033513-a8d7a9e89f9b/go.mod"
	"github.com/linuxdeepin/go-gir v0.0.0-20230413065249-b60cd1aca477"
	"github.com/linuxdeepin/go-gir v0.0.0-20230413065249-b60cd1aca477/go.mod"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20220830090948-78fe92b727bb/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20230131052004-7503e2337ee1"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20230131052004-7503e2337ee1/go.mod"
	"github.com/mozillazg/go-pinyin v0.19.0/go.mod"
	"github.com/pkg/errors v0.9.1/go.mod"
	"github.com/pmezard/go-difflib v1.0.0"
	"github.com/pmezard/go-difflib v1.0.0/go.mod"
	"github.com/smartystreets/assertions v1.2.0/go.mod"
	"github.com/smartystreets/goconvey v1.7.2/go.mod"
	"github.com/stretchr/objx v0.1.0/go.mod"
	"github.com/stretchr/objx v0.4.0/go.mod"
	"github.com/stretchr/objx v0.5.0"
	"github.com/stretchr/objx v0.5.0/go.mod"
	"github.com/stretchr/testify v1.4.0/go.mod"
	"github.com/stretchr/testify v1.6.1/go.mod"
	"github.com/stretchr/testify v1.7.1/go.mod"
	"github.com/stretchr/testify v1.8.0/go.mod"
	"github.com/stretchr/testify v1.8.2"
	"github.com/stretchr/testify v1.8.2/go.mod"
	"github.com/youpy/go-riff v0.1.0/go.mod"
	"github.com/youpy/go-wav v0.3.2/go.mod"
	"github.com/zaf/g711 v0.0.0-20190814101024-76a4a538f52b/go.mod"
	"golang.org/x/crypto v0.0.0-20190308221718-c2843e01d9a2/go.mod"
	"golang.org/x/image v0.0.0-20220902085622-e7cb96979f69/go.mod"
	"golang.org/x/net v0.0.0-20190311183353-d8887717615a/go.mod"
	"golang.org/x/sys v0.0.0-20190215142949-d0b11bdaac8a/go.mod"
	"golang.org/x/sys v0.0.0-20220412211240-33da011f77ad/go.mod"
	"golang.org/x/sys v0.0.0-20220908164124-27713097b956/go.mod"
	"golang.org/x/sys v0.5.0"
	"golang.org/x/sys v0.5.0/go.mod"
	"golang.org/x/text v0.3.0/go.mod"
	"golang.org/x/text v0.3.7/go.mod"
	"golang.org/x/tools v0.0.0-20180917221912-90fa682c2a6e/go.mod"
	"golang.org/x/tools v0.0.0-20190328211700-ab21143f2384/go.mod"
	"golang.org/x/xerrors v0.0.0-20191204190536-9bdfabe68543/go.mod"
	"golang.org/x/xerrors v0.0.0-20220907171357-04be3eba64a2"
	"golang.org/x/xerrors v0.0.0-20220907171357-04be3eba64a2/go.mod"
	"gopkg.in/alecthomas/kingpin.v2 v2.2.6/go.mod"
	"gopkg.in/check.v1 v0.0.0-20161208181325-20d25e280405/go.mod"
	"gopkg.in/check.v1 v1.0.0-20201130134442-10cb98267c6c"
	"gopkg.in/check.v1 v1.0.0-20201130134442-10cb98267c6c/go.mod"
	"gopkg.in/yaml.v2 v2.2.2/go.mod"
	"gopkg.in/yaml.v3 v3.0.0-20200313102051-9f266ea9e77c/go.mod"
	"gopkg.in/yaml.v3 v3.0.1"
	"gopkg.in/yaml.v3 v3.0.1/go.mod"
	"gotest.tools v2.2.0+incompatible/go.mod"
)
go-module_set_globals

DESCRIPTION="Deepin X11 session starter"
HOMEPAGE="https://github.com/linuxdeepin/startdde"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz
	${EGO_SUM_SRC_URI}"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-admin/sudo
	dev-libs/glib:2
	sys-apps/dbus
	dde-base/dde-api
	dde-base/dde-daemon
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXfixes
	x11-libs/libXi
"
DEPEND="${RDEPEND}"
BDEPEND="
	app-misc/jq
	sys-devel/gettext
"

src_compile() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	rm -rf "${GOCACHE}" || die
	# GCC 16 defaults to C23; go-gir's generated prototypes use old-style
	# empty parameter lists, so keep C17 for the cgo sources.
	export CGO_CFLAGS="${CFLAGS} -std=gnu17"
	ego build -trimpath -buildmode=pie -o startdde . || die
	ego build -trimpath -buildmode=pie -o fix-xauthority-perm ./cmd/fix-xauthority-perm || die

	cp misc/auto_launch/default.json misc/config/auto_launch.json || die
	jq . misc/config/auto_launch.json >/dev/null || die

	local po lang
	for po in misc/po/*.po; do
		lang=$(basename "${po}" .po)
		mkdir -p "out/locale/${lang}/LC_MESSAGES" || die
		msgfmt -o "out/locale/${lang}/LC_MESSAGES/startdde.mo" "${po}" || die
	done
}

src_install() {
	dobin startdde
	dosbin fix-xauthority-perm
	dosym ../../bin/startdde /usr/lib/deepin-daemon/greeter-display-daemon

	insinto /usr/share/lightdm/lightdm.conf.d
	doins misc/lightdm.conf

	insinto /usr/share/startdde
	doins misc/config/*
	doins misc/app_startup.conf misc/filter.conf

	insinto /etc/X11/Xsession.d
	doins misc/Xsession.d/*
	insinto /etc/profile.d
	doins misc/profile.d/*

	insinto /usr/share/glib-2.0/schemas
	doins misc/schemas/*.xml

	insinto /usr/share/locale
	doins -r out/locale/*

	insinto /usr/lib/systemd/user
	doins misc/systemd_task/dde-display-task-refresh-brightness.service
	dosym ../dde-display-task-refresh-brightness.service /usr/lib/systemd/user/dde-session-daemon.target.wants/dde-display-task-refresh-brightness.service
}

pkg_postinst() {
	gnome2_schemas_update
}
