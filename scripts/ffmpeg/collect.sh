#!/usr/bin/env bash
# Puts everything that belongs into one release together, and checks that it fits.
# usage: collect.sh <folder with source/ linux-x86_64/ linux-aarch64/ windows-x86_64/> <new folder>
set -euo pipefail
IN=$(cd "$1" && pwd)
mkdir -p "$2"
OUT=$(cd "$2" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
VERSION=$(bash "$HERE/build.sh" version)
FFMPEG=${VERSION%-*}
TARBALL="ffmpeg-$FFMPEG.tar.xz"
die() { echo "collect.sh: $*" >&2; exit 1; }
[ -z "$(ls -A "$OUT")" ] || die "$OUT is not empty"

# The sources, as the Linux build listed them. Every target must list the same, and the files must be those.
SOURCES=$(cat "$IN/linux-x86_64/source.sha256")
(cd "$IN/source" && sha256sum -c --quiet <<<"$SOURCES") || die "the sources are not those that linux-x86_64 was built with"
named() { awk -v re="$1" '$2 ~ re {print $2}' <<<"$SOURCES"; } # <pattern>: the names in that list
X264_TARBALL=$(named '^x264-')
[[ $X264_TARBALL =~ ^x264-[0-9a-f]{40}\.tar\.bz2$ ]] || die "linux-x86_64 does not say which x264 it was built from"
X264=${X264_TARBALL%.tar.bz2}
LIBRARIES=$(named '^(musl|zlib)-[0-9.]+[.]tar[.]gz$' | tr '\n' ' ')
[[ $LIBRARIES == *musl-*zlib-*zlib-* ]] || die "the sources of musl and of both zlib are not all listed: $LIBRARIES"

cp "$IN/source/$TARBALL.asc" "$IN/source/ffmpeg-devel.asc" "$HERE/build.sh" "$OUT/"
for file in "$TARBALL" "$X264_TARBALL" $LIBRARIES; do cp "$IN/source/$file" "$OUT/"; done
# Alpine's recipe and patches for musl, in one file with the same bytes every time
PACKAGE=$(sed -n 's/^pkgver=//p;s/^pkgrel=/r/p' "$IN/source/musl-alpine/APKBUILD" | paste -sd-)
[[ $PACKAGE =~ ^[0-9.]+-r[0-9]+$ ]] || die "cannot read the version of Alpine's musl"
MUSL_ALPINE="musl-$PACKAGE-alpine.tar.gz"
named '^musl-alpine/' | LC_ALL=C sort |
  tar -C "$IN/source" --owner=0 --group=0 --numeric-owner --mtime=@0 --mode=u=rw,go=r -cf - -T - | gzip -9 -n > "$OUT/$MUSL_ALPINE"

# The exact versions that were linked in, as each build noted them
LINKED=
for target in linux-x86_64 linux-aarch64 windows-x86_64; do
  [ -s "$IN/$target/linked.txt" ] || die "$target does not say what was linked into it"
  LINKED+="$(sed 's/^/  /' "$IN/$target/linked.txt")"$'\n'
done

: > "$OUT/server-table.txt"
for target in linux-x86_64 linux-aarch64 windows-x86_64; do
  name="crabaret-ffmpeg-$VERSION-$target"
  [ "$(cat "$IN/$target/source.sha256")" = "$SOURCES" ] || die "$target was built from another source"
  cp "$IN/$target/$name.gz" "$IN/$target/configure-$target.txt" "$OUT/"
  packed=$(sha256sum "$OUT/$name.gz")
  unpacked=$(gzip -dc "$OUT/$name.gz" | sha256sum)
  grep -qx "packed_sha256=${packed%% *}" "$IN/$target/$name.txt" || die "$name.gz is not what its table says"
  grep -qx "sha256=${unpacked%% *}" "$IN/$target/$name.txt" || die "the program in $name.gz is not what its table says"
  { echo "# $target"; cat "$IN/$target/$name.txt"; echo; } >> "$OUT/server-table.txt"
done

# The licence texts of FFmpeg and x264 come from the sources themselves. The program is under the GPL; the LGPL's text
# stays because most of FFmpeg's files are still under it, and FFmpeg's LICENSE.md refers to it.
tar -xJf "$OUT/$TARBALL" -O "ffmpeg-$FFMPEG/COPYING.GPLv2" > "$OUT/COPYING.GPLv2"
tar -xJf "$OUT/$TARBALL" -O "ffmpeg-$FFMPEG/COPYING.LGPLv2.1" > "$OUT/COPYING.LGPLv2.1"
tar -xjf "$OUT/$X264_TARBALL" -O "$X264/COPYING" > "$OUT/x264-COPYING"
tar -xJf "$OUT/$TARBALL" -O "ffmpeg-$FFMPEG/LICENSE.md" > "$OUT/FFmpeg-LICENSE.md"
cp "$IN/linux-x86_64/licences/musl-COPYRIGHT.txt" "$IN/linux-x86_64/licences/zlib-LICENSE.txt" "$OUT/"
cp "$IN/windows-x86_64/licences/mingw-w64-copyright.txt" "$IN/windows-x86_64/licences/gcc-runtime-copyright.txt" "$OUT/"

cat > "$OUT/README.txt" <<EOF
FFmpeg $VERSION for Crabaret
============================

A small FFmpeg for the Crabaret server. It converts a film's sound to AAC, and copies its picture or makes an H.264
or HEVC picture from MKV, MP4 or MOV into a smaller H.264 one with x264. It does nothing else.

It is FFmpeg ($FFMPEG, https://ffmpeg.org) with x264 (https://www.videolan.org/developers/x264.html, commit
${X264#x264-}). Because x264 is in it, the program is under the GNU General Public License,
version 2 or (at your option) any later version: see COPYING.GPLv2. Crabaret built it, without changes to either
source, with build.sh from $TARBALL and $X264_TARBALL.
The sources and all of the below are here, beside the programs.

Files
  crabaret-ffmpeg-$VERSION-<system>-<processor>.gz   the program alone, packed with gzip
  $TARBALL, .asc             FFmpeg's exact source, with FFmpeg's signature
  ffmpeg-devel.asc                       FFmpeg's key, to check that signature
  x264-<commit>.tar.bz2                  x264's exact source (x264 signs nothing; build.sh pins its SHA-256)
  musl-*.tar.gz                          musl's source, linked into the Linux programs
  $MUSL_ALPINE           Alpine's patches and recipe for it (the folder musl-alpine)
  zlib-*.tar.gz                          zlib's source, both versions: one is in the Linux programs, one in
                                         the Windows program
  build.sh, configure-*.txt              how it was built
  COPYING.GPLv2                          the licence of the program
  FFmpeg-LICENSE.md, COPYING.LGPLv2.1    FFmpeg's notices, and the licence of most of its files
  x264-COPYING                           x264's licence
  musl-COPYRIGHT.txt                     musl, linked into the Linux programs (MIT)
  mingw-w64-copyright.txt                mingw-w64's runtime, linked into the Windows program
  gcc-runtime-copyright.txt              gcc's runtime (libgcc, with its linking exception), linked into all three
  zlib-LICENSE.txt                       zlib, linked into all three
  server-table.txt                       sizes and SHA-256 of the programs
  SHA256SUMS                             SHA-256 of these files

What is linked into each program besides FFmpeg and x264
$LINKED
The sources of gcc's runtime and of mingw-w64's runtime are not here: they are at the places named above.

Building it again, or with a changed FFmpeg or x264
  Put $TARBALL, its .asc, ffmpeg-devel.asc,
  $X264_TARBALL and the musl-*.tar.gz and zlib-*.tar.gz
  into a folder, unpack $MUSL_ALPINE in it, and run, with SOURCE_DIR naming the folder:
    bash build.sh linux-x86_64 | linux-aarch64     in an Alpine Linux container, with
      apk add bash build-base bzip2 curl gnupg gzip xz pkgconf linux-headers zlib-dev zlib-static nasm
    bash build.sh windows-x86_64                   on Ubuntu, with
      apt-get install build-essential gcc-mingw-w64-x86-64-win32 libz-mingw-w64-dev nasm make pkg-config bzip2 \\
        curl gnupg xz-utils
  (nasm is only for x86_64.) build.sh stops when Alpine, Ubuntu or Debian have another version of musl or zlib
  than the sources here: set its pins to theirs then. To build a changed source, take out the size, signature and
  SHA-256 checks of build.sh and pack your tree under the same name (for x264, its size and SHA-256 checks).
  To use your own program, name it as "ffmpegPath" in Crabaret's config.json.
EOF

sums=$(cd "$OUT" && sha256sum -- *)
echo "$sums" > "$OUT/SHA256SUMS"
ls -l "$OUT"
