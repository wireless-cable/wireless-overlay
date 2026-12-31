# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	addr2line@0.27.1
	adler2@2.0.1
	adler32@1.2.0
	aead@0.6.1
	age-core@0.13.0
	age@0.13.0
	alloc-no-stdlib@2.0.4
	alloc-stdlib@0.2.4
	allocator-api2@0.2.22
	android_system_properties@0.1.7
	arc-swap@1.9.5
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.1
	async-io@2.7.0
	async-lock@3.5.0
	async-process@2.6.0
	async-recursion@1.2.0
	async-signal@0.2.15
	async-task@4.8.0
	async-trait@0.1.92
	atomic-waker@1.1.2
	atspi-common@0.14.0
	atspi-connection@0.14.0
	atspi-proxies@0.14.0
	atspi@0.30.0
	autocfg@1.5.2
	backtrace@0.3.77
	base16ct@1.0.0
	base64@0.23.1
	base64ct@1.8.3
	basic-toml@0.1.10
	bech32@0.12.0
	bitflags@2.13.2
	bitstream-io@4.10.0
	block-buffer@0.12.3
	blocking@1.7.0
	brotli-decompressor@5.0.3
	bumpalo@3.20.4
	bytemuck@1.25.2
	byteorder-lite@0.1.0
	byteorder@1.5.1
	cairo-rs@0.22.11
	cairo-sys-rs@0.22.9
	cc@1.15.0
	cfg-expr@0.20.11
	cfg-if@1.0.5
	chacha20@0.10.2
	chacha20poly1305@0.11.0
	chrono@0.4.46
	cipher@0.5.3
	cmov@0.5.4
	cobs@0.3.0
	color_quant@1.1.0
	concurrent-queue@2.5.0
	const-oid@0.10.3
	cookie-factory@0.3.3
	core-foundation-sys@0.8.7
	cpubits@0.1.1
	cpufeatures@0.3.2
	crc32fast@1.5.6
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	crunchy@0.2.4
	crypto-bigint@0.7.12
	crypto-common@0.2.2
	ctutils@0.4.9
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@5.1.0
	dary_heap@0.3.9
	der@0.8.3
	digest@0.11.3
	displaydoc@0.2.7
	document-features@0.2.12
	either@1.19.0
	elliptic-curve@0.14.3
	embedded-io@0.4.0
	embedded-io@0.6.1
	endi@1.1.1
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	enumn@0.1.14
	equivalent@1.0.3
	errno@0.3.15
	event-listener-strategy@0.5.4
	event-listener@5.4.2
	fallible-iterator@0.3.0
	fallible-streaming-iterator@0.1.9
	fast_image_resize@6.2.0
	fastrand@2.5.0
	fax@0.2.7
	fdeflate@0.3.7
	ff@0.14.0
	fiat-crypto@0.3.0
	field-offset@0.3.8
	find-crate@0.6.3
	find-msvc-tools@0.1.18
	flate2@1.1.11
	fluent-bundle@0.16.0
	fluent-langneg@0.13.1
	fluent-syntax@0.12.0
	fluent@0.17.0
	foldhash@0.2.0
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-executor@0.3.34
	futures-io@0.3.34
	futures-lite@2.7.0
	futures-macro@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	futures@0.3.34
	gdk-pixbuf-sys@0.22.9
	gdk-pixbuf@0.22.11
	gdk4-sys@0.11.5
	gdk4@0.11.5
	getrandom@0.4.4
	gif@0.14.2
	gimli@0.34.1
	gio-sys@0.22.11
	gio@0.22.11
	glib-macros@0.22.11
	glib-sys@0.22.11
	glib-unix-sys@0.22.9
	glib-unix@0.22.8
	glib@0.22.11
	glob@0.3.4
	gobject-sys@0.22.9
	graphene-rs@0.22.8
	graphene-sys@0.22.9
	group@0.14.0
	gsk4-sys@0.11.5
	gsk4@0.11.5
	gtk4-macros@0.11.5
	gtk4-sys@0.11.5
	gtk4@0.11.5
	half@2.7.1
	hashbrown@0.16.1
	hashbrown@0.17.2
	hashlink@0.12.3
	heck@0.5.0
	heifer-av1-dec@1.10.0
	heifer-core@1.1.0
	heifer-hevc-dec@1.11.0
	heifer-isobmff@1.11.0
	heifer@1.11.0
	hermit-abi@0.5.3
	hex@0.4.3
	hkdf@0.13.0
	hmac@0.13.0
	hpke@0.15.3
	hybrid-array@0.4.16
	i18n-config@0.4.8
	i18n-embed-fl@0.10.1
	i18n-embed-impl@0.8.4
	i18n-embed@0.16.0
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	image-webp@0.2.5
	image@0.25.10
	indexmap@2.15.0
	inout@0.2.6
	intl-memoizer@0.5.3
	intl_pluralrules@7.0.2
	io_tee@0.1.1
	itertools@0.14.0
	js-sys@0.3.107
	jxl-bitstream@1.1.0
	jxl-coding@1.0.1
	jxl-color@0.11.0
	jxl-frame@0.13.3
	jxl-grid@0.6.2
	jxl-image@0.13.0
	jxl-jbr@0.2.1
	jxl-modular@0.11.3
	jxl-oxide-common@1.0.0
	jxl-oxide@0.12.6
	jxl-render@0.12.4
	jxl-threadpool@1.0.0
	jxl-vardct@0.11.1
	kamadak-exif@0.6.2
	keccak@0.2.4
	kem@0.3.0
	landlock@0.4.8
	lazy_static@1.5.1
	libadwaita-sys@0.9.2
	libadwaita@0.9.2
	libc@0.2.191
	libflate@2.3.3
	libflate_lz77@2.3.0
	libsqlite3-sys@0.41.0
	linux-raw-sys@0.12.1
	litrs@1.1.0
	lock_api@0.4.14
	log@0.4.35
	md5@0.8.1
	memchr@2.8.4
	memmap2@0.9.12
	memoffset@0.9.1
	mime@0.3.18
	mime_guess@2.0.5
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	ml-kem@0.3.8
	module-lattice@0.2.7
	moxcms@0.8.2
	multiversion-macros@0.8.1
	multiversion@0.8.1
	mutate_once@0.1.2
	no_std_io2@0.9.4
	nom@8.0.0
	num-bigint@0.4.8
	num-complex@0.4.6
	num-integer@0.1.47
	num-iter@0.1.46
	num-rational@0.4.2
	num-traits@0.2.19
	num@0.4.3
	num_enum@0.7.6
	num_enum_derive@0.7.6
	object@0.40.0
	once_cell@1.21.4
	ordered-stream@0.2.0
	p256@0.14.0
	p384@0.14.0
	p521@0.14.1
	pango-sys@0.22.11
	pango@0.22.9
	parking@2.2.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	pbkdf2@0.13.0
	pin-project-internal@1.2.0
	pin-project-lite@0.2.19
	pin-project@1.2.0
	piper@0.2.5
	pkcs8@0.11.0
	pkg-config@0.3.34
	png@0.18.1
	polling@3.12.0
	poly1305@0.9.1
	postcard@1.2.0
	primefield@0.14.0
	primeorder@0.14.0
	proc-macro-crate@3.5.0
	proc-macro-error-attr3@3.1.1
	proc-macro-error3@3.1.1
	proc-macro2@1.0.107
	pxfm@0.2.2
	quick-error@2.0.1
	quick-xml@0.42.0
	quote@1.0.47
	r-efi@7.2.0
	rand@0.10.5
	rand_core@0.10.1
	rawler@0.8.0
	rayon-core@1.13.0
	rayon@1.12.0
	redox_syscall@0.5.18
	rle-decode-fast@1.0.3
	rsqlite-vfs@0.2.0
	rusqlite@0.44.0
	rust-embed-impl@8.14.0
	rust-embed-utils@8.14.0
	rust-embed@8.14.0
	rustc-demangle@0.1.28
	rustc-hash@2.1.5
	rustc_version@0.4.1
	rustix@1.1.6
	rustversion@1.0.23
	salsa20@0.11.0
	same-file@1.0.6
	scopeguard@1.2.0
	scrypt@0.12.0
	sec1@0.8.1
	seccompiler@0.5.0
	secrecy@0.10.3
	self_cell@1.3.0
	semver@1.0.28
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_repr@0.1.21
	serde_spanned@0.6.9
	serde_spanned@1.1.3
	sha2@0.11.3
	sha3@0.12.0
	shake@0.1.0
	shlex@2.0.1
	signal-hook-registry@1.4.9
	simd-adler32@0.3.10
	slab@0.4.12
	smallvec@1.16.7
	spki@0.8.1
	sponge-cursor@0.1.0
	sqlite-wasm-rs@0.7.1
	static_assertions@1.1.0
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.119
	syn@3.0.10
	system-deps@7.0.8
	system-deps@9.0.1
	target-features@0.1.6
	target-lexicon@0.13.5
	tempfile@3.27.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.21
	thiserror@1.0.69
	thiserror@2.0.21
	tiff@0.11.3
	tinystr@0.8.5
	tinyvec@1.13.3
	toml@0.5.11
	toml@0.8.23
	toml@1.2.3+spec-1.1.0
	toml_datetime@0.6.11
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.22.27
	toml_edit@0.25.22+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_write@0.1.2
	toml_writer@1.2.0+spec-1.1.0
	tracing-attributes@0.1.32
	tracing-core@0.1.37
	tracing@0.1.45
	turboshake@0.7.1
	type-map@0.5.1
	typenum@1.20.1
	uds_windows@1.2.1
	unic-langid-impl@0.9.6
	unic-langid@0.9.6
	unicase@2.10.0
	unicode-ident@1.0.27
	unicode-normalization@0.1.26
	universal-hash@0.6.1
	uuid@1.29.3
	vcpkg@0.2.15
	version-compare@0.2.2
	walkdir@2.5.1
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	weezl@0.1.12
	winapi-util@0.1.11
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.101.0
	windows-link@0.2.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.101.0
	windows-sys@0.61.2
	winnow@0.7.15
	winnow@1.0.5
	wnaf@0.14.1
	x-wing@0.1.1
	x25519-dalek@3.0.0
	zbus-lockstep-macros@0.5.2
	zbus-lockstep@0.5.2
	zbus@5.19.0
	zbus_macros@5.19.0
	zbus_names@4.3.5
	zbus_xml@5.2.1
	zcheapstr@1.4.0
	zerocopy-derive@0.8.66
	zerocopy@0.8.66
	zerofrom@0.1.8
	zeroize@1.9.2
	zeroize_derive@1.5.0
	zerovec@0.11.9
	zlib-rs@0.6.10
	zune-core@0.5.5
	zune-jpeg@0.5.17
	zvariant@5.15.1
	zvariant_derive@5.15.1
	zvariant_utils@4.2.0
"

RUST_MIN_VER="1.100.0"

inherit cargo optfeature xdg

DESCRIPTION="Photo organizer that opens photos only in a sandbox"
HOMEPAGE="https://github.com/wireless-cable/vernicia"
SRC_URI="
	https://github.com/wireless-cable/vernicia/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0-with-LLVM-exceptions BSD-2 BSD LGPL-2.1 MIT Unicode-3.0
	ZLIB
	|| ( Apache-2.0 GPL-2 )
"
# The crate libsqlite3-sys compiles its bundled SQLite into the program.
LICENSE+=" public-domain"
SLOT="0"
KEYWORDS="~amd64"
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
