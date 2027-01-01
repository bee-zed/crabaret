#!/usr/bin/env bash
# Builds Crabaret's small FFmpeg, which only converts sound: a film's sound becomes AAC, its picture is copied.
# The result is FFmpeg under the LGPL 2.1 or later, as one static program.
#
# usage: build.sh linux-x86_64      in an Alpine container on an x86_64 computer
#        build.sh linux-aarch64     in an Alpine container on an aarch64 computer
#        build.sh windows-x86_64    on Ubuntu or Debian, with mingw-w64
#        build.sh source            only fetch and check FFmpeg's source
#        build.sh version           print the version of the build
# README.md says which packages each one needs. This file needs no other file of ours, so it can be run on its own.
#
# Folders, all below where it is started unless set:
#   SOURCE_DIR  ffmpeg-source           FFmpeg's source, its signature and its key; fetched if not there
#   WORK_DIR    ffmpeg-build/<target>   unpacked and built here; an older unpacked source in it is removed
#   OUT_DIR     ffmpeg-out/<target>     the results; older results in it are removed
#   JOBS        all processors          how many compilers at once
#   RELEASE_TAG ffmpeg-<version>        the release that the addresses in the server's table point to
set -euo pipefail

# --- What is built ------------------------------------------------------------------------------------------------
FFMPEG_VERSION=8.1.4
BUILD_NUMBER=1 # raise it when we change the build of the same FFmpeg; start again at 1 with a new FFmpeg
VERSION="$FFMPEG_VERSION-$BUILD_NUMBER"

TARBALL="ffmpeg-$FFMPEG_VERSION.tar.xz"
TARBALL_BYTES=11782376
# SHA-256 of the tarball, as the first build on GitHub printed it after the signature was found good.
TARBALL_SHA256=8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac
SOURCE_URL="https://ffmpeg.org/releases/$TARBALL"
KEY_URL="https://ffmpeg.org/ffmpeg-devel.asc"
KEY_FINGERPRINT=FCF986EA15E6E293A5644F10B4322F04D67658D8

# What FFmpeg is built with. Everything else is left out.
DEMUXERS="matroska mov"
MUXERS="mp4"
PROTOCOLS="file pipe"
# No picture is converted, but FFmpeg may look into H.264 and HEVC to get the times right when it copies them from MKV
# (files without decode times). Whether it can do without has not been shown; to try, empty this and run the tests.
VIDEO_DECODERS="h264 hevc"
DECODERS="ac3 eac3 dca truehd mlp aac aac_latm mp2 mp3 flac alac opus vorbis pcm_s16le pcm_s16be pcm_s24le pcm_s24be pcm_s32le pcm_f32le pcm_bluray pcm_dvd $VIDEO_DECODERS"
ENCODERS="aac"
PARSERS="h264 hevc av1 vp9 aac aac_latm ac3 dca mlp mpegaudio flac opus vorbis"
BSFS="aac_adtstoasc extract_extradata vp9_superframe vp9_superframe_split av1_frame_split"
FILTERS="aresample aformat anull null format atrim trim"

# --- Small helpers ------------------------------------------------------------------------------------------------
die() { echo "build.sh: $*" >&2; exit 1; }
need() { local p; for p in "$@"; do command -v "$p" >/dev/null || die "$p is not installed"; done; }
sha() { sha256sum "$1" | cut -d' ' -f1; }
size() { wc -c < "$1" | tr -d ' '; }
fetch() { # <url> <file>
  need curl
  curl -fL --retry 5 --retry-delay 10 --retry-all-errors --connect-timeout 30 -o "$2.part" "$1"
  mv "$2.part" "$2"
}

