# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

_GOMODULE_GOPROXY_BASEURI="https://proxy.golang.org"

inherit go-module gnome2-utils

EGO_SUM=(
	"github.com/alecthomas/template v0.0.0-20190718012654-fb15b899a751/go.mod"
	"github.com/alecthomas/units v0.0.0-20211218093645-b94a6e3cc137/go.mod"
	"github.com/davecgh/go-spew v1.1.0/go.mod"
	"github.com/davecgh/go-spew v1.1.1"
	"github.com/davecgh/go-spew v1.1.1/go.mod"
	"github.com/fsnotify/fsnotify v1.5.4/go.mod"
	"github.com/godbus/dbus/v5 v5.1.0/go.mod"
	"github.com/google/go-cmp v0.5.6/go.mod"
	"github.com/gopherjs/gopherjs v0.0.0-20181017120253-0766667cb4d1/go.mod"
	"github.com/jtolds/gls v4.20.0+incompatible/go.mod"
	"github.com/kr/pretty v0.2.1"
	"github.com/kr/pretty v0.2.1/go.mod"
	"github.com/kr/pty v1.1.1/go.mod"
	"github.com/kr/text v0.1.0"
	"github.com/kr/text v0.1.0/go.mod"
	"github.com/linuxdeepin/go-gir v0.0.0-20230331033513-a8d7a9e89f9b/go.mod"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20220830090948-78fe92b727bb/go.mod"
	"github.com/mozillazg/go-pinyin v0.19.0/go.mod"
	"github.com/pkg/errors v0.9.1/go.mod"
	"github.com/pmezard/go-difflib v1.0.0"
	"github.com/pmezard/go-difflib v1.0.0/go.mod"
	"github.com/smartystreets/assertions v1.2.0/go.mod"
	"github.com/smartystreets/goconvey v1.7.2/go.mod"
	"github.com/stretchr/objx v0.1.0/go.mod"
	"github.com/stretchr/objx v0.4.0/go.mod"
	"github.com/stretchr/testify v1.4.0/go.mod"
	"github.com/stretchr/testify v1.6.1/go.mod"
	"github.com/stretchr/testify v1.7.1/go.mod"
	"github.com/stretchr/testify v1.8.0"
	"github.com/stretchr/testify v1.8.0/go.mod"
	"github.com/youpy/go-riff v0.1.0/go.mod"
	"github.com/youpy/go-wav v0.3.2/go.mod"
	"github.com/zaf/g711 v0.0.0-20190814101024-76a4a538f52b/go.mod"
	"golang.org/x/crypto v0.0.0-20190308221718-c2843e01d9a2/go.mod"
	"golang.org/x/image v0.0.0-20220902085622-e7cb96979f69/go.mod"
	"golang.org/x/net v0.0.0-20190311183353-d8887717615a/go.mod"
	"golang.org/x/sys v0.0.0-20190215142949-d0b11bdaac8a/go.mod"
	"golang.org/x/sys v0.0.0-20220412211240-33da011f77ad/go.mod"
	"golang.org/x/text v0.3.0/go.mod"
	"golang.org/x/text v0.3.7/go.mod"
	"golang.org/x/tools v0.0.0-20180917221912-90fa682c2a6e/go.mod"
	"golang.org/x/tools v0.0.0-20190328211700-ab21143f2384/go.mod"
	"golang.org/x/xerrors v0.0.0-20191204190536-9bdfabe68543/go.mod"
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

DESCRIPTION="GSettings schemas and overrides for the Deepin desktop"
HOMEPAGE="https://github.com/linuxdeepin/deepin-desktop-schemas"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz
	${EGO_SUM_SRC_URI}"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="dev-libs/glib:2"
DEPEND="${RDEPEND}"
BDEPEND="app-admin/eselect"

src_compile() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	rm -rf "${GOCACHE}" || die
	ego build -trimpath -o override_tool ./tools/override || die

	rm -rf result || die
	mkdir -p result || die
	find schemas -name '*.xml' -exec cp {} result/ \; || die
	./override_tool -arch x86 || die
	glib-compile-schemas --dry-run result || die
}

src_install() {
	insinto /usr/share/glib-2.0/schemas
	doins result/*.xml result/*.override

	insinto /usr/share/deepin-desktop-schemas
	doins result/*-override

	insinto /usr/share/deepin-appstore
	doins deepin-appstore/x86/settings.ini

	insinto /usr/share/deepin-app-store
	doins deepin-app-store/x86/*.ini
}

pkg_postinst() {
	gnome2_schemas_update
}

pkg_postrm() {
	gnome2_schemas_update
}
