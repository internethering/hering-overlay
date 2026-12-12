# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for net-misc/nats-server"
# -1 = dynamisch vergeben (für ::gentoo wäre eine feste ID nötig)
ACCT_USER_ID=-1
ACCT_USER_HOME=/var/lib/nats
ACCT_USER_HOME_PERMS=0750
ACCT_USER_GROUPS=( nats )

acct-user_add_deps