# --- FFmpeg's source, checked -------------------------------------------------------------------------------------
get_source() {
  need gpg sha256sum
  mkdir -p "$SOURCE_DIR"
  [ -f "$SOURCE_DIR/$TARBALL" ] || fetch "$SOURCE_URL" "$SOURCE_DIR/$TARBALL"
  [ -f "$SOURCE_DIR/$TARBALL.asc" ] || fetch "$SOURCE_URL.asc" "$SOURCE_DIR/$TARBALL.asc"
  [ -f "$SOURCE_DIR/ffmpeg-devel.asc" ] || fetch "$KEY_URL" "$SOURCE_DIR/ffmpeg-devel.asc"
  [ "$(size "$SOURCE_DIR/$TARBALL")" = "$TARBALL_BYTES" ] || die "$TARBALL has $(size "$SOURCE_DIR/$TARBALL") bytes, not $TARBALL_BYTES"

  # A key ring of its own, thrown away afterwards: only the pinned key can have signed
  local ring status found
  ring=$(mktemp -d)
  chmod 700 "$ring"
  gpg --homedir "$ring" --batch --quiet --import "$SOURCE_DIR/ffmpeg-devel.asc"
  found=$(gpg --homedir "$ring" --batch --with-colons --list-keys | awk -F: '$1=="pub"{primary=1} $1=="fpr"&&primary{print $10; primary=0}')
  [ "$found" = "$KEY_FINGERPRINT" ] || die "the key file holds another key: $found"
  status=$(gpg --homedir "$ring" --batch --status-fd 1 --verify "$SOURCE_DIR/$TARBALL.asc" "$SOURCE_DIR/$TARBALL") || die "the signature of $TARBALL is bad"
  gpgconf --homedir "$ring" --kill all 2>/dev/null || true
  rm -rf "$ring"
  grep -q '^\[GNUPG:\] GOODSIG ' <<<"$status" || die "the signature of $TARBALL is not good (expired or revoked key?)"
  # The last word of VALIDSIG is the fingerprint of the main key
  [ "$(awk '$2=="VALIDSIG"{print $NF}' <<<"$status")" = "$KEY_FINGERPRINT" ] || die "$TARBALL was not signed by the pinned key"
  echo "The signature of $TARBALL is good."

  local sum
  sum=$(sha "$SOURCE_DIR/$TARBALL")
  if [ -z "$TARBALL_SHA256" ]; then
    printf '\n########################################################################\n'
    printf '##  NO SHA-256 IS PINNED YET. PUT THIS INTO TARBALL_SHA256:\n##  %s\n' "$sum"
    printf '########################################################################\n\n'
  else
    [ "$sum" = "$TARBALL_SHA256" ] || die "SHA-256 of $TARBALL is $sum, pinned is $TARBALL_SHA256"
  fi
}

# --- The build ----------------------------------------------------------------------------------------------------
join() { local IFS=,; echo "$*"; }

configure_flags() {
  # Never --enable-gpl, --enable-version3 or --enable-nonfree.
  # Threads and zlib are asked for by name, because --disable-autodetect leaves them out too.
  # The ffmpeg program cannot be built without threads; some MKV files cannot be read without zlib.
  FLAGS=(
    --disable-everything --disable-autodetect --disable-doc --disable-debug
    --disable-network --disable-shared --enable-static --enable-small
    --disable-avdevice --disable-swscale --disable-ffplay --disable-ffprobe --enable-ffmpeg
    --enable-zlib
    --enable-protocol="$(join $PROTOCOLS)" --enable-demuxer="$(join $DEMUXERS)" --enable-muxer="$(join $MUXERS)"
    --enable-decoder="$(join $DECODERS)" --enable-encoder="$(join $ENCODERS)" --enable-parser="$(join $PARSERS)"
    --enable-bsf="$(join $BSFS)" --enable-filter="$(join $FILTERS)"
  )
  case $OS in
    linux)
      # musl gives a new thread very little stack; 2 MB for each
      FLAGS+=(--enable-pthreads --pkg-config-flags=--static '--extra-ldflags=-static -Wl,-z,stack-size=2097152')
      ;;
    windows)
      # The "win32" kind of mingw's gcc, and Windows' own threads: nothing of winpthreads is linked in
      FLAGS+=(--enable-cross-compile --target-os=mingw32 --arch=x86_64 --cross-prefix=x86_64-w64-mingw32-
        --cc=x86_64-w64-mingw32-gcc-win32 --enable-w32threads --disable-pthreads --extra-ldflags=-static)
      ;;
  esac
}

defined() { grep -q "^#define $1 1\$" "$2"; }

# configure only warns about a name it does not know, so ask it afterwards for each one
check_configured() {
  local pair kind list name upper
  for pair in "DEMUXER $DEMUXERS" "MUXER $MUXERS" "PROTOCOL $PROTOCOLS" "DECODER $DECODERS" "ENCODER $ENCODERS" \
    "PARSER $PARSERS" "BSF $BSFS" "FILTER $FILTERS"; do
    read -r kind list <<<"$pair"
    for name in $list; do
      upper=$(tr '[:lower:]' '[:upper:]' <<<"$name")
      defined "CONFIG_${upper}_$kind" config_components.h || die "the ${kind,,} $name is not in the build"
    done
  done
  defined CONFIG_FFMPEG config.h || die "the ffmpeg program is not in the build"
  defined CONFIG_ZLIB config.h || die "zlib is not in the build"
  local no
  for no in CONFIG_GPL CONFIG_NONFREE CONFIG_VERSION3; do
    ! defined "$no" config.h || die "$no is set"
  done
  grep -q '^#define FFMPEG_LICENSE "LGPL version 2.1 or later"$' config.h || die "the licence is not LGPL 2.1 or later: $(grep FFMPEG_LICENSE config.h)"
}

