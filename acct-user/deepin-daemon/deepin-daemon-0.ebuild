# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for Deepin system daemons"
ACCT_USER_ID=391
ACCT_USER_GROUPS=( deepin-daemon audio video )
ACCT_USER_HOME=/var/lib/deepin-daemon
ACCT_USER_HOME_PERMS=0750
ACCT_USER_SHELL=/sbin/nologin

acct-user_add_deps
