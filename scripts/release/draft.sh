#!/bin/bash
# On GitHub: what the workflow does with the draft. Never publishes.
#   draft.sh take <version> <draft> <folder>      takes the signed apps (and the sources of private parts), and checks the apps
#   draft.sh fill <version> <draft> <folder> <versionCode>   checks all files with latest.py, puts them into the draft, and looks at the result
set -euo pipefail; V=$2; D=$3; F=$4; cd "$(dirname "$0")/../.."; export GH_REPO=$GITHUB_REPOSITORY
# The certificate of the apps, which phones compare before they install an update. It is not a secret.
SIGNER=7d8fead7b25b7217e18f849abcfc4587c9bafa760b19399bccf8aa510184d623
still_draft() { [ "$(gh release view "$D" --json isDraft --jq .isDraft)" = true ] || { echo "$D is not a draft. Nothing was changed."; exit 1; }; }
still_draft
case $1 in
take)
  mkdir -p "$F/apps" "$F/sources"; gh release download "$D" -D "$F/apps" -p '*.apk'; gh release download "$D" -D "$F/sources" -p 'source-*.tar.gz' 2>/dev/null || true
  B=$(dirname "$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | sort -V | tail -1)"); CODES=""
  for i in "crabaret-$V.apk com.crabaret.app -" "crabaret-server-$V-arm64.apk com.crabaret.hub arm64-v8a" "crabaret-server-$V-arm32.apk com.crabaret.hub armeabi-v7a"; do
    read -r n id cpu <<<"$i"; I=$("$B/aapt2" dump badging "$F/apps/$n"); grep -q "^package: name='$id' .*versionName='$V'" <<<"$I" || { echo "$n is not $id $V"; exit 1; }
    [ "$cpu" = - ] || grep -q "^native-code: '$cpu'$" <<<"$I" || { echo "$n is not for $cpu"; exit 1; }; ! grep -q application-debuggable <<<"$I" || { echo "$n is a debug build"; exit 1; }
    CODES+="$(sed -n "s/^package: .*versionCode='\([0-9]*\)'.*/\1/p" <<<"$I") "; C=$("$B/apksigner" verify --print-certs "$F/apps/$n" | grep -oi 'certificate SHA-256 digest: .*' | sed 's/.*: //' | sort -u)
    if [ "$C" != "$SIGNER" ]; then echo "$n is signed by somebody else: $C"; [ "$D" != "v$V" ] || exit 1; echo "(allowed, because $D is only a trial)"; fi
  done
  [ "$(ls "$F/apps" | wc -l)" = 3 ] || { echo "Other apps are in the draft"; ls "$F/apps"; exit 1; }
  [ "$(tr ' ' '\n' <<<"$CODES" | sort -u | grep -c .)" = 1 ] || { echo "The apps have different version codes: $CODES"; exit 1; }; echo "code=${CODES%% *}" >> "$GITHUB_OUTPUT"; echo "Apps for $V, version code ${CODES%% *}";;
fill)
  scripts/latest.py "$V" "$5" "$F"; cat "$F/SHA256SUMS"; still_draft
  gh release upload "$D" --clobber "$F"/*
  gh release view "$D" --json assets --jq '.assets[].name' | { grep '^source-.*\.tar\.gz$' || true; } | while read -r n; do gh release delete-asset "$D" "$n" -y; done
  # GitHub's own checksums of what it received
  ( cd "$F"; sha256sum * | awk '{print $2" sha256:"$1}' | sort ) > /tmp/sent; gh release view "$D" --json assets --jq '.assets[]|"\(.name) \(.digest)"' | sort > /tmp/there; diff /tmp/sent /tmp/there
  still_draft; echo "$(wc -l < /tmp/there) files are in the draft $D. It is not published.";;
esac
