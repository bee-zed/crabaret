#!/usr/bin/env bash
# On GitHub: puts a folder of files into a draft release, made if it is not there. Never publishes.
# usage: draft.sh <tag> <folder>      needs GH_TOKEN, GITHUB_REPOSITORY and GITHUB_SHA
# The release is marked as a pre-release too: GitHub never takes such a one for the "latest", which the server
# reads to find its updates.
set -euo pipefail
D=$1
F=$2
export GH_REPO=$GITHUB_REPOSITORY
die() { echo "$*" >&2; exit 1; }
[[ $D =~ ^ffmpeg-[0-9]+\.[0-9]+(\.[0-9]+)?-[0-9]+$ ]] || die "Not a tag for an FFmpeg release: $D"
still_draft() { [ "$(gh release view "$D" --json isDraft --jq .isDraft)" = true ] || die "$D is not a draft. Nothing was changed."; }

work=$(mktemp -d)
if ! gh release view "$D" >/dev/null 2>"$work/error"; then
  grep -q 'release not found' "$work/error" || die "Cannot look for $D: $(cat "$work/error")"
  gh release create "$D" --draft --prerelease --latest=false --target "$GITHUB_SHA" --title "FFmpeg add-on ${D#ffmpeg-}" \
    --notes "The converter that the Crabaret server downloads: FFmpeg with x264, for sound and for smaller pictures. Under the GPL 2 or later because of x264; the sources of both are here. See README.txt."
fi
still_draft
gh release upload "$D" --clobber "$F"/*
# A draft that was already there may lack the mark
gh release edit "$D" --draft=true --prerelease --latest=false
# GitHub's own checksums of what it received
(cd "$F" && sha256sum -- * | awk '{print $2" sha256:"$1}' | LC_ALL=C sort) > "$work/sent"
gh release view "$D" --json assets --jq '.assets[]|"\(.name) \(.digest)"' | LC_ALL=C sort > "$work/there"
diff "$work/sent" "$work/there" || die "What is in the draft differs from what was built (or other files are in it)"
still_draft
echo "$(wc -l < "$work/there") files are in the draft $D. It is not published."
