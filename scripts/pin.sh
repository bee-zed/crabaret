#!/bin/bash
# Points the submodules at the newest commits that are on GitHub, without downloading them. Then look at the change and commit it.
set -euo pipefail; cd "$(dirname "$0")/.."
for m in server android web website; do
  c=$(git ls-remote "$(git config -f .gitmodules "submodule.$m.url")" HEAD | cut -f1); [ -n "$c" ] || { echo "$m: no answer"; exit 1; }
  git update-index --add --cacheinfo "160000,$c,$m"; echo "$m $c"
done
