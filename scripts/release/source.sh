#!/bin/bash
# On GitHub: brings the sources of a pinned submodule. usage: source.sh <submodule> <new folder> [folder with source-<submodule>.tar.gz]
# A public repository is asked for exactly the pinned commit. While it is private, this repository's token cannot read it; then the file
# from the draft is taken instead (scripts/release/start.sh puts it there), and must be exactly the pinned commit too.
set -euo pipefail; M=$1; mkdir -p "$2"; OUT=$(realpath "$2"); FILE=${3:+$(realpath -m "$3")/source-$M.tar.gz}
PIN=$(git ls-tree HEAD "$M" | awk '$2=="commit"{print $3}'); URL=$(git config -f .gitmodules "submodule.$M.url"); [ -n "$PIN" ]; cd "$OUT"; git init -q
if GIT_TERMINAL_PROMPT=0 git fetch -q --depth 1 "$URL" "$PIN" 2>/dev/null; then git checkout -q FETCH_HEAD; echo "$M $PIN from $URL"
elif [ -n "$FILE" ] && [ -f "$FILE" ]; then
  T=$(mktemp -d); tar -C "$T" -xzf "$FILE"; [ "$(git hash-object -w -t commit --stdin < "$T/commit")" = "$PIN" ] || { echo "The file in the draft is not the pinned commit of $M"; exit 1; }
  tar -xf "$T/files.tar"; git -c core.autocrlf=false add -A -f; [ "tree $(git write-tree)" = "$(head -1 "$T/commit")" ] || { echo "The files in the draft differ from the pinned commit of $M"; exit 1; }; echo "$PIN" > .git/shallow; git reset -q "$PIN"; echo "$M $PIN from the file in the draft"
else echo "Cannot read $M ($URL). If it is private, use scripts/release/start.sh."; exit 1; fi