check_program() { # <program>
  if [ "$OS" = linux ]; then
    local headers dynamic told licence
    headers=$(readelf -lW "$1")
    dynamic=$(readelf -dW "$1")
    ! grep -q INTERP <<<"$headers" || die "the program is not static: it asks for a loader"
    ! grep -q '(NEEDED)' <<<"$dynamic" || die "the program is not static: it needs libraries"
    told=$("$1" -version)
    [[ $told == "ffmpeg version $FFMPEG_VERSION "* ]] || die "it calls itself another version: ${told%%$'\n'*}"
    ! grep -qE -- '--enable-(gpl|nonfree|version3)' <<<"$told" || die "-version shows a GPL or nonfree option"
    licence=$("$1" -L | tr -s '[:space:]' ' ')
    grep -q 'GNU Lesser General Public License' <<<"$licence" || die "-L does not say LGPL"
    grep -q 'version 2.1 of the License, or (at your option) any later version' <<<"$licence" || die "-L does not say 2.1 or later"
  else
    # A Windows program cannot run here (the tests do that on Windows). It may only ask for Windows' own libraries.
    local imports dll
    imports=$(x86_64-w64-mingw32-objdump -p "$1" | sed -n 's/.*DLL Name: *//p' | tr -d '\r' | tr '[:upper:]' '[:lower:]')
    [ -n "$imports" ] || die "cannot read which libraries the program asks for"
    for dll in $imports; do
      case $dll in
        kernel32.dll | msvcrt.dll | advapi32.dll | shell32.dll | ole32.dll | oleaut32.dll | user32.dll | psapi.dll | bcrypt.dll | ntdll.dll | ws2_32.dll | secur32.dll | shlwapi.dll | api-ms-win-*.dll) ;;
        *) die "the program is not static: it needs $dll" ;;
      esac
    done
    echo "Asks only for Windows' own libraries: $(tr '\n' ' ' <<<"$imports")"
  fi
}

# The licences of what is linked into the program beside FFmpeg
licences() { # <folder>
  mkdir -p "$1"
  # zlib's licence is the comment at the top of its header
  local header=/usr/include/zlib.h
  [ "$OS" = linux ] || header=/usr/x86_64-w64-mingw32/include/zlib.h
  sed -n '1,/\*\//p' "$header" > "$1/zlib-LICENSE.txt"
  grep -q 'Permission is granted' "$1/zlib-LICENSE.txt" || die "no licence text at the top of $header"
  if [ "$OS" = linux ]; then
    # Alpine's package has no licence file, so it is taken from musl's own source of the same version
    local musl
    musl=$(apk info -v 2>/dev/null | sed -n 's/^musl-\([0-9][0-9.]*\)-r[0-9]*$/\1/p')
    [ -n "$musl" ] || die "cannot tell which version of musl this is"
    fetch "https://musl.libc.org/releases/musl-$musl.tar.gz" "$WORK_DIR/musl.tar.gz"
    tar -C "$WORK_DIR" -xzf "$WORK_DIR/musl.tar.gz" "musl-$musl/COPYRIGHT"
    cp "$WORK_DIR/musl-$musl/COPYRIGHT" "$1/musl-COPYRIGHT.txt"
    grep -q 'MIT license' "$1/musl-COPYRIGHT.txt" || die "musl's COPYRIGHT is not what was expected"
  else
    # Ubuntu's and Debian's packages bring these; the second has the runtime exception of gcc's libgcc
    copy_first "$1/mingw-w64-copyright.txt" /usr/share/doc/mingw-w64-x86-64-dev/copyright /usr/share/doc/mingw-w64-common/copyright
    copy_first "$1/gcc-runtime-copyright.txt" /usr/share/doc/gcc-mingw-w64-base/copyright /usr/share/doc/gcc-mingw-w64-x86-64-win32/copyright
  fi
}
copy_first() { # <to> <from>...
  local to=$1 from
  shift
  for from in "$@"; do
    if [ -s "$from" ]; then cp "$from" "$to"; return; fi
  done
  die "no licence file among: $*"
}

