# wireless overlay

`wireless` is a Gentoo overlay with the ebuilds of the wireless-cable projects. The overlay supports `~amd64` only.

| Package | What it is |
|---|---|
| `media-gfx/vernicia` | Photo organizer. It opens photos only in a sandbox. |
| `media-video/sjurygg` | Casts local files from the file manager to Google Cast and FCast devices. |
| `media-video/sjurygg2go` | Native messaging host of the sjurygg2go browser extension. It uses `media-video/sjurygg`. |

## Install

1. Add the repository. The `eselect repository` command comes from the package `app-eselect/eselect-repository`.
   The first command installs it.

   ```sh
   sudo emerge -av app-eselect/eselect-repository
   sudo eselect repository add wireless git https://github.com/wireless-cable/wireless-overlay.git
   ```

2. Recommended: set up the [signature check](#signature-check-of-the-sync) now, before the first sync.
3. Sync the repository.

   ```sh
   sudo emaint sync -r wireless
   ```

4. Accept the keyword. Add these lines to `/etc/portage/package.accept_keywords`. If that path is a folder, add them
   to a file in it. A system that accepts `~amd64` for all packages does not need these lines.

   ```text
   media-gfx/vernicia::wireless ~amd64
   media-video/sjurygg::wireless ~amd64
   media-video/sjurygg2go::wireless ~amd64
   ```

   `media-gfx/vernicia` and its live ebuild need Rust 1.100 or later. When `::gentoo` has that version only with the
   keyword `~amd64`, also add one of these two lines: `dev-lang/rust-bin ~amd64` or `dev-lang/rust ~amd64`.

5. Install the package that you want.

   ```sh
   sudo emerge -av media-gfx/vernicia::wireless
   sudo emerge -av media-video/sjurygg::wireless
   sudo emerge -av media-video/sjurygg2go::wireless
   ```

`media-video/sjurygg` has the USE flags `kde` (Dolphin and Plasma) and `nautilus`. `media-gfx/vernicia` has the USE flags
`heif` (HEIC photos) and `vault` (the code of the locked pictures). Both are on by default.

To run, `media-gfx/vernicia` needs Linux 6.12 or later with Landlock turned on. `uname -r` shows the version. The output
of `cat /sys/kernel/security/lsm` must have the word `landlock`.

### Live ebuilds

A `9999` ebuild builds the newest source of the upstream repository. It has no keyword. Read [Trust](#trust) first.

1. In `package.accept_keywords`, add a line for each live ebuild that you want.

   ```text
   =media-video/sjurygg-9999::wireless **
   =media-video/sjurygg2go-9999::wireless **
   =media-gfx/vernicia-9999::wireless **
   ```

   For `media-gfx/vernicia`, also read the note about Rust in step 4 of [Install](#install).

2. Install it.

   ```sh
   sudo emerge -av '=media-video/sjurygg-9999::wireless'
   sudo emerge -av '=media-video/sjurygg2go-9999::wireless'
   sudo emerge -av '=media-gfx/vernicia-9999::wireless'
   ```

A live package does not update itself. Run `emerge` again to build the newest source.

If you built `sjurygg-9999` before the release of sjurygg 1.2.1, build it again. The older build does not have the
security fixes of 1.2.1.

`sjurygg2go` needs `media-video/sjurygg` 1.2.1 or later. You cannot install a release version of `sjurygg2go` together
with `sjurygg-9999`. The live `sjurygg2go` works with a release version of `sjurygg` or with `sjurygg-9999`. For a
release version, keep the `media-video/sjurygg` line of the [Install](#install) steps.

## After the install of sjurygg2go

The package installs only the native messaging host. Add the browser extension yourself:

1. Download `sjurygg2go-<version>-chromium.zip` (Vivaldi, Chrome) or `sjurygg2go-<version>-firefox.zip` from
   <https://github.com/wireless-cable/sjurygg2go/releases> and load it in the browser.
2. Run this command as your user, not as root, for each browser:

   ```sh
   sjurygg2go-host install --browser <vivaldi|chrome|firefox>
   ```

## Move from the overlay sjurygg

The package name `media-video/sjurygg` does not change.

1. Remove the old repository: remove the section `[sjurygg]` from your `repos.conf` configuration. It is
   `/etc/portage/repos.conf`, or a file in that folder.
2. Do steps 1 to 4 of [Install](#install).
3. Check that the package comes from `wireless`, then install it again.

   ```sh
   emerge -pv media-video/sjurygg::wireless
   sudo emerge -av --oneshot media-video/sjurygg::wireless
   ```

## Trust

A release ebuild builds from the source archives of a tag, or of a commit for a git crate, and from Rust crates. The
`Manifest` holds a checksum for each of these files.

A live `9999` ebuild trusts the upstream repository at the time of the build. It has no `Manifest` checksum. It builds
and installs what the newest commit holds.

### Signature check of the sync

Each commit of this repository has a signature of this key:

```text
4F8E FBAD 595A F773 3889  BCAD 104F BF45 3424 E3BF
```

Portage can check the signature of the newest commit at each sync. This checks the overlay, not the upstream sources.
Portage needs its USE flag `rsync-verify` for this check. The flag is on by default.

1. Download the public key.

   ```sh
   sudo curl --fail -o /etc/portage/wireless-cable.asc https://github.com/wireless-cable.gpg
   ```

2. Show the key. The output must show one key only, with the fingerprint above. Portage accepts each key in this file.
   If the output is different, remove the file and stop.

   ```sh
   gpg --show-keys --with-fingerprint /etc/portage/wireless-cable.asc
   ```

3. Add these lines to the section `[wireless]` of your `repos.conf` configuration. `eselect repository` writes that
   section into `/etc/portage/repos.conf/eselect-repo.conf`, or into `/etc/portage/repos.conf` when that is a file.

   ```ini
   sync-git-verify-commit-signature = yes
   sync-openpgp-key-path = /etc/portage/wireless-cable.asc
   sync-openpgp-keyserver = hkps://keyserver.ubuntu.com
   ```

With the third line, Portage refreshes the key from that key server at each sync. So it finds a revocation of the key.
Portage tries again for some time when the server does not answer. Then the sync stops.

If the first sync reports no valid signature, the downloaded files stay on the disk. Do not install from them. Remove
the repository with `sudo eselect repository remove -f wireless`.

## Contributions

Issues and pull requests are welcome. Send a change as a pull request. The `pkgcheck` workflow of this repository
runs on it. Nobody merges a pull request on GitHub. The team takes the change into its development repository, checks
and reviews it there, and publishes it with the next update. Then the team closes the pull request with a comment.

## Licence

The overlay has the licence [GPL-2](LICENSE). Each package has its own licence: see `LICENSE` in its ebuild.
