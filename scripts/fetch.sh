#!/usr/bin/env bash
# fetch.sh : download Krita at the pinned commit, put the changes on it, and get KDE's prebuilt Android libraries (about 3 GB in all)
set -eu
cd "$(dirname "$0")/.."; root=$PWD; . ./versions.env; mkdir -p work; cd work
at(){ [ -d "$2" ] || git clone -q --filter=blob:none --no-checkout "$1" "$2"; git -C "$2" checkout -q "$3"; }
at "$DEPS_REPO" deps "$DEPS_BASE"; at "$CI_REPO" deps/ci-utilities "$CI_BASE"
if [ ! -d src ]; then
  at "$KRITA_REPO" src "$KRITA_BASE"
  for p in "$root"/patches/krita/*.patch; do echo "$p"; git -C src apply --index --binary --whitespace=nowarn "$p"; done
  ln -s "$PWD/deps" src/krita-deps-management
fi
[ -d venv ] || { python3 -m venv venv; venv/bin/pip -q install -r deps/requirements.txt; }
(cd src; "$root/work/venv/bin/python" -u krita-deps-management/tools/setup-env.py --full-krita-env -v "$root/work/venv" -r "$PWD" --android-abi arm64-v8a)
git -C src checkout -q .kde-ci.yml   # setup-env writes the list of libraries into it
"$root/scripts/qt.sh"; echo "ready: $PWD/src"
