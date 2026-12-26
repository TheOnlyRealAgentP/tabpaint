#!/usr/bin/env bash
# export.sh SOURCE_TREE : write the changes of a work tree back into patches/krita, one file per commit
set -eu
src=$(realpath "$1"); cd "$(dirname "$0")/.."; . ./versions.env; out=patches/krita; g(){ git -C "$src" "$@"; }
[ -z "$(g status --porcelain -- . ':!.kde-ci.yml')" ] || { echo "commit the changes in $src first"; exit 1; }
rm -f "$out"/*.patch; n=1
for c in $(g log --reverse --format=%h "$KRITA_BASE..HEAD"); do
  f=$(g log -1 --format=%f "$c" | cut -c1-60); { g log -1 --format=%B "$c" | grep -v '^Co-Authored-By'; g diff --binary --full-index "$c^" "$c"; } > "$out/$(printf %04d $n)-$f.patch"; n=$((n+1)); done
# the patches must give exactly the same files
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; export GIT_INDEX_FILE=$t/index; g read-tree "$KRITA_BASE"
for p in "$out"/*.patch; do g apply --cached --binary --whitespace=nowarn "$PWD/$p"; done
[ "$(g write-tree)" = "$(g rev-parse 'HEAD^{tree}')" ] && echo "$((n-1)) patches, same as the source tree" || { echo "the patches do not give the same files"; exit 1; }
