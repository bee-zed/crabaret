#!/usr/bin/env bash
# All of test.py in one go, on Linux: makes the films, converts them with the program, judges the results.
# usage: test.sh <our ffmpeg> [new folder for films and results]
# Needs python3, and a full ffmpeg with ffprobe (and mkvmerge for one film), which are only tools here.
# ANY_LICENCE=1 tries another FFmpeg without judging its licence.
set -euo pipefail
PROGRAM=${1:?usage: test.sh <ffmpeg> [folder]}
WORK=${2:-ffmpeg-test}
HERE=$(cd "$(dirname "$0")" && pwd)
LICENCE=()
[ "${ANY_LICENCE:-}" != 1 ] || LICENCE=(--any-licence)
python3 -I "$HERE/test.py" make --out "$WORK/films"
python3 -I "$HERE/test.py" convert --ffmpeg "$PROGRAM" --films "$WORK/films" --out "$WORK/results" ${LICENCE[@]+"${LICENCE[@]}"}
python3 -I "$HERE/test.py" check --films "$WORK/films" "$WORK/results"
