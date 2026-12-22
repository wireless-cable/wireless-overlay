# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

inherit cargo git-r3

DESCRIPTION="Native messaging host of the sjurygg2go browser extension"
HOMEPAGE="https://github.com/wireless-cable/sjurygg2go"
EGIT_REPO_URI="https://github.com/wireless-cable/sjurygg2go.git"
EGIT_SUBMODULES=()
# Only the Rust host. The browser extension is a release asset: the user loads it in the browser.
S="${WORKDIR}/${P}/host"

LICENSE="GPL-3+"
# The licenses of the crates: the list of pycargoebuild for the tag v1.1.1 (sjurygg2go-1.1.1.ebuild).
LICENSE+=" MIT Unicode-3.0"
SLOT="0"
IUSE="test"
RESTRICT="!test? ( test )"

# The host connects to sjuryggd on the session bus and starts sjurygg-gtk. The live host works with a release or a
# live sjurygg. Cargo.lock pins the D-Bus interface of sjurygg, so the user keeps the two packages in step. sjurygg
# before 1.2.0 has known weaknesses in web casts.
RDEPEND=">=media-video/sjurygg-1.2.0"
# tests/host.rs starts a private dbus-daemon.
BDEPEND="test? ( sys-apps/dbus )"

src_unpack() {
	git-r3_src_unpack
	# cargo_live_src_unpack runs cargo fetch in the current folder, so start it in host/.
	pushd "${S}" >/dev/null || die
	cargo_live_src_unpack
	popd >/dev/null || die
	# Without --locked, cargo fetch can resolve the crates again and change Cargo.lock. Then the build would use
	# crates that upstream did not lock. Stop when the lock of the commit changed. git diff passes on a file that git
	# does not track, so check first that the lock is tracked.
	git -C "${S}" ls-files --error-unmatch Cargo.lock >/dev/null || die "the upstream Cargo.lock is not tracked"
	git -C "${S}" diff --quiet -- Cargo.lock || die "the upstream Cargo.lock is out of date"
}

src_prepare() {
	default
	# tests/host.rs puts the socket of its private dbus-daemon below CARGO_TARGET_TMPDIR. Below
	# ${WORKDIR}/${P}/host/target the path is longer than the 107 bytes of a unix socket name, and the bus does not
	# start. ${T} is shorter.
	export CARGO_TARGET_DIR="${T}/target"
}

src_install() {
	# Not cargo_src_install: cargo install ignores Cargo.lock and looks up the git tag of sjurygg-dbus again, which
	# fails offline.
	dobin "$(cargo_target_dir)/sjurygg2go-host"
}

pkg_postinst() {
	elog "sjurygg2go-host is only the native messaging host. Load the browser extension yourself:"
	elog "1. Download sjurygg2go-<version>-chromium.zip (Vivaldi, Chrome) or sjurygg2go-<version>-firefox.zip from"
	elog "   https://github.com/wireless-cable/sjurygg2go/releases and load it in the browser."
	elog "2. Run as your user, for each browser: sjurygg2go-host install --browser <vivaldi|chrome|firefox>"
}
