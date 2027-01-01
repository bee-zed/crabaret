# The small FFmpeg

The server can convert a film's sound to AAC while it copies the picture, and it can make the picture a smaller H.264
one for a slow connection. The Docker image and the Windows and Linux
packages bring an FFmpeg for that; a server without one can download it, or use one that is already on the computer.
This folder builds the one that is brought and downloaded: an FFmpeg with only what that
needs, as one static program for Linux x86_64, Linux aarch64 and Windows x86_64. The H.264 encoder is x264, and
because of it the program is under the **GPL, version 2 or later** (as Crabaret itself is).

It converts: sound to AAC; and a picture that is H.264 or HEVC, in MKV, MP4 or MOV, to H.264 (8 bit, 4:2:0) of a
smaller size. Only H.264 and HEVC pictures can be converted (there is no decoder for another format); others can at
most be copied. It is not a general FFmpeg: `build.sh` lists what is asked for, and FFmpeg adds a few filters that its
own program needs. Among these are `transpose`, `hflip` and `vflip`, with which it turns a film that is marked as turned,
such as a phone's upright video; without them it fails on such a film, so the build and the tests insist on them.

| File | What it does |
|---|---|
| `build.sh` | Fetches the sources (FFmpeg, x264, and musl and zlib, which are linked in), checks them, builds and packs the program. All that is built is listed at its top. |
| `test.py` | Tries a program with the server's own checks, self-test and command, on films made for it. |
| `test.sh` | The same in one go on Linux. |
| `selftest.mkv` | The server's self-test film (a test pattern of our own). A copy of `server/assets/converter-selftest.mkv`. |
| `collect.sh` | Puts together all files of a release. |
| `draft.sh` | Fills a draft release with them. |
| `.github/workflows/ffmpeg.yml` | Does all of it on GitHub. |

The commands and checks in `test.py` are copies of those in the server: `arguments()` is that of `ffmpeg.rs`, for a
copied and for a converted picture, and the checks are those of `addon.rs`. Change them together.

## On GitHub

A push to the branch `ffmpeg-ci` builds and tries everything and keeps the result as the artifact `ffmpeg-release`.
To fill a draft release, start the workflow by hand with `draft` set to `ffmpeg-<version>`, such as `ffmpeg-8.1.4-2`
(GitHub offers to start it only once the workflow file is on the default branch).

**Publishing** is done by a person. This release must never become the repository's "latest": the server looks for its
updates in the latest release. It is made as a pre-release, which GitHub does not take for the latest. Leave it so:

    gh release edit ffmpeg-8.1.4-2 --draft=false --prerelease --latest=false

## By hand

Start these in the top folder of the repository. The results are in `ffmpeg-out/<system>-<processor>/`.

Linux, on a computer of the processor in question, with Docker or Podman:

    docker run --rm -v "$PWD:/w" -w /w docker.io/library/alpine:3.23 sh -c \
      'apk add bash build-base bzip2 curl gnupg gzip xz pkgconf linux-headers zlib-dev zlib-static nasm && bash scripts/ffmpeg/build.sh linux-x86_64'

(for `linux-aarch64` leave out `nasm`). Windows, on Ubuntu or Debian:

    sudo apt-get install build-essential gcc-mingw-w64-x86-64-win32 libz-mingw-w64-dev nasm make pkg-config bzip2 curl gnupg xz-utils
    bash scripts/ffmpeg/build.sh windows-x86_64

`JOBS=3` before `bash` compiles with three processors only. Trying a Linux program, with `python3`, a full `ffmpeg` with `ffprobe`, and `mkvmerge` for one of the films:

    gzip -dc ffmpeg-out/linux-x86_64/*.gz > ffmpeg-try && chmod +x ffmpeg-try
    scripts/ffmpeg/test.sh ./ffmpeg-try

## A new version

- **Newer FFmpeg:** in `build.sh` set `FFMPEG_VERSION`, `BUILD_NUMBER=1`, `TARBALL_BYTES`, and empty `TARBALL_SHA256`.
  Run once, then pin the SHA-256 that it prints. If FFmpeg has a new release key, check it against ffmpeg.org before
  changing `KEY_FINGERPRINT`.
- **Newer x264:** x264 has no releases; take a commit of its branch `stable` at code.videolan.org. In `build.sh` set
  `X264_COMMIT`, fetch the archive once from `X264_URL`, and pin its size (`X264_BYTES`) and `X264_SHA256`. Before
  pinning, see that its files are those of the commit in a git clone of x264: nothing else vouches for them. Raise
  `BUILD_NUMBER`.
- **musl and zlib:** they come ready with Alpine (Ubuntu or Debian for Windows), and `build.sh` stops as soon as that
  package is of another version than the source it has pinned; Alpine does this now and then, for a security fix, and
  the build then fails until the pins are changed. For musl set `MUSL_PACKAGE` (and `MUSL_VERSION`, `MUSL_BYTES`,
  `MUSL_SHA256` if musl itself is newer), `MUSL_APORTS_COMMIT` (the line `c:` of the package in Alpine's
  `/lib/apk/db/installed`) and `MUSL_APKBUILD_SHA256`. For zlib set the `ZLIB_LINUX_` or `ZLIB_WINDOWS_` values, and
  look whether Alpine or the distribution now patches zlib: if so, its patches belong in the release as musl's do.
  Raise `BUILD_NUMBER` if what was published would change.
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
the three programs together with: FFmpeg's source tarball and signature, x264's source tarball (exactly the one built
from), the sources of the libraries linked in whole (musl with Alpine's patches and recipe, and both versions of zlib),
`build.sh` and the configure lines of both, the GPL's text (`COPYING.GPLv2`), x264's `COPYING`, FFmpeg's
`LICENSE.md` and `COPYING.LGPLv2.1` (most of FFmpeg's files are still under the LGPL), the notices of musl, mingw-w64,
gcc's runtime and zlib, and `README.txt`, which names the exact versions that were linked in and where the sources of
gcc's and mingw-w64's runtimes are (those are not added).
`collect.sh` puts exactly these together. Do not remove any of them from a release, and keep a release for as long as
its programs can be downloaded. The server's interface and documentation should say where they are.

`--enable-gpl` is set, because x264 requires it: the whole program is then under the GPL 2 or later. Never add
`--enable-version3` or `--enable-nonfree` (the build and the tests refuse them): nothing here needs version 3,
and it would change the terms the program is under; a program built with nonfree parts may not be passed on. Some sound and picture formats, H.264
and HEVC among them, may be covered by patents; that is a separate matter from these licences.
