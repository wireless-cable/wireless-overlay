# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

inherit cargo git-r3 xdg

DESCRIPTION="Cast local files from the file manager to Google Cast and FCast devices"
HOMEPAGE="https://github.com/wireless-cable/sjurygg-cast"
EGIT_REPO_URI="https://github.com/wireless-cable/sjurygg-cast.git"
EGIT_SUBMODULES=()

LICENSE="GPL-3+"
# The licenses of the crates: the list of pycargoebuild for the tag v1.2.1 (sjurygg-1.2.1.ebuild).
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
# sjurygg-gtk is always built: it has the device picker, also for KDE Plasma and sjurygg-qt.
IUSE="kde nautilus"
# The tests need loopback servers, a fake receiver and ffmpeg with lame and x265. The upstream project runs them.
RESTRICT="test"

DEPEND="
	>=gui-libs/gtk-4.12:4
	>=gui-libs/libadwaita-1.5:1
	kde? (
		dev-qt/qtbase:6[gui,widgets]
		dev-qt/qtdeclarative:6
	)
"
# ffmpeg converts the files that the receiver cannot play: with x264, or with VAAPI on the GPU.
# bwrap is the sandbox of ffmpeg and ffprobe. Before 0.10 it has no --ro-bind-fd: then ffmpeg can write to the media
# file that it reads. 0.12 also fixes CVE-2026-87766, about symbolic links in a bound folder. By a read of the
# sjurygg source, that weakness does not affect the bwrap calls of sjurygg.
RDEPEND="${DEPEND}
	>=sys-apps/bubblewrap-0.12
	sys-apps/dbus
	|| (
		media-video/ffmpeg[x264]
		media-video/ffmpeg[vaapi]
	)
	kde? (
		kde-frameworks/kirigami:6
		kde-frameworks/qqc2-desktop-style:6
	)
	nautilus? ( dev-python/nautilus-python )
"
# cxx-qt cannot link with GNU ld.bfd. Its build script looks for lld, gold or mold in PATH.
BDEPEND="
	sys-devel/gettext
	virtual/pkgconfig
	kde? ( sys-devel/mold )
"

src_unpack() {
	git-r3_src_unpack
	# cargo_live_src_unpack runs cargo fetch in the current folder, so start it in the source tree.
	pushd "${S}" >/dev/null || die
	cargo_live_src_unpack
	popd >/dev/null || die
	# Without --locked, cargo fetch can resolve the crates again and change Cargo.lock. Then the build would use
	# crates that upstream did not lock. Stop when the lock of the commit changed. git diff passes on a file that git
	# does not track, so check first that the lock is tracked.
	git -C "${S}" ls-files --error-unmatch Cargo.lock >/dev/null || die "the upstream Cargo.lock is not tracked"
	git -C "${S}" diff --quiet -- Cargo.lock || die "the upstream Cargo.lock is out of date"
}

src_compile() {
	local pkgs=( -p sjuryggd -p sjurygg -p sjurygg-gtk )
	use kde && pkgs+=( -p sjurygg-qt )
	cargo_src_compile "${pkgs[@]}"
}

src_install() {
	# packaging/stage.sh is the one list of the system install (also for the .deb, the .rpm and the PKGBUILD).
	sh packaging/stage.sh "${ED}" "$(cargo_target_dir)" || die
	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "Restart the file managers (nautilus -q) to load the \"Cast to Device\" menu."
	elog "A sjuryggd of the old version exits when it casts nothing. The next call starts the new one."
	elog "Dolphin: sjuryggd writes its service menu into ~/.local/share/kio/servicemenus when it finds a device."
	elog "Thunar: put the <action> element of ${EPREFIX}/usr/share/sjurygg/sjurygg-cast.uca.xml into the <actions>"
	elog "element of ~/.config/Thunar/uca.xml."
	if ! use nautilus; then
		elog "Nautilus shows the menu only with dev-python/nautilus-python (USE=nautilus)."
	fi
}
