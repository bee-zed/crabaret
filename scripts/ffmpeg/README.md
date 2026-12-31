# The small FFmpeg

The server can convert a film's sound to AAC while it copies the picture. The Docker image and the Windows and Linux
packages bring an FFmpeg for that; a server without one can download it, or use one that is already on the computer.
This folder builds the one that is brought and downloaded: an FFmpeg with only what that
needs, as one static program for Linux x86_64, Linux aarch64 and Windows x86_64, under the LGPL 2.1 or later.

| File | What it does |
|---|---|
| `build.sh` | Fetches FFmpeg's source, checks its signature, builds and packs it. All that is built is listed at its top. |
| `test.py` | Tries a program with the server's own checks, self-test and command, on films made for it. |
| `test.sh` | The same in one go on Linux. |
| `selftest.mkv` | The server's self-test film (a test pattern of our own). A copy of `server/assets/converter-selftest.mkv`. |
| `collect.sh` | Puts together all files of a release. |
| `draft.sh` | Fills a draft release with them. |
| `.github/workflows/ffmpeg.yml` | Does all of it on GitHub. |

The command and checks in `test.py` are copies of those in the server (`ffmpeg.rs`, `addon.rs`). Change them together.

## On GitHub

A push to the branch `ffmpeg-ci` builds and tries everything and keeps the result as the artifact `ffmpeg-release`.
To fill a draft release, start the workflow by hand with `draft` set to `ffmpeg-<version>`, such as `ffmpeg-8.1.4-1`
(GitHub offers to start it only once the workflow file is on the default branch).

**Publishing** is done by a person. This release must never become the repository's "latest": the server looks for its
updates in the latest release. It is made as a pre-release, which GitHub does not take for the latest. Leave it so:

    gh release edit ffmpeg-8.1.4-1 --draft=false --prerelease --latest=false

## By hand

Start these in the top folder of the repository. The results are in `ffmpeg-out/<system>-<processor>/`.

Linux, on a computer of the processor in question, with Docker or Podman:

    docker run --rm -v "$PWD:/w" -w /w docker.io/library/alpine:3.23 sh -c \
      'apk add bash build-base curl gnupg gzip xz pkgconf linux-headers zlib-dev zlib-static nasm && bash scripts/ffmpeg/build.sh linux-x86_64'

(for `linux-aarch64` leave out `nasm`). Windows, on Ubuntu or Debian:

    sudo apt-get install build-essential gcc-mingw-w64-x86-64-win32 libz-mingw-w64-dev nasm make curl gnupg xz-utils
    bash scripts/ffmpeg/build.sh windows-x86_64

Trying a Linux program, with `python3`, a full `ffmpeg` with `ffprobe`, and `mkvmerge` for one of the films:

    gzip -dc ffmpeg-out/linux-x86_64/*.gz > ffmpeg-try && chmod +x ffmpeg-try
    scripts/ffmpeg/test.sh ./ffmpeg-try

## A new version

- **Newer FFmpeg:** in `build.sh` set `FFMPEG_VERSION`, `BUILD_NUMBER=1`, `TARBALL_BYTES`, and empty `TARBALL_SHA256`.
  Run once, then pin the SHA-256 that it prints. If FFmpeg has a new release key, check it against ffmpeg.org before
  changing `KEY_FINGERPRINT`.
- **Same FFmpeg, built differently:** raise `BUILD_NUMBER`. Every build that is published needs a version of its own,
  because the server keeps each in a folder named after it.

## The server's table

`server-table.txt` in the release (and `ffmpeg-out/*/*.txt` after a build) has, for each system, a `Build { ... }` line
for the table `BUILDS` in the server's `install.rs`: the address, and size and SHA-256 of the `.gz` and of the program.
The address is right for a release with the tag `ffmpeg-<version>`. Take the values from the very files that were
published: another run can give other ones.

The packages take their FFmpeg by this same table (`packaging/ffmpeg.sh` in the server's repository). With a new
release, set `SUMS_SHA` in that script to the SHA-256 of the release's `SHA256SUMS` as well.

## Licences

Whoever offers the program for download owes its source and licence texts **in the same place**. So one release holds
the three programs together with: FFmpeg's source tarball and signature, `build.sh` and the configure lines,
`COPYING.LGPLv2.1`, FFmpeg's `LICENSE.md`, the notices of musl, mingw-w64, gcc's runtime and zlib, and `README.txt`.
`collect.sh` puts exactly these together. Do not remove any of them from a release, and keep a release for as long as
its programs can be downloaded. The server's interface and documentation should say where they are.

Never add `--enable-gpl`, `--enable-version3` or `--enable-nonfree` (the build and the tests refuse them). Some sound
and picture formats may be covered by patents; that is a separate matter from these licences.
