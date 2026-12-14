# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

_GOMODULE_GOPROXY_BASEURI="https://proxy.golang.org"

inherit go-module toolchain-funcs udev

EGO_SUM=(
	"github.com/PuerkitoBio/goquery v1.5.1/go.mod"
	"github.com/adrg/xdg v0.4.0"
	"github.com/adrg/xdg v0.4.0/go.mod"
	"github.com/alecthomas/template v0.0.0-20190718012654-fb15b899a751/go.mod"
	"github.com/alecthomas/units v0.0.0-20211218093645-b94a6e3cc137/go.mod"
	"github.com/andybalholm/cascadia v1.1.0/go.mod"
	"github.com/axgle/mahonia v0.0.0-20180208002826-3358181d7394"
	"github.com/axgle/mahonia v0.0.0-20180208002826-3358181d7394/go.mod"
	"github.com/chzyer/logex v1.1.10/go.mod"
	"github.com/chzyer/readline v0.0.0-20180603132655-2972be24d48e/go.mod"
	"github.com/chzyer/test v0.0.0-20180213035817-a1ea475d72b1/go.mod"
	"github.com/creack/pty v1.1.9/go.mod"
	"github.com/davecgh/go-spew v1.1.0/go.mod"
	"github.com/davecgh/go-spew v1.1.1"
	"github.com/davecgh/go-spew v1.1.1/go.mod"
	"github.com/denisenkom/go-mssqldb v0.0.0-20191124224453-732737034ffd/go.mod"
	"github.com/disintegration/imaging v1.6.2/go.mod"
	"github.com/erikstmartin/go-testdb v0.0.0-20160219214506-8d10e4a1bae5/go.mod"
	"github.com/fogleman/gg v1.3.0/go.mod"
	"github.com/fsnotify/fsnotify v1.4.7/go.mod"
	"github.com/fsnotify/fsnotify v1.4.9/go.mod"
	"github.com/fsnotify/fsnotify v1.5.4/go.mod"
	"github.com/fsnotify/fsnotify v1.6.0"
	"github.com/fsnotify/fsnotify v1.6.0/go.mod"
	"github.com/go-logr/logr v1.2.3/go.mod"
	"github.com/go-sql-driver/mysql v1.5.0/go.mod"
	"github.com/go-task/slim-sprig v0.0.0-20210107165309-348f09dbbbc0/go.mod"
	"github.com/godbus/dbus/v5 v5.1.0"
	"github.com/godbus/dbus/v5 v5.1.0/go.mod"
	"github.com/golang-sql/civil v0.0.0-20190719163853-cb61b32ac6fe/go.mod"
	"github.com/golang/freetype v0.0.0-20170609003504-e2365dfdc4a0/go.mod"
	"github.com/golang/protobuf v1.2.0/go.mod"
	"github.com/golang/protobuf v1.4.0-rc.1/go.mod"
	"github.com/golang/protobuf v1.4.0-rc.1.0.20200221234624-67d41d38c208/go.mod"
	"github.com/golang/protobuf v1.4.0-rc.2/go.mod"
	"github.com/golang/protobuf v1.4.0-rc.4.0.20200313231945-b860323f09d0/go.mod"
	"github.com/golang/protobuf v1.4.0/go.mod"
	"github.com/golang/protobuf v1.4.2/go.mod"
	"github.com/golang/protobuf v1.5.0/go.mod"
	"github.com/golang/protobuf v1.5.2/go.mod"
	"github.com/google/go-cmp v0.3.0/go.mod"
	"github.com/google/go-cmp v0.3.1/go.mod"
	"github.com/google/go-cmp v0.4.0/go.mod"
	"github.com/google/go-cmp v0.5.5/go.mod"
	"github.com/google/go-cmp v0.5.6/go.mod"
	"github.com/google/go-cmp v0.5.8/go.mod"
	"github.com/google/go-cmp v0.5.9"
	"github.com/google/go-cmp v0.5.9/go.mod"
	"github.com/google/pprof v0.0.0-20210407192527-94a9f03dee38/go.mod"
	"github.com/gopherjs/gopherjs v0.0.0-20181017120253-0766667cb4d1"
	"github.com/gopherjs/gopherjs v0.0.0-20181017120253-0766667cb4d1/go.mod"
	"github.com/gosexy/gettext v0.0.0-20160830220431-74466a0a0c4a"
	"github.com/gosexy/gettext v0.0.0-20160830220431-74466a0a0c4a/go.mod"
	"github.com/hpcloud/tail v1.0.0/go.mod"
	"github.com/ianlancetaylor/demangle v0.0.0-20200824232613-28f6c0f3b639/go.mod"
	"github.com/jinzhu/gorm v1.9.16/go.mod"
	"github.com/jinzhu/inflection v1.0.0/go.mod"
	"github.com/jinzhu/now v1.0.1/go.mod"
	"github.com/josharian/native v1.1.0"
	"github.com/josharian/native v1.1.0/go.mod"
	"github.com/jouyouyun/hardware v0.1.8"
	"github.com/jouyouyun/hardware v0.1.8/go.mod"
	"github.com/jtolds/gls v4.20.0+incompatible"
	"github.com/jtolds/gls v4.20.0+incompatible/go.mod"
	"github.com/kr/pretty v0.2.1/go.mod"
	"github.com/kr/pretty v0.3.1"
	"github.com/kr/pretty v0.3.1/go.mod"
	"github.com/kr/pty v1.1.1/go.mod"
	"github.com/kr/text v0.1.0/go.mod"
	"github.com/kr/text v0.2.0"
	"github.com/kr/text v0.2.0/go.mod"
	"github.com/lib/pq v1.1.1/go.mod"
	"github.com/linuxdeepin/dde-api v0.0.0-20230407015108-8b16b3779328"
	"github.com/linuxdeepin/dde-api v0.0.0-20230407015108-8b16b3779328/go.mod"
	"github.com/linuxdeepin/go-dbus-factory v0.0.0-20230725071734-325d628cbf6e"
	"github.com/linuxdeepin/go-dbus-factory v0.0.0-20230725071734-325d628cbf6e/go.mod"
	"github.com/linuxdeepin/go-gir v0.0.0-20230331033513-a8d7a9e89f9b"
	"github.com/linuxdeepin/go-gir v0.0.0-20230331033513-a8d7a9e89f9b/go.mod"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513"
	"github.com/linuxdeepin/go-lib v0.0.0-20230406092403-b4b4282fc513/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20220830090948-78fe92b727bb/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20230131052004-7503e2337ee1/go.mod"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20230329071904-56c906e1ab5d"
	"github.com/linuxdeepin/go-x11-client v0.0.0-20230329071904-56c906e1ab5d/go.mod"
	"github.com/mattn/go-sqlite3 v1.14.0/go.mod"
	"github.com/mattn/go-sqlite3 v1.14.16/go.mod"
	"github.com/mattn/goveralls v0.0.11/go.mod"
	"github.com/mdlayher/netlink v1.7.1"
	"github.com/mdlayher/netlink v1.7.1/go.mod"
	"github.com/mdlayher/socket v0.4.0"
	"github.com/mdlayher/socket v0.4.0/go.mod"
	"github.com/mozillazg/go-pinyin v0.19.0"
	"github.com/mozillazg/go-pinyin v0.19.0/go.mod"
	"github.com/msteinert/pam v1.1.0"
	"github.com/msteinert/pam v1.1.0/go.mod"
	"github.com/nfnt/resize v0.0.0-20180221191011-83c6a9932646/go.mod"
	"github.com/nxadm/tail v1.4.4/go.mod"
	"github.com/nxadm/tail v1.4.8/go.mod"
	"github.com/onsi/ginkgo v1.6.0/go.mod"
	"github.com/onsi/ginkgo v1.12.1/go.mod"
	"github.com/onsi/ginkgo v1.16.4/go.mod"
	"github.com/onsi/ginkgo/v2 v2.1.3/go.mod"
	"github.com/onsi/ginkgo/v2 v2.1.4/go.mod"
	"github.com/onsi/ginkgo/v2 v2.1.6/go.mod"
	"github.com/onsi/ginkgo/v2 v2.3.0/go.mod"
	"github.com/onsi/ginkgo/v2 v2.4.0/go.mod"
	"github.com/onsi/gomega v1.7.1/go.mod"
	"github.com/onsi/gomega v1.10.1/go.mod"
	"github.com/onsi/gomega v1.17.0/go.mod"
	"github.com/onsi/gomega v1.19.0/go.mod"
	"github.com/onsi/gomega v1.20.1/go.mod"
	"github.com/onsi/gomega v1.21.1/go.mod"
	"github.com/onsi/gomega v1.22.1/go.mod"
	"github.com/onsi/gomega v1.24.0"
	"github.com/onsi/gomega v1.24.0/go.mod"
	"github.com/pkg/diff v0.0.0-20210226163009-20ebb0f2a09e/go.mod"
	"github.com/pkg/errors v0.9.1"
	"github.com/pkg/errors v0.9.1/go.mod"
	"github.com/pmezard/go-difflib v1.0.0"
	"github.com/pmezard/go-difflib v1.0.0/go.mod"
	"github.com/rickb777/date v1.20.1"
	"github.com/rickb777/date v1.20.1/go.mod"
	"github.com/rickb777/plural v1.4.1"
	"github.com/rickb777/plural v1.4.1/go.mod"
	"github.com/rogpeppe/go-internal v1.9.0"
	"github.com/rogpeppe/go-internal v1.9.0/go.mod"
	"github.com/smartystreets/assertions v1.2.0"
	"github.com/smartystreets/assertions v1.2.0/go.mod"
	"github.com/smartystreets/goconvey v1.7.2"
	"github.com/smartystreets/goconvey v1.7.2/go.mod"
	"github.com/sqs/goreturns v0.0.0-20181028201513-538ac6014518/go.mod"
	"github.com/stretchr/objx v0.1.0/go.mod"
	"github.com/stretchr/objx v0.4.0/go.mod"
	"github.com/stretchr/objx v0.5.0"
	"github.com/stretchr/objx v0.5.0/go.mod"
	"github.com/stretchr/testify v1.4.0/go.mod"
	"github.com/stretchr/testify v1.5.1/go.mod"
	"github.com/stretchr/testify v1.6.1/go.mod"
	"github.com/stretchr/testify v1.7.0/go.mod"
	"github.com/stretchr/testify v1.7.1/go.mod"
	"github.com/stretchr/testify v1.8.0/go.mod"
	"github.com/stretchr/testify v1.8.1/go.mod"
	"github.com/stretchr/testify v1.8.2"
	"github.com/stretchr/testify v1.8.2/go.mod"
	"github.com/youpy/go-riff v0.1.0"
	"github.com/youpy/go-riff v0.1.0/go.mod"
	"github.com/youpy/go-wav v0.3.2"
	"github.com/youpy/go-wav v0.3.2/go.mod"
	"github.com/yuin/goldmark v1.2.1/go.mod"
	"github.com/yuin/goldmark v1.3.5/go.mod"
	"github.com/yuin/goldmark v1.4.1/go.mod"
	"github.com/yuin/goldmark v1.4.13/go.mod"
	"github.com/zaf/g711 v0.0.0-20190814101024-76a4a538f52b/go.mod"
	"github.com/zaf/g711 v0.0.0-20220109202201-cf0017bf0359"
	"github.com/zaf/g711 v0.0.0-20220109202201-cf0017bf0359/go.mod"
	"golang.org/x/crypto v0.0.0-20190308221718-c2843e01d9a2/go.mod"
	"golang.org/x/crypto v0.0.0-20190325154230-a5d413f7728c/go.mod"
	"golang.org/x/crypto v0.0.0-20191011191535-87dc89f01550/go.mod"
	"golang.org/x/crypto v0.0.0-20191205180655-e7c4368fe9dd/go.mod"
	"golang.org/x/crypto v0.0.0-20200622213623-75b288015ac9/go.mod"
	"golang.org/x/crypto v0.0.0-20210921155107-089bfa567519/go.mod"
	"golang.org/x/crypto v0.1.0/go.mod"
	"golang.org/x/image v0.0.0-20191009234506-e7c1f5e7dbb8/go.mod"
	"golang.org/x/image v0.0.0-20220902085622-e7cb96979f69/go.mod"
	"golang.org/x/image v0.7.0"
	"golang.org/x/image v0.7.0/go.mod"
	"golang.org/x/mod v0.3.0/go.mod"
	"golang.org/x/mod v0.4.2/go.mod"
	"golang.org/x/mod v0.6.0-dev.0.20220106191415-9b9b3d81d5e3/go.mod"
	"golang.org/x/mod v0.6.0-dev.0.20220419223038-86c51ed26bb4/go.mod"
	"golang.org/x/mod v0.6.0/go.mod"
	"golang.org/x/mod v0.8.0/go.mod"
	"golang.org/x/net v0.0.0-20180218175443-cbe0f9307d01/go.mod"
	"golang.org/x/net v0.0.0-20180906233101-161cd47e91fd/go.mod"
	"golang.org/x/net v0.0.0-20190311183353-d8887717615a/go.mod"
	"golang.org/x/net v0.0.0-20190404232315-eb5bcb51f2a3/go.mod"
	"golang.org/x/net v0.0.0-20190620200207-3b0461eec859/go.mod"
	"golang.org/x/net v0.0.0-20200202094626-16171245cfb2/go.mod"
	"golang.org/x/net v0.0.0-20200324143707-d3edc9973b7e/go.mod"
	"golang.org/x/net v0.0.0-20200520004742-59133d7f0dd7/go.mod"
	"golang.org/x/net v0.0.0-20201021035429-f5854403a974/go.mod"
	"golang.org/x/net v0.0.0-20210226172049-e18ecbb05110/go.mod"
	"golang.org/x/net v0.0.0-20210405180319-a5a99cb37ef4/go.mod"
	"golang.org/x/net v0.0.0-20210428140749-89ef3d95e781/go.mod"
	"golang.org/x/net v0.0.0-20211015210444-4f30a5c0130f/go.mod"
	"golang.org/x/net v0.0.0-20220225172249-27dd8689420f/go.mod"
	"golang.org/x/net v0.0.0-20220425223048-2871e0cb64e4/go.mod"
	"golang.org/x/net v0.0.0-20220722155237-a158d28d115b/go.mod"
	"golang.org/x/net v0.1.0/go.mod"
	"golang.org/x/net v0.6.0/go.mod"
	"golang.org/x/net v0.9.0"
	"golang.org/x/net v0.9.0/go.mod"
	"golang.org/x/sync v0.0.0-20180314180146-1d60e4601c6f/go.mod"
	"golang.org/x/sync v0.0.0-20190423024810-112230192c58/go.mod"
	"golang.org/x/sync v0.0.0-20201020160332-67f06af15bc9/go.mod"
	"golang.org/x/sync v0.0.0-20210220032951-036812b2e83c/go.mod"
	"golang.org/x/sync v0.0.0-20220722155255-886fb9371eb4/go.mod"
	"golang.org/x/sync v0.1.0"
	"golang.org/x/sync v0.1.0/go.mod"
	"golang.org/x/sys v0.0.0-20180909124046-d0be0721c37e/go.mod"
	"golang.org/x/sys v0.0.0-20190215142949-d0b11bdaac8a/go.mod"
	"golang.org/x/sys v0.0.0-20190412213103-97732733099d/go.mod"
	"golang.org/x/sys v0.0.0-20190904154756-749cb33beabd/go.mod"
	"golang.org/x/sys v0.0.0-20191005200804-aed5e4c7ecf9/go.mod"
	"golang.org/x/sys v0.0.0-20191120155948-bd437916bb0e/go.mod"
	"golang.org/x/sys v0.0.0-20191204072324-ce4227a45e2e/go.mod"
	"golang.org/x/sys v0.0.0-20200323222414-85ca7c5b95cd/go.mod"
	"golang.org/x/sys v0.0.0-20200930185726-fdedc70b468f/go.mod"
	"golang.org/x/sys v0.0.0-20201119102817-f84b799fce68/go.mod"
	"golang.org/x/sys v0.0.0-20210112080510-489259a85091/go.mod"
	"golang.org/x/sys v0.0.0-20210330210617-4fbd30eecc44/go.mod"
	"golang.org/x/sys v0.0.0-20210423082822-04245dca01da/go.mod"
	"golang.org/x/sys v0.0.0-20210510120138-977fb7262007/go.mod"
	"golang.org/x/sys v0.0.0-20210615035016-665e8c7367d1/go.mod"
	"golang.org/x/sys v0.0.0-20211019181941-9d821ace8654/go.mod"
	"golang.org/x/sys v0.0.0-20211025201205-69cdffdb9359/go.mod"
	"golang.org/x/sys v0.0.0-20211216021012-1d35b9e2eb4e/go.mod"
	"golang.org/x/sys v0.0.0-20220319134239-a9b59b0215f8/go.mod"
	"golang.org/x/sys v0.0.0-20220412211240-33da011f77ad/go.mod"
	"golang.org/x/sys v0.0.0-20220422013727-9388b58f7150/go.mod"
	"golang.org/x/sys v0.0.0-20220520151302-bc2c85ada10a/go.mod"
	"golang.org/x/sys v0.0.0-20220722155257-8c9f86f7a55f/go.mod"
	"golang.org/x/sys v0.0.0-20220908164124-27713097b956/go.mod"
	"golang.org/x/sys v0.1.0/go.mod"
	"golang.org/x/sys v0.3.0/go.mod"
	"golang.org/x/sys v0.5.0/go.mod"
	"golang.org/x/sys v0.7.0"
	"golang.org/x/sys v0.7.0/go.mod"
	"golang.org/x/term v0.0.0-20201126162022-7de9c90e9dd1/go.mod"
	"golang.org/x/term v0.0.0-20210927222741-03fcf44c2211/go.mod"
	"golang.org/x/term v0.1.0/go.mod"
	"golang.org/x/term v0.5.0/go.mod"
	"golang.org/x/term v0.7.0"
	"golang.org/x/text v0.3.0/go.mod"
	"golang.org/x/text v0.3.3/go.mod"
	"golang.org/x/text v0.3.6/go.mod"
	"golang.org/x/text v0.3.7/go.mod"
	"golang.org/x/text v0.4.0/go.mod"
	"golang.org/x/text v0.7.0/go.mod"
	"golang.org/x/text v0.9.0"
	"golang.org/x/text v0.9.0/go.mod"
	"golang.org/x/tools v0.0.0-20180917221912-90fa682c2a6e/go.mod"
	"golang.org/x/tools v0.0.0-20190328211700-ab21143f2384/go.mod"
	"golang.org/x/tools v0.0.0-20191119224855-298f0cb1881e/go.mod"
	"golang.org/x/tools v0.0.0-20201224043029-2b0845dc783e/go.mod"
	"golang.org/x/tools v0.1.1/go.mod"
	"golang.org/x/tools v0.1.10/go.mod"
	"golang.org/x/tools v0.1.12/go.mod"
	"golang.org/x/tools v0.2.0/go.mod"
	"golang.org/x/tools v0.6.0/go.mod"
	"golang.org/x/xerrors v0.0.0-20190717185122-a985d3407aa7/go.mod"
	"golang.org/x/xerrors v0.0.0-20191011141410-1b5146add898/go.mod"
	"golang.org/x/xerrors v0.0.0-20191204190536-9bdfabe68543/go.mod"
	"golang.org/x/xerrors v0.0.0-20200804184101-5ec99f83aff1/go.mod"
	"golang.org/x/xerrors v0.0.0-20220907171357-04be3eba64a2"
	"golang.org/x/xerrors v0.0.0-20220907171357-04be3eba64a2/go.mod"
	"google.golang.org/protobuf v0.0.0-20200109180630-ec00e32a8dfd/go.mod"
	"google.golang.org/protobuf v0.0.0-20200221191635-4d8936d0db64/go.mod"
	"google.golang.org/protobuf v0.0.0-20200228230310-ab0ca4ff8a60/go.mod"
	"google.golang.org/protobuf v1.20.1-0.20200309200217-e05f789c0967/go.mod"
	"google.golang.org/protobuf v1.21.0/go.mod"
	"google.golang.org/protobuf v1.23.0/go.mod"
	"google.golang.org/protobuf v1.26.0-rc.1/go.mod"
	"google.golang.org/protobuf v1.26.0/go.mod"
	"google.golang.org/protobuf v1.28.0/go.mod"
	"google.golang.org/protobuf v1.30.0"
	"google.golang.org/protobuf v1.30.0/go.mod"
	"gopkg.in/alecthomas/kingpin.v2 v2.2.6/go.mod"
	"gopkg.in/check.v1 v0.0.0-20161208181325-20d25e280405/go.mod"
	"gopkg.in/check.v1 v1.0.0-20201130134442-10cb98267c6c"
	"gopkg.in/check.v1 v1.0.0-20201130134442-10cb98267c6c/go.mod"
	"gopkg.in/fsnotify.v1 v1.4.7/go.mod"
	"gopkg.in/tomb.v1 v1.0.0-20141024135613-dd632973f1e7/go.mod"
	"gopkg.in/yaml.v2 v2.2.2/go.mod"
	"gopkg.in/yaml.v2 v2.2.4/go.mod"
	"gopkg.in/yaml.v2 v2.3.0/go.mod"
	"gopkg.in/yaml.v2 v2.4.0/go.mod"
	"gopkg.in/yaml.v3 v3.0.0-20200313102051-9f266ea9e77c/go.mod"
	"gopkg.in/yaml.v3 v3.0.1"
	"gopkg.in/yaml.v3 v3.0.1/go.mod"
	"gotest.tools v2.2.0+incompatible"
	"gotest.tools v2.2.0+incompatible/go.mod"
)
go-module_set_globals

