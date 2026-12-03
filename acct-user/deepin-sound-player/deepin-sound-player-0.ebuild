# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for the Deepin sound theme player"
ACCT_USER_ID=390
ACCT_USER_GROUPS=( deepin-sound-player audio )
ACCT_USER_HOME=/var/lib/deepin-sound-player
ACCT_USER_HOME_PERMS=0750
ACCT_USER_SHELL=/sbin/nologin

acct-user_add_deps
