# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aho-corasick@1.1.5
	anstream@1.0.1
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anstyle@1.0.15
	anyhow@1.0.105
	asn1-rs-derive@0.6.0
	asn1-rs-impl@0.2.0
	asn1-rs@0.7.2
	async-trait@0.1.92
	atomic-waker@1.1.2
	autocfg@1.5.2
	axum-core@0.5.6
	axum@0.8.9
	base64@0.22.1
	beef@0.5.2
	bitflags@2.13.2
	block-buffer@0.12.3
	block@0.1.6
	borsh@1.9.0
	bumpalo@3.20.4
	bytes@1.12.2
	cairo-rs@0.22.11
	cairo-sys-rs@0.22.9
	cc@1.15.0
	cfg-expr@0.20.11
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	clang-format@0.3.0
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	codespan-reporting@0.11.1
	codespan-reporting@0.13.1
	colorchoice@1.0.6
	const-oid@0.10.3
	convert_case@0.6.0
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	cpufeatures@0.3.2
	crypto-common@0.2.2
	cxx-build@1.0.206
	cxx-gen@0.7.206
	cxx-qt-build@0.10.0
	cxx-qt-gen@0.10.0
	cxx-qt-lib@0.10.0
	cxx-qt-macro@0.10.0
	cxx-qt@0.10.0
	cxx@1.0.206
	cxxbridge-cmd@1.0.206
	cxxbridge-flags@1.0.206
	cxxbridge-macro@1.0.206
	darling@0.24.1
	darling_core@0.24.1
	darling_macro@0.24.1
	data-encoding@2.11.1
	der-parser@10.0.0
	deranged@0.5.9
	digest@0.11.3
	displaydoc@0.2.7
	either@1.19.0
	endi@1.1.1
	equivalent@1.0.3
	errno@0.3.15
	fastrand@2.5.0
	fcast-protocol@0.2.0
	fcast-sender-sdk@0.3.0
	field-offset@0.3.7
	find-msvc-tools@0.1.18
	fixedbitset@0.5.9
	flatbuffers@25.12.19
	flume@0.12.0
	fnv@1.0.7
	foldhash@0.1.5
	foldhash@0.2.0
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-executor@0.3.34
	futures-io@0.3.34
	futures-macro@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	futures@0.3.34
	gdk-pixbuf-sys@0.22.9
	gdk-pixbuf@0.22.11
	gdk4-sys@0.11.5
	gdk4@0.11.5
	getrandom@0.2.17
	getrandom@0.4.4
	gettext-rs@0.8.0
	gettext-sys@0.27.1
	gio-sys@0.22.11
	gio@0.22.11
	glib-macros@0.22.11
	glib-sys@0.22.11
	glib@0.22.11
	gobject-sys@0.22.9
	google-cast-protocol@0.1.0
	graphene-rs@0.22.8
	graphene-sys@0.22.9
	gsk4-sys@0.11.5
	gsk4@0.11.5
	gtk4-macros@0.11.5
	gtk4-sys@0.11.5
	gtk4@0.11.5
	hashbrown@0.15.5
	hashbrown@0.17.2
	heck@0.5.0
	hex@0.4.3
	http-body-util@0.1.5
	http-body@1.1.0
	http-range-header@0.4.2
	http@1.6.0
	httparse@1.10.1
	httpdate@1.0.4
	hybrid-array@0.4.16
	hyper-util@0.1.22
	hyper@1.13.1
	ident_case@1.0.1
	if-addrs@0.15.0
	indexmap@2.15.0
	indoc@2.0.9
	is_terminal_polyfill@1.70.2
	itertools@0.15.0
	itoa@1.0.19
	jobserver@0.1.36
	js-sys@0.3.107
	lazy_static@1.5.1
	libadwaita-sys@0.9.2
	libadwaita@0.9.2
	libc@0.2.191
	link-cplusplus@1.0.12
	linux-raw-sys@0.12.1
	locale_config@0.3.0
	lock_api@0.4.14
	log@0.4.35
	logos-codegen@0.15.1
	logos-codegen@0.16.2
	logos-derive@0.15.1
	logos-derive@0.16.2
	logos@0.15.1
	logos@0.16.2
	malloc_buf@0.0.6
	matchit@0.8.4
	mdns-sd@0.20.3
	memchr@2.8.4
	memoffset@0.9.1
	miette-derive@7.6.0
	miette@7.6.0
	mime@0.3.18
	mime_guess@2.0.5
	minimal-lexical@0.2.1
	mio@1.2.6
	multimap@0.10.1
	nom@7.1.3
	num-bigint@0.4.8
	num-conv@0.2.2
	num-integer@0.1.47
	num-traits@0.2.19
	objc-foundation@0.1.1
	objc@0.2.7
	objc_id@0.1.1
	oid-registry@0.8.1
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	openssl-probe@0.2.2
	ordered-stream@0.2.0
	pango-sys@0.22.11
	pango@0.22.9
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	paste@1.0.15
	percent-encoding@2.3.2
	petgraph@0.8.3
	pin-project-lite@0.2.19
	pkg-config@0.3.34
	powerfmt@0.2.1
	prettyplease@0.3.0
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	prost-build@0.14.6
	prost-derive@0.14.6
	prost-reflect@0.16.5
	prost-types@0.14.6
	prost@0.14.6
	protox-parse@0.9.0
	protox@0.9.1
	qt-build-utils@0.10.0
	quote@1.0.47
	r-efi@7.2.0
	redox_syscall@0.5.18
	regex-automata@0.4.19
	regex-syntax@0.8.12
	regex@1.13.2
	ring@0.17.14
	rustc_version@0.4.1
	rusticata-macros@4.1.0
	rustix@1.1.6
	rustls-native-certs@0.8.5
	rustls-pki-types@1.16.0
	rustls-webpki@0.103.17
	rustls@0.23.49
	rustversion@1.0.23
	schannel@0.1.31
	scopeguard@1.2.0
	scratch@1.0.9
	security-framework-sys@2.17.0
	security-framework@3.7.0
	semver@1.0.28
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	serde_repr@0.1.21
	serde_spanned@1.1.3
	serde_with@3.25.0
	serde_with_macros@3.25.0
	sha2@0.11.3
	sharded-slab@0.1.7
	shlex@2.0.1
	signal-hook-registry@1.4.9
	slab@0.4.12
	smallvec@1.16.7
	smol_str@0.3.7
	socket-pktinfo@0.4.3
	socket2@0.6.7
	spin@0.9.9
	static_assertions@1.1.0
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.119
	syn@3.0.10
	sync_wrapper@1.0.3
	synstructure@0.13.2
	system-deps@7.0.8
	system-deps@9.0.1
	target-lexicon@0.13.5
	temp-dir@0.1.16
	tempfile@3.27.0
	termcolor@1.4.1
	thiserror-impl@1.0.69
	thiserror-impl@2.0.21
	thiserror@1.0.69
	thiserror@2.0.21
	thread_local@1.1.10
	time-core@0.1.9
	time-macros@0.2.32
	time@0.3.55
	tokio-macros@2.7.2
	tokio-rustls@0.26.6
	tokio-stream@0.1.19
	tokio-util@0.7.20
	tokio@1.54.2
	toml@1.2.3+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.25.22+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	tower-http@0.6.11
	tower-layer@0.3.3
	tower-service@0.3.3
	tower@0.5.3
	tracing-attributes@0.1.32
	tracing-core@0.1.37
	tracing-journald@0.3.2
	tracing-subscriber@0.3.24
	tracing@0.1.45
	try-lock@0.2.5
	typenum@1.20.1
	uds_windows@1.2.1
	unicase@2.10.0
	unicode-ident@1.0.27
	unicode-segmentation@1.14.0
	unicode-width@0.1.14
	unicode-width@0.2.3
	untrusted@0.9.0
	utf8parse@0.2.2
	uuid@1.29.3
	valuable@0.1.1
	version-compare@0.2.2
	want@0.3.2
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	which@8.0.7
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.101.0
	windows-link@0.2.1
	windows-sys@0.101.0
	windows-sys@0.52.0
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winnow@1.0.5
	x509-parser@0.17.0
	zbus@6.7.0
	zbus_macros@6.7.0
	zbus_utils@6.2.0
	zcheapstr@1.4.0
	zeroize@1.9.2
	zmij@1.0.23
	zocket@0.2.1
	zruntime@0.2.5
"

RUST_MIN_VER="1.99.0"

inherit cargo xdg

DESCRIPTION="Cast local files from the file manager to Google Cast and FCast devices"
HOMEPAGE="https://github.com/wireless-cable/sjurygg-cast"
SRC_URI="
	https://github.com/wireless-cable/sjurygg-cast/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/sjurygg-cast-${PV}"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD ISC MIT Unicode-3.0
	ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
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

src_compile() {
	# The tag archive has no git history. build.rs takes the commit of the tag v1.2.1 from this variable.
	# Change it with each new version: the short hash of the tag commit.
	export SJURYGG_BUILD_COMMIT=c2e2077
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
