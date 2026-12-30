# wireless overlay — Requirements Specification

The Gentoo overlay `wireless` gives Gentoo users the ebuilds of the wireless-cable projects. Users sync it with git.
The overlay holds ebuilds, metadata and the tools that check them.

| | |
|---|---|
| **Language** | Ebuilds (bash, EAPI 8) and metadata.xml. Tools in POSIX sh, Python 3 or gawk (see REQ-ARC-001) |
| **Licence** | GPL-2 for the overlay content |
| **Repository** | `github.com/wireless-cable/wireless-overlay` (public), the private development repository |
| **Platforms** | Gentoo `~amd64`. arm64 is not in the first release: it cannot be tested on the build machine. |
| **Keywords** | MUST / MUST NOT / SHOULD / MAY per RFC 2119 |

## Contents

<!-- TOC -->
- [1. How to read this document](#1-how-to-read-this-document)
  - [1.1 Requirement format](#11-requirement-format)
  - [1.2 Areas](#12-areas)
- [2. Product goal](#2-product-goal)
  - [2.1 Scope of the overlay](#21-scope-of-the-overlay)
  - [2.2 Non-goals of the first release](#22-non-goals-of-the-first-release)
- [3. Architecture and platform](#3-architecture-and-platform)
- [4. Overlay layout and metadata](#4-overlay-layout-and-metadata)
- [5. Packages](#5-packages)
  - [5.1 sjurygg-cast](#51-sjurygg-cast)
  - [5.2 sjurygg2go](#52-sjurygg2go)
  - [5.3 vernicia](#53-vernicia)
  - [5.4 ghostviews (later release)](#54-ghostviews-later-release)
- [6. Versions of an ebuild](#6-versions-of-an-ebuild)
- [7. Public export](#7-public-export)
- [8. Trust boundaries](#8-trust-boundaries)
- [9. Test strategy](#9-test-strategy)
<!-- /TOC -->

## 1. How to read this document

### 1.1 Requirement format

Each requirement has a stable identifier `REQ-<AREA>-<NNN>`. An identifier is never reused or renumbered.
Section numbers can change. Requirement identifiers do not change.

> **REQ-XXX-000 (MUST)** — Short title.
> **Requirement:** what the overlay must do.
> **Acceptance:** the observable criteria that decide pass or fail.
> **Tests:** the test identifiers. A test that does not exist yet has the prefix `(planned)`.

Every MUST and MUST NOT has an Acceptance line. A block can also have a `**Rationale:**` line.

Numbers come in blocks of ten for each sub-topic. A withdrawn requirement keeps its number and has the mark
`withdrawn`, with the reason.

Test identifiers:

| Form | Meaning |
|---|---|
| `UT-<AREA>-<NNN>` | Static test: `pkgcheck` or a script, in the container, no network |
| `IT-<AREA>-<NNN>` | Build test: `emerge` in the gate container |
| `MV-<AREA>-<NNN>` | Manual check by the owner on the host, with the date and the person who did it |

This project has no device tests (`DT-`) and no user interface.

### 1.2 Areas

| Prefix | Area |
|---|---|
| `ARC` | Architecture and platform |
| `OVL` | Overlay layout and metadata |
| `PKG` | Packages |
| `VER` | Versions of an ebuild |
| `PUB` | Public export |
| `SEC` | Trust boundaries |
| `TST` | Test strategy |

## 2. Product goal

A Gentoo user adds the overlay `wireless` and installs a wireless-cable project with `emerge`. The user receives a
release version, or the live version of the newest source.

### 2.1 Scope of the overlay

- The overlay layout, with `repo_name` `wireless`.
- The package `media-video/sjurygg`, moved from the overlay `sjurygg`.
- The package `media-video/sjurygg2go`.
- The package `media-gfx/vernicia`.
- The ebuilds of `media-video/sjurygg`: one for each release, and 9999. Exception: the overlay has no 1.1.0 ebuild
  and no 1.2.0 ebuild, because these releases have known weaknesses that 1.2.1 fixes.
- The ebuilds of `media-video/sjurygg2go`: one for each release, and 9999. Exception: the overlay has no 1.1.0, 1.1.1,
  1.1.2 or 1.1.3 ebuild, because these releases have known weaknesses that 1.1.4 fixes.
- The ebuilds of `media-gfx/vernicia`: one for each release, and 9999. Exception: the overlay has no 0.1.0 ebuild,
  because a kill during the first start can block a new library. It has no 0.1.1 ebuild, because a second `Delete` can
  move another photo to the trash. It has no 0.1.2 ebuild, because this release has a crate that its author withdrew.
  0.2.0 has none of these faults.
- When a package has a newer release at the time of the first publish, also the ebuild of that release. The
  overlay has no 1.0.0 ebuild of `media-video/sjurygg` and `media-video/sjurygg2go`.
- The public export to `wireless-cable/wireless-overlay`, with a `pkgcheck` GitHub Action.

### 2.2 Non-goals of the first release

- Keyword `arm64` or any keyword other than `~amd64`. Stable keywords (`amd64`) are also out.
- A user interface.
- The package ghostviews. It comes in a later release, when that project has a release (REQ-PKG-030).
- Binary packages and a Portage binhost.
- Eclasses, profiles or news items of the overlay.

## 3. Architecture and platform

> **REQ-ARC-001 (MUST)** — Languages.
> **Requirement:** Ebuilds MUST be bash with `EAPI=8`. Tools MUST be POSIX sh, Python 3 or gawk. Two exceptions:
> `tools/Containerfile` and the fixtures in `tools/tests/fixtures/`.
> **Acceptance:** Each `*.ebuild` has the line `EAPI=8`. Each file in `tools/` is a `.sh`, a `.py` or an `.awk` file.
> Two exceptions: `tools/Containerfile` (the gate image, AD-1) and the files in `tools/tests/fixtures/` (the fixture
> ebuilds and metadata of the gate controls).
> **Tests:** UT-ARC-001 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-ARC-002 (MUST)** — Keywords.
> **Requirement:** A release ebuild MUST have `KEYWORDS="~amd64"` and no other keyword.
> **Acceptance:** `grep -h '^KEYWORDS=' */*/*.ebuild` on the release ebuilds (the files that do not match
> `*-9999.ebuild`) gives only `KEYWORDS="~amd64"`.
> **Rationale:** arm64 does not run in a container on the build machine, so the team cannot test it.
> **Tests:** UT-ARC-002 (`tools/check-keywords.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-ARC-003 (MUST NOT)** — Stable keywords.
> **Requirement:** An ebuild MUST NOT have a stable keyword (`amd64` without `~`).
> **Acceptance:** No `KEYWORDS` line has a word without the leading `~`.
> **Tests:** UT-ARC-003 (`tools/check-keywords.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-ARC-004 (SHOULD)** — Gentoo conventions.
> **Requirement:** An ebuild SHOULD use the eclasses of the Gentoo repository for the build system of the package.
> **Acceptance:** A review finds no hand-written build step that an eclass function covers.
> **Tests:** none (review)

## 4. Overlay layout and metadata

> **REQ-OVL-001 (MUST)** — Repository name.
> **Requirement:** The file `profiles/repo_name` MUST hold the single line `wireless`.
> **Acceptance:** `cat profiles/repo_name` prints `wireless`.
> **Tests:** UT-OVL-001 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-OVL-002 (MUST)** — Layout file.
> **Requirement:** The file `metadata/layout.conf` MUST set `masters = gentoo` and `thin-manifests = true`.
> **Acceptance:** `pkgcheck scan` reports no error about the layout. Both settings are in the file.
> **Tests:** UT-OVL-002 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-OVL-003 (MUST)** — Package metadata.
> **Requirement:** Each package directory MUST have a valid `metadata.xml` with the upstream `remote-id` and the
> maintainer Cable Wireless, `174428667+wireless-cable@users.noreply.github.com`.
> **Acceptance:** `pkgcheck scan` reports no error or warning about `metadata.xml`.
> **Tests:** UT-OVL-003 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-OVL-004 (MUST)** — Licence of the overlay.
> **Requirement:** The overlay content MUST have the licence GPL-2. Each ebuild MUST have the standard Gentoo
> header of two lines. Line 1 is `# Copyright <years> Gentoo Authors`. Line 2 is
> `# Distributed under the terms of the GNU General Public License v2`.
> **Acceptance:** The top of the tree has a licence file with GPL-2. `head -2` of each ebuild shows the two lines.
> **Rationale:** The `pkgcheck` run of milestone M0 shows that this header passes.
> **Tests:** UT-OVL-004 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-OVL-005 (MUST)** — Licence of the package.
> **Requirement:** The `LICENSE` variable of an ebuild MUST name the upstream licence of the packaged software and
> the licence of each bundled crate. The licences of the crates come from `pycargoebuild` or `cargo-license`.
> **Acceptance:** The `LICENSE` of the ebuild holds the upstream licence and the licence of each crate in
> `Cargo.lock`. `pkgcheck scan` reports no licence error.
> **Tests:** (planned) UT-OVL-005

## 5. Packages

### 5.1 sjurygg-cast

> **REQ-PKG-001 (MUST)** — Package media-video/sjurygg.
> **Requirement:** The overlay MUST have the package `media-video/sjurygg`. It installs the software of the repository
> `wireless-cable/sjurygg-cast`: the daemon, the command line and the file-manager integration.
> **Acceptance:** `emerge -p media-video/sjurygg::wireless` resolves in the gate container. After the install, the program `sjurygg` runs and prints its help.
> **Tests:** (planned) IT-PKG-001, (planned) MV-PKG-001

> **REQ-PKG-002 (MUST)** — Move from the overlay sjurygg.
> **Requirement:** The ebuild MUST come from `packaging/gentoo` of the sjurygg-cast project (`media-video/sjurygg`). The
> history of the change MUST show the move. The USE flags `kde` and `nautilus` MUST stay.
> **Acceptance:** The ebuild has the USE flags `kde` and `nautilus` and the same dependencies as the old ebuild, or
> the commit message lists each difference. The commit message names the source of the move: the in-tree overlay of
> the sjurygg-cast project. `git log --format=%B -- media-video/sjurygg` shows it.
> **Tests:** UT-PKG-001 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-PKG-003 (MUST)** — Migration of users of the old overlay.
> **Requirement:** The release notes of the overlay MUST give a user of the overlay `sjurygg` the steps to move to
> `wireless`. The steps: remove the old repository, add `wireless`, and emerge the package again. The package name
> `media-video/sjurygg` does not change.
> **Acceptance:** `README.md` has a section with the steps. The owner runs the steps on the host (MV-PKG-002). The owner
> changes the `repos.conf` of the user by hand in this check. Then `emerge -pv media-video/sjurygg::wireless` shows the
> package from `wireless`.
> **Tests:** (planned) MV-PKG-002

> **REQ-PKG-004 (MUST)** — Retire the old overlay.
> **Requirement:** After the first public release of `wireless`, the sjurygg-cast project MUST remove its in-tree
> overlay `packaging/gentoo`, or replace it with a pointer to `wireless`. A package MUST NOT have an ebuild in two
> overlays that a user syncs. The orchestrator of this project asks the orchestrator of the sjurygg-cast project to do
> this.
> **Acceptance:** The public repository `wireless-cable/sjurygg-cast` holds no `*.ebuild` file, because users sync that
> tree. The sjurygg-cast project makes this change, not this project.
> **Tests:** (planned) MV-PKG-004

> **REQ-PKG-005 (withdrawn)** — Two overlays for one package.
> Withdrawn: merged into REQ-PKG-004. The number stays reserved.

> **REQ-PKG-006 (MUST)** — Tests of media-video/sjurygg.
> **Requirement:** Each ebuild of `media-video/sjurygg` MUST have `RESTRICT="test"`. The upstream project runs the
> tests.
> **Acceptance:** `grep -q '^RESTRICT="test"'` succeeds on each `sjurygg` ebuild.
> **Tests:** UT-PKG-002 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

### 5.2 sjurygg2go

> **REQ-PKG-010 (MUST)** — Package media-video/sjurygg2go.
> **Requirement:** The overlay MUST have the package `media-video/sjurygg2go`. The ebuild builds only the Rust host
> (`host/Cargo.toml`) of the repository `wireless-cable/sjurygg2go` and installs `sjurygg2go-host`. It MUST NOT run
> an npm build. The git crate `sjurygg-dbus` comes from `wireless-cable/sjurygg-cast` through `GIT_CRATES`.
> **Acceptance:** `emerge -p media-video/sjurygg2go::wireless` resolves in the gate container. After the install, the program
> `sjurygg2go-host` is in the `PATH`. The ebuild has no `npm` call and has `GIT_CRATES` with the URL of
> `wireless-cable/sjurygg-cast`.
> **Tests:** (planned) IT-PKG-010, (planned) MV-PKG-010

> **REQ-PKG-011 (MUST)** — Dependency on sjurygg-cast.
> **Requirement:** The ebuild MUST have a runtime dependency on `media-video/sjurygg` 1.2.1 or later. The host connects
> to the daemon `sjuryggd`. The versions before 1.2.1 have weaknesses that 1.2.1 fixes.
> **Acceptance:** `RDEPEND` of the ebuild has `>=media-video/sjurygg-1.2.1`. The test finds the package name. A review
> checks the version.
> **Tests:** UT-PKG-011 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-PKG-012 (MUST)** — Browser extension.
> **Requirement:** The ebuild MUST NOT install a browser extension. `pkg_postinst` MUST tell the user to load the
> `-chromium.zip` or `-firefox.zip` release asset and to run `sjurygg2go-host install --browser <b>`.
> **Acceptance:** The ebuild installs no extension file. `pkg_postinst` has an `elog` with both steps. The `elog` text is in
> the output of `emerge` in the gate container (not `--quiet`).
> **Tests:** (planned) IT-PKG-012

### 5.3 vernicia

> **REQ-PKG-020 (MUST)** — Package media-gfx/vernicia.
> **Requirement:** The overlay MUST have the package `media-gfx/vernicia`. It builds only `vernicia` and
> `vernicia-helper` of the repository `wireless-cable/vernicia`, with the default features. The USE flag `vault` (on by
> default) builds `vernicia` with the feature `vault`. The USE flag `heif` (on by default) builds `vernicia-helper` with
> the feature `heic`. The package has only the live ebuild until upstream has a release tag.
> **Acceptance:** `sh tools/gate-container.sh emerge` builds and installs both programs in `/usr/bin`, and
> `vernicia --help` exits 0. A build with `USE=-vault` and a build with `USE=-heif` also pass. The ebuild
> does not turn on the features `it`, `uitest`, `perf` or `locked-pictures`.
> **Tests:** IT-PKG-020, (planned) MV-PKG-020

> **REQ-PKG-021 (MUST)** — Tests of media-gfx/vernicia.
> **Requirement:** Each ebuild of `media-gfx/vernicia` MUST have `RESTRICT="test"`. The upstream project runs the tests.
> **Acceptance:** `grep -q '^RESTRICT="test"'` succeeds on each ebuild.
> **Tests:** (planned) UT-PKG-021

### 5.4 ghostviews (later release)

> **REQ-PKG-030 (MAY)** — Package ghostviews.
> **Requirement:** Release: later. The overlay MAY have the package ghostviews, when the project ghostviews has a
> release tag.
> **Acceptance:** Not applicable to the first release. The first release of the overlay does not hold a ghostviews
> ebuild.
> **Tests:** none

## 6. Versions of an ebuild

> **REQ-VER-001 (MUST)** — Release ebuild.
> **Requirement:** For each release tag of a package that the overlay ships, the overlay MUST have one ebuild with the
> version of the tag. The ebuild builds from source. `SRC_URI` holds the tag archive from
> `https://github.com/wireless-cable/` and the crates (`CRATES`). It SHOULD rename the tag archive with
> `-> ${P}.tar.gz`. There are three exceptions. The overlay has no 1.0.0 ebuild of `media-video/sjurygg` and
> `media-video/sjurygg2go`. With the approval of the owner, the overlay has no ebuild for a release with a known
> weakness that a newer release fixes. For this reason, it has no 1.1.0 ebuild and no 1.2.0 ebuild of
> `media-video/sjurygg`, and no 1.1.0, 1.1.1, 1.1.2 or 1.1.3 ebuild of `media-video/sjurygg2go`. With the
> approval of the owner, the overlay has no 0.1.0, 0.1.1 or 0.1.2 ebuild of `media-gfx/vernicia`. These releases
> have faults that 0.2.0 does not have.
> **Acceptance:** The version of the ebuild equals the tag without the leading `v`. A revision (`-r1`) is not part
> of this comparison. `SRC_URI` names the tag archive. Each package has the ebuild of its newest release. No
> `sjurygg-1.0.0.ebuild` and no `sjurygg2go-1.0.0.ebuild` exists. No ebuild, with or without a revision, exists for
> `sjurygg` 1.1.0 and 1.2.0, for `sjurygg2go` 1.1.0, 1.1.1, 1.1.2 and 1.1.3, and for `vernicia` 0.1.0,
> 0.1.1 and 0.1.2.
> **Tests:** UT-VER-001 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-VER-002 (MUST)** — Manifest checksums.
> **Requirement:** With thin manifests, each package MUST have one `Manifest` with a `DIST` entry for each distfile of
> each release ebuild. The `Manifest` MUST come from `pkgdev manifest` in the container.
> **Acceptance:** `pkgcheck scan` reports no Manifest error. The build check of REQ-TST-002 downloads and checks each
> checksum.
> **Tests:** UT-VER-002 (`pkgcheck scan`, run by `sh tools/gate-container.sh pkgcheck`, and the controls of `sh tools/tests/gate-controls.sh`)

> **REQ-VER-003 (MUST)** — Live ebuild.
> **Requirement:** Each package MUST have one live ebuild with the version `9999`. It builds the newest source from
> the git repository of the project. It MUST set `EGIT_SUBMODULES=()`.
> **Acceptance:** The file `<package>-9999.ebuild` exists and inherits `git-r3`. `grep -q '^EGIT_SUBMODULES=()'`
> succeeds on it.
> **Tests:** UT-VER-003 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-VER-004 (MUST NOT)** — Keywords on the live ebuild.
> **Requirement:** The live ebuild MUST NOT have a keyword. `KEYWORDS` MUST be empty or not set.
> **Acceptance:** The file has no `KEYWORDS` line, or the value is empty.
> **Tests:** UT-VER-004 (`tools/check-keywords.py`, run by `sh tools/gate-container.sh pkgcheck`)

> **REQ-VER-005 (SHOULD)** — New tag.
> **Requirement:** The team SHOULD find each upstream release tag that has no ebuild with the command
> `tools/gate-container.sh upstream`, at least once each week.
> **Acceptance:** The command lists a tag that has no ebuild. After the ebuild lands, the list is empty. The command
> lists only the tags that are newer than the newest release ebuild of the package, because the first release has no
> 1.0.0 ebuild.
> **Tests:** none

> **REQ-VER-006 (MUST NOT)** — Change of a DIST entry.
> **Requirement:** A `DIST` entry that is on `main` MUST NOT change. One exception: a new `DIST` line for the same
> file name is allowed only when `git archive` of the same commit reproduces the new bytes. The commit message
> shows the proof, and a review checks it.
> **Acceptance:** A static check finds no changed `DIST` line against `main`. The check runs on the host with git,
> because it needs the history of `main`. A new `DIST` line can be added. A `DIST` line can be removed only together
> with the last ebuild that uses it. Only a change of an existing line fails. A planted change fails the check
> (control). `tools/check-dist.py` does not know the exception: it fails on each changed line, also on each later
> commit. So the team changes the tool before such a line lands.
> **Rationale:** An upstream tag can move. A new upstream state needs a new tag and a new ebuild version. The same
> commit gives the same source, also when the bytes of its archive change.
> **Tests:** UT-VER-006 (`tools/check-dist.py`)

## 7. Public export

> **REQ-PUB-001 (MUST)** — Public repository.
> **Requirement:** The overlay MUST be public at `github.com/wireless-cable/wireless-overlay`. Users MUST be able to
> sync it with git.
> **Acceptance:** `git ls-remote https://github.com/wireless-cable/wireless-overlay` works with no login.
> **Tests:** (planned) MV-PUB-001

> **REQ-PUB-002 (MUST)** — Signed commits and identity.
> **Requirement:** Each commit in the public repository MUST have a valid signature. The author MUST be
> Cable Wireless, `174428667+wireless-cable@users.noreply.github.com`.
> **Acceptance:** Before the push, `git verify-commit` (or `git log --show-signature`) on each commit of the exported
> tree reports a good signature of the key `104FBF453424E3BF`. The check imports the public key in a private
> `GNUPGHOME`. `git log --format=%ae` shows this address for each commit.
> **Tests:** UT-PUB-002 (`sh tools/tests/export/run.sh`)

> **REQ-PUB-003 (MUST)** — Owner approval.
> **Requirement:** The orchestrator MUST NOT push to the public repository before the owner approves that publish.
> **Acceptance:** Each publish has an approval comment of the owner in the issue of that publish. The comment has no
> `[orchestrator]` mark and names the development commit (AD-11).
> **Tests:** none (process)

> **REQ-PUB-004 (MUST)** — Export tool.
> **Requirement:** The public tree MUST come from `tools/export-public.py`, and `tools/public-guard.py` MUST pass
> before each push (see REQ-SEC-030).
> **Acceptance:** `python3 -I tools/public-guard.py` exits 0 on the tree to publish. The exported tree has only the
> paths of the allow list of AD-6: `profiles/`, `metadata/`, the package folders, `README.md`, the licence file,
> `.github/`, `REQUIREMENTS.md` and `ARCHITECTURE.md`. A planted file outside the list is not in the export (control).
> **Tests:** UT-PUB-004 (`sh tools/tests/export/run.sh`)

> **REQ-PUB-005 (MUST)** — Action in the public repository.
> **Requirement:** The public repository MUST have a GitHub Action that runs `pkgcheck scan`. The private development
> repository MUST NOT run GitHub Actions.
> **Acceptance:** The public repository has `.github/workflows/` with the `pkgcheck` job. A grep of
> `.github/workflows/*.yml` shows these rules. The triggers are only `push` and `pull_request`, never
> `pull_request_target`, `workflow_run` or `issue_comment`. The top level has `permissions: contents: read`. Each
> checkout has `persist-credentials: false`. The files hold no secret and no self-hosted runner. The Actions setting of
> the private development repository is off.
> **Tests:** UT-PUB-005 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`), (planned) MV-PUB-005

> **REQ-PUB-006 (MUST)** — Pinned actions and container images.
> **Requirement:** Each action in a workflow MUST be pinned to a commit SHA, with the version in a comment. Each container
> image in a workflow MUST be pinned by digest, with its tag.
> **Acceptance:** Each `uses:` line has `@<40 hex digits> # v<version>`. Each image has the form
> `<name>:<tag>@sha256:<64 hex digits>`.
> **Tests:** UT-PUB-006 (`tools/check-tree.py`, run by `sh tools/gate-container.sh pkgcheck`) for the actions. A review for
> the images.

> **REQ-PUB-007 (MUST)** — No merge in the public repository.
> **Requirement:** Nobody merges a pull request in the public repository. A contribution comes in as a patch and passes
> the gate. The public `main` MUST have branch protection: no force push and no deletion. It MUST also have the rule
> "require linear history". GitHub keeps a minimum of one merge method on, so only the merge commit stays on, and the rule
> refuses a merge commit.
> **Acceptance:** The branch protection settings and the ruleset of the public repository show this. The command
> `gh api repos/wireless-cable/wireless-overlay -q '[.allow_merge_commit,.allow_squash_merge,.allow_rebase_merge]'`
> gives `[true,false,false]`. The command `gh api repos/wireless-cable/wireless-overlay/rules/branches/main -q '.[].type'`
> gives `required_linear_history`. The branch protection has no "require a pull request" rule, because the export pushes to
> `main`. A contribution as a patch has the review of REQ-SEC-011.
> **Tests:** (planned) MV-PUB-007

> **REQ-PUB-008 (SHOULD)** — Trust note for live ebuilds.
> **Requirement:** `README.md` SHOULD say that a live `-9999` ebuild trusts the upstream repository at build time. It
> SHOULD give the fingerprint of the signing key and the `repos.conf` options for the signature check of git sync.
> Milestone M0 checks the names of the options.
> **Acceptance:** `README.md` has the statement, the fingerprint and the options.
> **Tests:** none (review)

## 8. Trust boundaries

> **REQ-SEC-001 (MUST)** — Sources only from wireless-cable (B1).
> **Requirement:** Each `SRC_URI`, `EGIT_REPO_URI` and `GIT_CRATES` URL MUST point to a repository or a release of
> the organisation `wireless-cable`. One exception: the crate downloads of the cargo eclass come from crates.io
> (`https://crates.io/` and `https://static.crates.io/`). This covers `CRATES` and the `cargo fetch` of a live
> `-9999` ebuild. Each distfile of a release ebuild, crates included, MUST have a checksum in the `Manifest`. The
> crates of a live ebuild have no `Manifest` entry. `Cargo.lock` checks them when upstream keeps it in sync.
> Each live ebuild stops when `cargo fetch` would change the upstream `Cargo.lock`, or when the lock is not tracked.
> Limit: the ebuild trusts the lock of the upstream `HEAD`.
> **Acceptance:** The check reads the `SRC_URI` metadata through the Portage API in a gate container. It downloads
> nothing. It fails when the tree has a metadata cache, so Portage sources each ebuild. Each URL starts with
> `https://github.com/wireless-cable/`, `https://crates.io/` or `https://static.crates.io/`, and its path has no `/../`,
> `/./`, `%`, `?`, `#` or `@`. `pkgcheck scan` reports no Manifest error. `EGIT_REPO_URI` is not metadata. So the check
> reads the text of each live ebuild, and of each ebuild that inherits `git-r3` or has the word. `EGIT_REPO_URI` is one
> line `EGIT_REPO_URI="https://github.com/wireless-cable/<name>.git"`. The check refuses the other git-r3 repository
> words: `EGIT_MIRROR_URI`, `EGIT_OVERRIDE_`, `git-r3_fetch` or `git-r3_checkout` with an argument, and a line with
> `EGIT` that ends with a backslash. Before `cargo fetch` of a live ebuild and before `pycargoebuild` of
> `tools/gate-container.sh crates`, `tools/cargo-sources.py` refuses a `Cargo.toml` or `Cargo.lock` that names a git
> source or a registry other than crates.io and `https://github.com/wireless-cable/`. The fetch container gives
> `--locked` to cargo. The check does not read a path dependency outside the checkout: the B2 review covers it. A planted URL on another host
> fails each check (control).
> **Tests:** UT-SEC-001 (`tools/check-src-uri.py`, run by `sh tools/gate-container.sh pkgcheck`, and
> `tools/cargo-sources.py`)

> **REQ-SEC-002 (MUST NOT)** — Other sources.
> **Requirement:** An ebuild MUST NOT download code or data from a host or an organisation that is not in REQ-SEC-001.
> This also applies to package-manager downloads of the build. A git crate (`GIT_CRATES`) MUST come from
> `wireless-cable`.
> **Acceptance:** A review of the build steps finds no download except the ones that REQ-SEC-010 allows.
> **Tests:** none (review)
> **Rationale:** The Rust build needs crates. Portage downloads the crates of a release ebuild in the fetch phase, and
> each has a `Manifest` checksum. A live ebuild downloads its crates in `src_unpack`.

> **REQ-SEC-010 (MUST NOT)** — No network outside the fetch phase and src_unpack (B2).
> **Requirement:** An ebuild MUST NOT use the network in any phase except the fetch phase and `src_unpack`. Portage
> downloads each `SRC_URI` distfile in the fetch phase, before `src_unpack`. A live `-9999` ebuild runs `git-r3` and
> `cargo_live_src_unpack` in `src_unpack`. An ebuild MUST NOT run a downloaded script. A downloaded
> script is a script that a build phase fetches. A script in a source with a checksum passes, for example
> `packaging/stage.sh` of the sjurygg tag archive.
> A script in the git checkout of a live ebuild also passes, without a checksum. A live ebuild trusts the upstream
> repository at the time of the build (REQ-PUB-008).
> **Acceptance:** The build container of the gate runs with `--network none` and the `emerge` passes. A planted
> download in a build phase fails (control). A review finds no `curl`, `wget`, `git clone` or crate download outside
> `src_unpack`.
> **Rationale:** The gate isolates the network with two containers: a fetch container and a build container. The
> Portage turns `network-sandbox` off with a warning when the unshare fails. M0 shows this in the container.
> **Tests:** (planned) IT-SEC-010

> **REQ-SEC-011 (MUST)** — Review of ebuild code.
> **Requirement:** Each change to an `*.ebuild`, `eclass/` or `*/*/files/` MUST have a review before it lands,
> because this code runs as root on the system of the user.
> **Acceptance:** The merge record of the change has a review.
> **Tests:** none (process)

> **REQ-SEC-012 (MUST NOT)** — Root actions outside the image.
> **Requirement:** In the `src_*` phases, an ebuild MUST NOT change a file outside `${D}`, `${T}` and `${WORKDIR}`.
> The `pkg_*` phases run on the live root. They MUST NOT change a file outside what the package owns.
> **Acceptance:** A review finds no such write. For the `src_*` phases, the Portage sandbox in the gate container
> stops an `emerge` that writes outside these paths, so a sandbox violation fails the gate. The `pkg_*` phases have a
> review only.
> **Tests:** none (review)

> **REQ-SEC-030 (MUST NOT)** — No private term in the public tree (B3).
> **Requirement:** The public tree MUST NOT hold a private term. Private terms are: the name of a private repository, a local path, a
> key, a token and the name of a person.
> **Acceptance:** `python3 -I tools/public-guard.py` exits 0. A planted term makes the guard exit with a value other
> than 0 (control). With no term file or an empty term file, the guard exits with a value other than 0. The guard also
> checks the commit message of the export.
> **Tests:** UT-SEC-030 (`sh tools/tests/export/run.sh`)

## 9. Test strategy

> **REQ-TST-001 (MUST)** — Static check.
> **Requirement:** `pkgcheck scan --exit error` on the full overlay MUST exit 0 before each merge.
> **Acceptance:** `sh tools/gate-container.sh pkgcheck` exits 0.
> **Tests:** UT-TST-001 (`sh tools/gate-container.sh pkgcheck`)

> **REQ-TST-002 (MUST)** — Build check.
> **Requirement:** For each ebuild that changed against `main`, `emerge --oneshot` with `FEATURES=test` MUST pass in new
> rootless podman containers of the gate image (from `gentoo/stage3`). The gate image accepts `~amd64` and `**` for
> `*/*::wireless` only, so that the live ebuilds build. One exception: `dev-lang/rust-bin` in the version that an ebuild
> of `::wireless` needs, when `::gentoo` has it only as `~amd64`. The static checks UT-ARC-002, UT-ARC-003 and UT-VER-004 hold the
> keywords of the tree, and no release ebuild depends on a live ebuild. The dependencies come as stable binary packages
> from the Gentoo binhost, with a signature check. A dependency with no matching binary package builds from the Manifest-pinned source of the snapshot. Each `emerge -p` line of this document means this setting. A live
> `-9999` ebuild builds only when its upstream repository is reachable. The ebuild of `media-video/sjurygg` has
> `RESTRICT="test"` (REQ-PKG-006). For this package the build check proves the build only. The build MUST also pass with
> each non-default USE setting that `use_builds` in `tools/gate-container.sh` lists for the package, for example
> `media-video/sjurygg[kde]`.
> **Acceptance:** `sh tools/gate-container.sh emerge` exits 0.
> **Tests:** (planned) IT-TST-001

> **REQ-TST-003 (MUST NOT)** — Host install by the team.
> **Requirement:** The team MUST NOT run `emerge` as root on the host. A build MUST NOT write to `/var/db/pkg` of the
> host.
> **Acceptance:** `tools/gate-container.sh` runs rootless podman only: root in a container maps to the uid of the user,
> never to root of the host. It mounts no host `/var/db` and no host `/`, uses no `--privileged` and no
> `--userns=host`, and starts each container with `--rm`. The check of the script shows this.
> **Tests:** UT-TST-003 (`tools/check-gate-wall.py`)

> **REQ-TST-006 (MUST)** — Container wall.
> **Requirement:** The gate containers MUST keep the wall of B4. They MUST run with rootless podman. The build
> container MUST have `--network none`, `EVCS_OFFLINE=1` and the distfiles volume read-only.
> **Acceptance:** A check of `tools/gate-container.sh` rejects each of these items:
> - `--privileged` and `--cap-add`.
> - A `--security-opt` that turns off seccomp or the labels.
> - `--userns=host`, `--network host`, `--pid host` and `--device`.
> - A network that reaches the host, for example `--network slirp4netns:allow_host_loopback=true`.
> - A mount of the podman socket, and the word `docker`.
> - A host mount other than the overlay tree, read-only.
> - `SSH_AUTH_SOCK`, `GNUPGHOME` or `HOME` passed into the container.
>
> The check also needs `--network none`, `EVCS_OFFLINE=1` and the read-only distfiles volume in the build
> container. A planted forbidden flag fails the check (control).
> **Tests:** UT-TST-006 (`tools/check-gate-wall.py`)

> **REQ-TST-004 (MUST)** — Install check by the owner.
> **Requirement:** Before the first release, the owner MUST run `emerge` of each package on the host, from a command
> in the issue. The result has the date and the person.
> **Acceptance:** The issue has the output of `emerge` for each package, with the date and the owner.
> **Tests:** (planned) MV-PKG-001, (planned) MV-PKG-002, (planned) MV-PKG-010

> **REQ-TST-005 (MUST)** — Documents.
> **Requirement:** `REQUIREMENTS.md`, `ARCHITECTURE.md`, `team.md` and `CLAUDE.md` MUST pass `ste-lint.py`. The
> renumber script MUST leave `REQUIREMENTS.md` and `ARCHITECTURE.md` unchanged.
> **Acceptance:** `ste-lint.py` exits 0. `gawk -f tools/renumber.awk REQUIREMENTS.md | diff -q - REQUIREMENTS.md`
> exits 0. The same diff for `ARCHITECTURE.md` exits 0.
> **Tests:** UT-TST-005 (`ste-lint.py`, `tools/renumber.awk`)
