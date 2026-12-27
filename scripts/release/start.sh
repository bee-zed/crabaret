#!/bin/bash
# Here, on the computer that has the signing key: makes a draft, puts the signed apps into it, and starts the build on GitHub. Publishes nothing.
# usage: scripts/release/start.sh <version> <folder with crabaret-<version>.apk, crabaret-server-<version>-arm64.apk and -arm32.apk> [draft, normally v<version>]
# Pin and push the submodules first (scripts/pin.sh). Needs gh, signed in.
set -euo pipefail; V=$1; F=$(realpath "$2"); D=${3:-v$V}; cd "$(dirname "$0")/../.."; R=bee-zed/crabaret; BRANCH=$(git branch --show-current)
[ -z "$(git status --porcelain --ignore-submodules)" ] && [ "$(git rev-parse HEAD)" = "$(git ls-remote origin "refs/heads/$BRANCH" | cut -f1)" ] || { echo "Commit and push first."; exit 1; }
FILES=("$F/crabaret-$V.apk" "$F/crabaret-server-$V-arm64.apk" "$F/crabaret-server-$V-arm32.apk"); ls -l "${FILES[@]}"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for m in server web; do
  URL=$(git config -f .gitmodules "submodule.$m.url"); PIN=$(git ls-tree HEAD "$m" | awk '{print $3}'); [ "$(gh repo view "$URL" --json visibility --jq .visibility)" != PUBLIC ] || continue
  echo "$m is private: its sources go into the draft, and are taken out again at the end"
  for c in "${SOURCES:-.}/$m" "../crabaret-$m"; do [ "$(git -C "$c" rev-parse -q --verify "$PIN^{commit}" 2>/dev/null)" = "$PIN" ] && break; done
  git -C "$c" cat-file commit "$PIN" > "$T/commit"; git -C "$c" archive --format=tar -o "$T/files.tar" "$PIN"; tar -C "$T" -czf "$T/source-$m.tar.gz" commit files.tar; FILES+=("$T/source-$m.tar.gz")
done
S=$(gh release view "$D" -R $R --json isDraft --jq .isDraft 2>/dev/null || echo none); [ "$S" != false ] || { echo "$D is published already."; exit 1; }
# Publishing makes the tag there, so a draft from an earlier attempt has to follow
if [ "$S" = true ]; then gh release edit "$D" -R $R --target "$(git rev-parse HEAD)" >/dev/null; else gh release create "$D" -R $R --draft --title "Crabaret $V" --notes "" --target "$(git rev-parse HEAD)"; fi
# One after the other, again when the connection drops, and not what has arrived already
there() { gh release view "$D" -R $R --json assets --jq ".assets[]|select(.name==\"$(basename "$1")\" and .state==\"uploaded\").digest" 2>/dev/null; }
for f in "${FILES[@]}"; do S="sha256:$(sha256sum "$f" | cut -d' ' -f1)"
  for n in 1 2 3 4 5 6; do [ "$(there "$f")" = "$S" ] && { echo "$(basename "$f") is there"; continue 2; }; timeout 400 gh release upload "$D" -R $R --clobber "$f" || sleep 5; done
  [ "$(there "$f")" = "$S" ] || { echo "$(basename "$f") did not arrive. Start this again."; exit 1; }
done
gh workflow run release.yml -R $R --ref "$BRANCH" -f "version=$V" -f "draft=$D"; echo "Started. Look at it with: gh run list -R $R"
