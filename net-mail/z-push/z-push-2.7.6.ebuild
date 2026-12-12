# Copyright 1999-2024 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Z-Push syncs ActiveSync compatible devices against various backends"
HOMEPAGE="http://z-push.org/"
SRC_URI="https://github.com/Z-Hub/Z-Push/archive/${PV}.tar.gz -> z-push-${PV}.tar.gz"
S="${WORKDIR}/Z-Push-${PV}/src"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="amd64 x86"
IUSE="memcached ldap imap carddav caldav mysql postgres sqlite"

RDEPEND="<dev-lang/php-8.4[cli,soap,posix]
	memcached? ( dev-php/pecl-memcached )
	!memcached? ( dev-lang/php[pcntl,sysvipc] )
	ldap? ( dev-lang/php[ldap] )
	imap? ( <dev-lang/php-8.4[imap] )
	caldav? (
		dev-lang/php[curl]
		dev-php/awl
	)
	carddav? ( dev-lang/php[xslt,curl] )
	mysql? ( dev-lang/php[pdo,mysql] )
	postgres? ( dev-lang/php[pdo,postgres] )
	sqlite? ( dev-lang/php[pdo,sqlite] )"

process_cfg_file() {
	[ $(basename $(dirname ${1})) == "." ] && rn=${1} || rn=$(basename $(dirname ${1})).php

	insinto /etc/${PN}
	newins ${1} ${rn}
	rm ${1}
	dosym -r "/etc/${PN}/${rn}" usr/share/${PN}/${1}
}

process_doc_file() {
	[ $(basename $(dirname ${1})) == "." ] && dodoc ${1} || newdoc ${1} $(basename $(dirname ${1}))
	rm ${1}
}

src_unpack() {
	if [[ -n ${A} ]]; then
		unpack ${A}
	fi
	for i in "${WORKDIR}/*"; do mv "$i" `echo $i | tr '[A-Z]' '[a-z]'`; done
}

src_install() {
	# process config files

	process_cfg_file policies.ini
	process_cfg_file config.php
	process_cfg_file autodiscover/config.php
	process_cfg_file ../tools/gab-sync/config.php
	for i in backend/*/config.php
	do
		process_cfg_file ${i}
	done

	# process documentation
	process_doc_file INSTALL z-push
	process_doc_file autodiscover/INSTALL
	for i in backend/*/README
	do
		process_doc_file ${i}
	done

	# install application to /usr/share
	insinto /usr/share/${PN}
	doins -r .

	# cli tools
	exeinto /usr/share/${PN}
	doexe z-push-*.php
	dosym ../share/${PN}/z-push-top.php usr/sbin/z-push-top
	dosym ../share/${PN}/z-push-admin.php usr/sbin/z-push-admin
}
