# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ELECTRON_PV="44.6.0"

MY_PN="stoat-for-desktop"

inherit desktop

DESCRIPTION="Stoat for Desktop"
HOMEPAGE="https://stoat.chat"
SRC_URI="
	https://github.com/stoatchat/for-desktop/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://dl.internethering.de/${MY_PN}-node_modules-${PV}.tar.gz
	https://dl.internethering.de/${MY_PN}-assets-${PV}.tar.gz
	https://dl.internethering.de/${MY_PN}-tools-${PV}.tar.gz
	https://github.com/electron/electron/releases/download/v${ELECTRON_PV}/electron-v${ELECTRON_PV}-linux-x64.zip
"

LICENSE="AGPL-3.0"
SLOT="0"
KEYWORDS="~amd64"

DEPEND=""
RDEPEND="${DEPEND}"
BDEPEND=""

src_unpack() {
	local a
	for a in ${A}; do
		case ${a} in
			electron-*.zip) ;;
			*) unpack "${a}" ;;
		esac
	done
	mv "${WORKDIR}/for-desktop-${PV}" "${S}" || die
	rmdir "${S}/assets" || die
	mv "${WORKDIR}/assets" "${S}" || die
	mv "${WORKDIR}/node_modules" "${S}" || die
}

src_compile() {
	local m="${WORKDIR}/tools/installs"
	export PATH="${m}/node/26.2.0/bin:${m}/pnpm/11.17.0:${PATH}"
	export ELECTRON_ZIP_DIR="${DISTDIR}"
	export ELECTRON_SKIP_BINARY_DOWNLOAD=1
	pnpm run -F stoat-desktop package || die
}

src_install() {
	insinto /opt
	doins -r "${S}/out/Stoat-linux-x64"
	fperms 0755 opt/Stoat-linux-x64
	fperms 0755 opt/Stoat-linux-x64/stoat-desktop
	dosym ../../opt/Stoat-linux-x64/stoat-desktop /usr/bin/stoat-for-desktop
	domenu "${FILESDIR}/${MY_PN}.desktop"
	doicon -s 256 "${FILESDIR}/${MY_PN}.png"
}