DESCRIPTION="Deepin desktop session and system D-Bus daemons"
HOMEPAGE="https://github.com/linuxdeepin/dde-daemon"
SRC_URI="https://github.com/linuxdeepin/${PN}/archive/${PV}/${PN}-${PV}.tar.gz -> ${P}.tar.gz
	${EGO_SUM_SRC_URI}"

S="${WORKDIR}/${PN}-${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-misc/ddcutil
	dev-libs/glib:2
	dev-libs/libinput
	dev-libs/libnl:3
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	sys-apps/dbus
	sys-apps/systemd
	sys-auth/polkit
	sys-libs/pam
	virtual/libcrypt:=
	virtual/libudev
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libxkbfile
	x11-libs/libXtst
	x11-libs/pango
	x11-libs/xcb-util
"
DEPEND="${RDEPEND}"
BDEPEND="
	gnome-base/librsvg
	sys-devel/gettext
	virtual/pkgconfig
"

BINARIES=(
	backlight_helper
	dde-authority
	dde-greeter-setter
	dde-lockservice
	dde-session-daemon
	dde-system-daemon
	default-terminal
	grub2
	langselector
	search
	soundeffect
)

src_prepare() {
	ego mod download github.com/linuxdeepin/go-lib || die
	local golibdir
	golibdir=$(find "${GOMODCACHE}/github.com/linuxdeepin" -maxdepth 1 -type d -name 'go-lib@*' | head -n 1)
	[[ -n ${golibdir} ]] || die "go-lib module directory not found"
	chmod -R u+w "${golibdir}" || die
	pushd "${golibdir}" >/dev/null || die
	patch -p1 --forward < "${FILESDIR}/0001-remove-gdk-pixbuf-xlib.patch" || die
	popd >/dev/null || die

	patch -p1 --forward < "${FILESDIR}/02-ddcutil-2.x.patch" || die
	patch -p1 --forward < "${FILESDIR}/03-config-manager-optional.patch" || die

	default
}

