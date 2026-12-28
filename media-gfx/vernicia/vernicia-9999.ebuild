# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.100.0"

inherit cargo git-r3 xdg

DESCRIPTION="Photo organizer that opens photos only in a sandbox"
HOMEPAGE="https://github.com/wireless-cable/vernicia"
EGIT_REPO_URI="https://github.com/wireless-cable/vernicia.git"
EGIT_SUBMODULES=()

LICENSE="GPL-3+"
# The licenses of the crates: the list of pycargoebuild for the tag v0.1.2 (vernicia-0.1.2.ebuild).
# public-domain: the crate libsqlite3-sys compiles its bundled SQLite into the program.
LICENSE+=" Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0 CC0-1.0 ISC LGPL-2.1 MIT MPL-2.0 Unicode-3.0 ZLIB || ( Apache-2.0 GPL-2 ) public-domain"
SLOT="0"
# The tests of the helper need a kernel with Landlock, and the UI tests need an X server. The upstream project runs
# them.
RESTRICT="test"

# The -sys crates look for each library with pkg-config, so the build needs all of them. The programs do not link
# libheif, GStreamer, libshumate and libsoup until the upstream code uses them. A live build can link them at any
# commit, so they are also in RDEPEND.
# The crate cairo-sys-rs needs cairo-gobject.pc: cairo builds it only with USE=glib.
# The crate gst-plugin-gtk4 needs gstreamer-gl-1.0.pc. gst-plugins-base builds its OpenGL library only with USE=gles2
# or USE=opengl.
DEPEND="
	>=dev-libs/glib-2.70:2
	>=gui-libs/gtk-4.12:4
	gui-libs/libadwaita:1
	>=media-libs/graphene-1.10
	x11-libs/cairo[glib]
	x11-libs/gdk-pixbuf:2
	>=x11-libs/pango-1.50
	|| (
		media-libs/gst-plugins-base:1.0[gles2]
		media-libs/gst-plugins-base:1.0[opengl]
	)
	media-libs/gstreamer:1.0
	>=media-libs/libheif-1.17:=
	media-libs/libshumate:1.0=
	net-libs/libsoup:3.0
"
RDEPEND="${DEPEND}"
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
	# Default features only: the features it, uitest and perf add test hooks, for example a helper with no sandbox.
	# The feature locked-pictures also stays off: upstream keeps it off until a test on a real desktop.
	# With it, USE=debug has a fault: a debug build of the crate rust-embed (through age) reads its files at run time from
	# the build folder, which is gone after the install.
	cargo_src_compile -p vernicia -p vernicia-helper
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
	local v
	for v in ${REPLACING_VERSIONS}; do
		if ver_test "${v}" -lt 0.1.2; then
			elog "The first start of this version changes the library database. After that, vernicia 0.1.1 and"
			elog "older versions refuse to open the library. vernicia first writes a backup of the old database:"
			elog ".vernicia/backup/vernicia-v4.db in the library folder."
			break
		fi
	done
}
