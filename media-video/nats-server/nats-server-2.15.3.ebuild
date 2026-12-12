# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module systemd

# Kurz-Hash des Release-Tags v${PV} (git rev-parse --short=8 v${PV})
GIT_COMMIT="2a9066eb"

DESCRIPTION="High-performance server for NATS, the cloud native messaging system"
HOMEPAGE="https://nats.io/ https://github.com/nats-io/nats-server"
SRC_URI="
	https://github.com/nats-io/nats-server/archive/v${PV}.tar.gz -> ${P}.tar.gz
	https://dl.internethering.de/${P}-deps.tar.xz
"
# Hinweis: Das Deps-Tarball muss selbst erzeugt und gehostet werden
# (siehe make-deps-tarball.sh) oder manuell nach ${DISTDIR} gelegt werden.

LICENSE="Apache-2.0"
# Lizenzen der gebündelten Go-Module
LICENSE+=" BSD MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# Die Upstream-Testsuite läuft sehr lange, öffnet viele Netzwerk-Ports
# und ist in einer Sandbox nicht zuverlässig.
RESTRICT="test"

RDEPEND="
	acct-group/nats
	acct-user/nats
"
BDEPEND=">=dev-lang/go-1.26.0"

src_compile() {
	local pkg="github.com/nats-io/nats-server/v2/server"
	local ldflags=(
		-X "${pkg}.gitCommit=${GIT_COMMIT}"
		-X "${pkg}.serverVersion=v${PV}"
	)

	ego build -trimpath -ldflags "${ldflags[*]}" -o ${PN} .
}

src_install() {
	dobin ${PN}

	newinitd "${FILESDIR}"/${PN}.initd ${PN}
	newconfd "${FILESDIR}"/${PN}.confd ${PN}
	systemd_newunit "${FILESDIR}"/${PN}.service ${PN}.service

	insinto /etc/nats
	newins "${FILESDIR}"/${PN}.conf ${PN}.conf

	keepdir /var/lib/nats /var/log/nats
	fowners nats:nats /var/lib/nats /var/log/nats
	fperms 0750 /var/lib/nats /var/log/nats

	dodoc README.md
}