src_compile() {
	# This overlay builds with GCC only; clang is unsupported.
	export CC="${CHOST}-gcc"
	export CXX="${CHOST}-g++"
	rm -rf "${GOCACHE}" || die
	mkdir -p out/bin || die

	local b
	for b in "${BINARIES[@]}"; do
		ego build -trimpath -buildmode=pie -o "out/bin/${b}" "./bin/${b}" || die "failed to build ${b}"
	done

	# Small C helpers from the same tree.
	$(tc-getCC) bin/default-file-manager/main.c $($(tc-getPKG_CONFIG) --cflags --libs gio-unix-2.0) \
		-W -Wall -fPIC -fstack-protector-all -z relro -z noexecstack -z now -pie \
		-o out/bin/default-file-manager || die
	$(tc-getCC) bin/desktop-toggle/main.c $($(tc-getPKG_CONFIG) --cflags --libs x11) \
		-W -Wall -fPIC -fstack-protector-all -z relro -z noexecstack -z now -pie \
		-o out/bin/desktop-toggle || die

	# Translations
	local po
	for po in misc/po/*.po; do
		local lang
		lang=$(basename "${po}" .po)
		mkdir -p "out/locale/${lang}/LC_MESSAGES" || die
		msgfmt -o "out/locale/${lang}/LC_MESSAGES/dde-daemon.mo" "${po}" || die
	done
}

src_install() {
	exeinto /usr/lib/deepin-daemon
	doexe out/bin/*

	insinto /usr/share/locale
	doins -r out/locale/*

	insinto /usr/share/dbus-1/system.d
	doins misc/conf/*.conf
	insinto /usr/share/dbus-1/services
	doins misc/services/*.service
	insinto /usr/share/dbus-1/system-services
	doins misc/system-services/*.service

	insinto /usr/share/polkit-1/actions
	local f
	for f in misc/polkit-action/*.policy.in; do
		newins "${f}" "$(basename "${f}" .in)"
	done

	insinto /var/lib/polkit-1/localauthority/10-vendor.d
	doins misc/polkit-localauthority/*.pkla

	insinto /usr/share/dde-daemon
	doins -r misc/dde-daemon/*
	insinto /usr/share
	doins -r misc/usr/share/deepin

	insinto /usr/lib/systemd/user
	doins misc/systemd/services/*
	dosym ../org.dde.session.Daemon1.service /usr/lib/systemd/user/dde-session-initialized.target.wants/org.dde.session.Daemon1.service

	insinto /usr/lib/systemd/system
	doins misc/systemd/system-services/*

	insinto /etc/pam.d
	doins misc/etc/pam.d/*
	insinto /etc/default/grub.d
	doins misc/etc/default/grub.d/*
	insinto /etc/deepin
	doins misc/etc/deepin/*

	insinto /etc/acpi/events
	doins misc/etc/acpi/events/*
	exeinto /etc/acpi/actions
	doexe misc/etc/acpi/actions/*

	insinto /etc/pulse/daemon.conf.d
	doins misc/etc/pulse/daemon.conf.d/*.conf

	udev_dorules misc/udev-rules/*.rules

	insinto /usr/lib/deepin-daemon/service-trigger
	doins misc/service-trigger/*.json

	insinto /etc/NetworkManager/conf.d
	doins misc/etc/NetworkManager/conf.d/*

	exeinto /usr/libexec/dde-daemon
	doexe misc/libexec/dde-daemon/*

	insinto /usr/share/dsg/configs/org.deepin.dde.daemon
	doins misc/dsg-configs/*.json

	insinto /usr/share/dde
	doins -r misc/data

	python3 misc/icons/install_to_hicolor.py -d status -o out/icons misc/icons/status || die
	insinto /usr/share/icons
	doins -r out/icons/hicolor
}