build() {
  case $OS in
    linux)
      [ -f /etc/alpine-release ] || die "the Linux program is built in Alpine, for musl (see README.md)"
      [ "$(uname -m)" = "$ARCH" ] || die "this computer is $(uname -m), not $ARCH"
      need gcc make readelf strip gzip tar xz apk
      STRIP=strip
      EXE=ffmpeg
      ;;
    windows)
      need gcc x86_64-w64-mingw32-gcc-win32 x86_64-w64-mingw32-strip x86_64-w64-mingw32-objdump make gzip tar xz
      STRIP=x86_64-w64-mingw32-strip
      EXE=ffmpeg.exe
      ;;
  esac
  [ "$ARCH" != x86_64 ] || need nasm

  get_source
  # Only what an earlier build made; the folders may be anybody's
  rm -rf "$WORK_DIR/ffmpeg-$FFMPEG_VERSION" "$OUT_DIR/licences"
  rm -f "$OUT_DIR"/crabaret-ffmpeg-* "$OUT_DIR"/configure-*.txt "$OUT_DIR/source.sha256"
  tar -C "$WORK_DIR" -xJf "$SOURCE_DIR/$TARBALL"

  local name="crabaret-ffmpeg-$VERSION-$OS-$ARCH" program="$WORK_DIR/ffmpeg-$FFMPEG_VERSION/$EXE"
  (
    cd "$WORK_DIR/ffmpeg-$FFMPEG_VERSION"
    # The source is unpacked inside somebody's repository perhaps; FFmpeg must not take its version from that one
    export GIT_CEILING_DIRECTORIES="$WORK_DIR"
    configure_flags
    ./configure "${FLAGS[@]}" || { tail -n 50 ffbuild/config.log; exit 1; }
    check_configured
    make -j"$JOBS"
    [ -f "$EXE" ] || die "make did not make $EXE"
    "$STRIP" "$EXE"
    { echo "# $name: the arguments of ./configure"; printf '%s\n' "${FLAGS[@]}"; } > "$OUT_DIR/configure-$OS-$ARCH.txt"
  )
  check_program "$program"
  licences "$OUT_DIR/licences"

  # One gzip member that holds the program alone, with no name or time in it
  gzip -9 -n -c "$program" > "$OUT_DIR/$name.gz"
  gzip -dc "$OUT_DIR/$name.gz" | cmp - "$program" || die "the packed program does not unpack to itself"

  local packed packed_sha unpacked unpacked_sha
  packed=$(size "$OUT_DIR/$name.gz")
  packed_sha=$(sha "$OUT_DIR/$name.gz")
  unpacked=$(size "$program")
  unpacked_sha=$(sha "$program")
  cat > "$OUT_DIR/$name.txt" <<EOF
packed=$packed
packed_sha256=$packed_sha
unpacked=$unpacked
sha256=$unpacked_sha
Build { os: "$OS", arch: "$ARCH", version: "$VERSION", url: "https://github.com/bee-zed/crabaret/releases/download/$RELEASE_TAG/$name.gz", packed: $packed, packed_sha256: "$packed_sha", unpacked: $unpacked, sha256: "$unpacked_sha" },
EOF
  sha "$SOURCE_DIR/$TARBALL" > "$OUT_DIR/source.sha256"
  echo
  cat "$OUT_DIR/$name.txt"
}

# --- Start ----------------------------------------------------------------------------------------------------------
TARGET=${1:-${TARGET:-}}
SOURCE_DIR=${SOURCE_DIR:-ffmpeg-source}
[[ $SOURCE_DIR == /* ]] || SOURCE_DIR="$PWD/$SOURCE_DIR"
RELEASE_TAG=${RELEASE_TAG:-ffmpeg-$VERSION}
JOBS=${JOBS:-$(nproc)}
case $TARGET in
  version) echo "$VERSION" ;;
  source) get_source ;;
  linux-x86_64 | linux-aarch64 | windows-x86_64)
    OS=${TARGET%%-*}
    ARCH=${TARGET#*-}
    WORK_DIR=${WORK_DIR:-ffmpeg-build/$TARGET}
    OUT_DIR=${OUT_DIR:-ffmpeg-out/$TARGET}
    # Full paths, because the build changes folders
    mkdir -p "$WORK_DIR" "$OUT_DIR"
    WORK_DIR=$(cd "$WORK_DIR" && pwd)
    OUT_DIR=$(cd "$OUT_DIR" && pwd)
    build
    ;;
  *) die "usage: build.sh linux-x86_64|linux-aarch64|windows-x86_64|source|version" ;;
esac
