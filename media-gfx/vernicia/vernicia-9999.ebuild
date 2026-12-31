# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.100.0"

inherit cargo git-r3 optfeature xdg

DESCRIPTION="Photo organizer that opens photos only in a sandbox"
HOMEPAGE="https://github.com/wireless-cable/vernicia"
EGIT_REPO_URI="https://github.com/wireless-cable/vernicia.git"
EGIT_SUBMODULES=()

LICENSE="GPL-3+"
# The licenses of the crates: the list of pycargoebuild for the tag v0.2.1 (vernicia-0.2.1.ebuild).
# public-domain: the crate libsqlite3-sys compiles its bundled SQLite into the program.
LICENSE+=" Apache-2.0-with-LLVM-exceptions BSD-2 BSD LGPL-2.1 MIT Unicode-3.0 ZLIB || ( Apache-2.0 GPL-2 ) public-domain"
SLOT="0"
IUSE="+heif +vault"
# A debug build of the crate rust-embed (through age) reads its files at run time from the build folder, which is gone
# after the install. Then age panics at the first text that it loads.
REQUIRED_USE="debug? ( !vault )"
# The tests of the helper need a kernel with Landlock, and the UI tests need an X server. The upstream project runs
# them.
RESTRICT="test"

# The crate cairo-sys-rs needs cairo-gobject.pc: cairo builds it only with USE=glib.
RDEPEND="
	>=dev-libs/glib-2.70:2
	>=gui-libs/gtk-4.18:4
	>=gui-libs/libadwaita-1.7:1
	>=media-libs/graphene-1.10
	x11-libs/cairo[glib]
	x11-libs/gdk-pixbuf:2
	>=x11-libs/pango-1.50
"
DEPEND="${RDEPEND}"
# build.rs runs blueprint-compiler, which reads the typelibs of GTK and libadwaita, and glib-compile-resources of GLib.
BDEPEND="
	dev-libs/glib:2
	>=dev-util/blueprint-compiler-0.16
	gui-libs/gtk:4[introspection]
	gui-libs/libadwaita:1[introspection]
	virtual/pkgconfig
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
	# The default features of vernicia are vault and locked-pictures. The one of vernicia-helper is heic. Two
	# commands, because --no-default-features applies to each package of its command.
	# No other feature: the features it, uitest and perf add test hooks, for example a helper with no sandbox.
	cargo_src_compile -p vernicia $(usex vault "" --no-default-features)
	cargo_src_compile -p vernicia-helper $(usex heif "" --no-default-features)
}

src_install() {
	# packaging/stage.sh is the one list of the installed files of a system package.
	sh packaging/stage.sh "${ED}" "$(cargo_target_dir)" || die
	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "vernicia needs Linux 6.12 or later with Landlock turned on. Without it, vernicia opens no photo."
	elog "Check the version with: uname -r"
	elog "Check that this output has the word landlock: cat /sys/kernel/security/lsm"
	if use vault; then
		elog "Use the locked pictures only with copies of your pictures. The encryption library is a beta version."
		elog "A fault can lose pictures or show them."
	fi
	optfeature "photos and videos on a television or another device in your network" media-video/sjurygg
	local v
	for v in ${REPLACING_VERSIONS}; do
		if ver_test "${v}" -lt 0.2.0; then
			elog "The first start of this version changes the library database. After that, vernicia 0.1.2 and"
			elog "older versions refuse to open the library. vernicia first writes backups to .vernicia/backup"
			elog "in the library folder. The backup for vernicia 0.1.2 is vernicia-v6.db."
			break
		fi
	done
}
