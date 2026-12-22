# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	async-trait@0.1.92
	autocfg@1.5.2
	bitflags@2.13.2
	bumpalo@3.20.4
	bytes@1.12.2
	cfg-if@1.0.5
	displaydoc@0.2.7
	endi@1.1.1
	equivalent@1.0.3
	errno@0.3.15
	fastrand@2.5.0
	form_urlencoded@1.2.3
	futures-core@0.3.34
	futures-io@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.4.4
	hashbrown@0.17.2
	hex@0.4.3
	icu_collections@2.4.0
	icu_locale_core@2.4.0
	icu_normalizer@2.4.0
	icu_normalizer_data@2.4.0
	icu_properties@2.4.0
	icu_properties_data@2.4.0
	icu_provider@2.4.0
	idna@1.1.0
	idna_adapter@1.2.2
	indexmap@2.15.0
	itoa@1.0.19
	js-sys@0.3.107
	libc@0.2.191
	linux-raw-sys@0.12.1
	litemap@0.8.3
	memchr@2.8.4
	memoffset@0.9.1
	mio@1.2.6
	once_cell@1.21.4
	ordered-stream@0.2.0
	percent-encoding@2.3.2
	pin-project-lite@0.2.19
	potential_utf@0.1.6
	proc-macro2@1.0.107
	quote@1.0.47
	r-efi@7.2.0
	rustix@1.1.6
	rustversion@1.0.23
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	serde_repr@0.1.21
	serde_spanned@1.1.3
	signal-hook-registry@1.4.9
	slab@0.4.12
	smallvec@1.16.7
	socket2@0.6.7
	stable_deref_trait@1.2.1
	syn@3.0.10
	synstructure@0.14.0
	tempfile@3.27.0
	thiserror-impl@2.0.21
	thiserror@2.0.21
	tinystr@0.8.5
	tokio-macros@2.7.2
	tokio@1.54.2
	toml@1.2.3+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	uds_windows@1.2.1
	unicode-ident@1.0.27
	url@2.5.9
	utf8_iter@1.1.0
	utf_types@1.0.0
	uuid@1.29.3
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	windows-link@0.2.1
	windows-sys@0.61.2
	winnow@1.0.5
	writeable@0.6.4
	yoke-derive@0.8.4
	yoke@0.8.4
	zbus@6.7.0
	zbus_macros@6.7.0
	zbus_utils@6.2.0
	zcheapstr@1.4.0
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zerotrie@0.2.5
	zerovec-derive@0.11.7
	zerovec@0.11.9
	zmij@1.0.23
	zocket@0.2.1
	zruntime@0.2.5
"
declare -A GIT_CRATES=(
	[sjurygg-core]='https://github.com/wireless-cable/sjurygg-cast;8706970f9959e57944364fd1bb325cb2fe4d72d3;sjurygg-cast-%commit%/crates/sjurygg-core'
	[sjurygg-dbus]='https://github.com/wireless-cable/sjurygg-cast;8706970f9959e57944364fd1bb325cb2fe4d72d3;sjurygg-cast-%commit%/crates/sjurygg-dbus'
	[sjurygg-win]='https://github.com/wireless-cable/sjurygg-cast;8706970f9959e57944364fd1bb325cb2fe4d72d3;sjurygg-cast-%commit%/crates/sjurygg-win'
)

RUST_MIN_VER="1.99.0"

inherit cargo

DESCRIPTION="Native messaging host of the sjurygg2go browser extension"
HOMEPAGE="https://github.com/wireless-cable/sjurygg2go"
SRC_URI="
	https://github.com/wireless-cable/sjurygg2go/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"
# Only the Rust host. The browser extension is a release asset: the user loads it in the browser.
S="${WORKDIR}/sjurygg2go-${PV}/host"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# The host connects to sjuryggd on the session bus and starts sjurygg-gtk. Cargo.lock pins the D-Bus interface of a
# sjurygg release, so a live sjurygg is not a match. sjurygg before 1.2.0 has known weaknesses in web casts.
RDEPEND="
	>=media-video/sjurygg-1.2.0
	<media-video/sjurygg-9999
"
# tests/host.rs starts a private dbus-daemon.
BDEPEND="test? ( sys-apps/dbus )"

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
