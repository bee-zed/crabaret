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

cp "$IN/source/$TARBALL" "$IN/source/$TARBALL.asc" "$IN/source/ffmpeg-devel.asc" "$HERE/build.sh" "$OUT/"
SOURCE_SHA=$(sha256sum "$OUT/$TARBALL" | cut -d' ' -f1)

: > "$OUT/server-table.txt"
for target in linux-x86_64 linux-aarch64 windows-x86_64; do
  name="crabaret-ffmpeg-$VERSION-$target"
  [ "$(cat "$IN/$target/source.sha256")" = "$SOURCE_SHA" ] || die "$target was built from another source"
  cp "$IN/$target/$name.gz" "$IN/$target/configure-$target.txt" "$OUT/"
  packed=$(sha256sum "$OUT/$name.gz")
  unpacked=$(gzip -dc "$OUT/$name.gz" | sha256sum)
  grep -qx "packed_sha256=${packed%% *}" "$IN/$target/$name.txt" || die "$name.gz is not what its table says"
  grep -qx "sha256=${unpacked%% *}" "$IN/$target/$name.txt" || die "the program in $name.gz is not what its table says"
  { echo "# $target"; cat "$IN/$target/$name.txt"; echo; } >> "$OUT/server-table.txt"
done

# FFmpeg's licence texts come from the source itself
tar -xJf "$OUT/$TARBALL" -O "ffmpeg-$FFMPEG/COPYING.LGPLv2.1" > "$OUT/COPYING.LGPLv2.1"
tar -xJf "$OUT/$TARBALL" -O "ffmpeg-$FFMPEG/LICENSE.md" > "$OUT/FFmpeg-LICENSE.md"
cp "$IN/linux-x86_64/licences/musl-COPYRIGHT.txt" "$IN/linux-x86_64/licences/zlib-LICENSE.txt" "$OUT/"
cp "$IN/windows-x86_64/licences/mingw-w64-copyright.txt" "$IN/windows-x86_64/licences/gcc-runtime-copyright.txt" "$OUT/"

cat > "$OUT/README.txt" <<EOF
FFmpeg $VERSION for Crabaret
============================

A small FFmpeg that only converts a film's sound to AAC and copies its picture. The Crabaret server downloads it
when an administrator asks for it.

It is FFmpeg ($FFMPEG, https://ffmpeg.org) under the GNU Lesser General Public License, version 2.1 or later.
Crabaret built it, without changes to the source, with build.sh from $TARBALL. All of these are here.

Files
  crabaret-ffmpeg-$VERSION-<system>-<processor>.gz   the program alone, packed with gzip
  $TARBALL, .asc             the exact source, with FFmpeg's signature
  ffmpeg-devel.asc                       FFmpeg's key, to check that signature
  build.sh, configure-*.txt              how it was built
  COPYING.LGPLv2.1, FFmpeg-LICENSE.md    FFmpeg's licence and notices
  musl-COPYRIGHT.txt                     musl, linked into the Linux programs (MIT)
  mingw-w64-copyright.txt                mingw-w64's runtime, linked into the Windows program
  gcc-runtime-copyright.txt              gcc's runtime (libgcc, with its linking exception), linked into all three
  zlib-LICENSE.txt                       zlib, linked into all three
  server-table.txt                       sizes and SHA-256 of the programs
  SHA256SUMS                             SHA-256 of these files

Building it again, or with a changed FFmpeg
  Put $TARBALL, its .asc and ffmpeg-devel.asc into a folder and run, with SOURCE_DIR naming that folder:
    bash build.sh linux-x86_64 | linux-aarch64     in an Alpine Linux container, with
      apk add bash build-base curl gnupg gzip xz pkgconf linux-headers zlib-dev zlib-static nasm
    bash build.sh windows-x86_64                   on Ubuntu, with
      apt-get install build-essential gcc-mingw-w64-x86-64-win32 libz-mingw-w64-dev nasm make curl gnupg xz-utils
  (nasm is only for x86_64.) To build a changed source, take out the size, signature and SHA-256 checks of build.sh
  and pack your tree under the same name. To use your own program, name it as "ffmpegPath" in Crabaret's config.json.
EOF

sums=$(cd "$OUT" && sha256sum -- *)
echo "$sums" > "$OUT/SHA256SUMS"
ls -l "$OUT"
