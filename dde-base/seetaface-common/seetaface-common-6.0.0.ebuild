# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

_COMMIT="2001378bec09761ba207e10ba4e9ccc5bb8eb9c1"
_MY_PN="seetaface-boxes"

DESCRIPTION="Common SeetaFace headers shared by the SeetaFace modules"
HOMEPAGE="https://github.com/linuxdeepin/${_MY_PN}"
SRC_URI="https://github.com/linuxdeepin/${_MY_PN}/archive/${_COMMIT}/${_MY_PN}-${_COMMIT}.tar.gz -> ${_MY_PN}-${_COMMIT}.tar.gz"

S="${WORKDIR}/${_MY_PN}-${_COMMIT}"

LICENSE="BSD-3-Clause"
SLOT="0"
KEYWORDS="~amd64"

# The Common headers are identical in every module; install them once here
# and let each module drop its own copy so Portage does not see collisions.
src_install() {
	insinto /usr/include/seeta/Common
	doins FaceDetector/include/seeta/Common/*
}
