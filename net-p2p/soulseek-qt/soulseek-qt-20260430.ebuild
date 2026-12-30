# Copyright 1999-2024 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop

DESCRIPTION="Official binary Qt SoulSeek client"
HOMEPAGE="https://www.slsknet.org"
BINARY_NAME="SoulseekQt-${PV:0:4}-$((${PV:4:2}))-$((${PV:6:2}))"
SRC_URI="
	https://github.com/M0Rf30/soulseekqt-binaries/releases/download/${PV}/${BINARY_NAME}-wayland.AppImage.tgz
	https://github.com/M0Rf30/soulseekqt-binaries/releases/download/${PV}/${BINARY_NAME}.AppImage.tgz
	https://github.com/M0Rf30/soulseekqt-binaries/blob/main/desktop/soulseekqt.png
"

S="${WORKDIR}"

LICENSE="free-noncomm"
SLOT="0"
KEYWORDS="~amd64"
IUSE="wayland fdlimit"

RDEPEND="media-libs/libpng x11-libs/libX11 x11-libs/libxcb media-libs/freetype x11-libs/libXau x11-libs/libXdmcp dev-libs/libbsd dev-libs/expat sys-libs/libselinux"

RESTRICT="mirror strip"

QA_PREBUILT="opt/bin/.*"

src_unpack() {
	if use wayland ; then
		unpack ${BINARY_NAME}-wayland.AppImage.tgz
		mv ${BINARY_NAME}-wayland.AppImage ${BINARY_NAME}.AppImage
	else
		unpack ${BINARY_NAME}.AppImage.tgz
	fi
}

src_install() {
	into /opt
	newbin "${BINARY_NAME}".AppImage "${PN}"
	doicon "${DISTDIR}/soulseekqt.png"
	make_desktop_entry "/opt/bin/soulseek-qt" "Soulseek" "soulseekqt" "Network;FileTransfer;"
}
