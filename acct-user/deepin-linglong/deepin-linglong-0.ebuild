# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for the Linyaps (Linglong) package manager"
ACCT_USER_ID=392
ACCT_USER_GROUPS=( deepin-linglong )
ACCT_USER_HOME=/var/lib/linglong
ACCT_USER_HOME_PERMS=0755
ACCT_USER_SHELL=/sbin/nologin

acct-user_add_deps
