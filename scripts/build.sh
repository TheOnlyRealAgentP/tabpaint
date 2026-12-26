#!/usr/bin/env bash
# build.sh configure|build|app : cross-compile TabPaint the way KDE's CI builds Krita, then make the APK and the bundle for Google Play
# Needs: cmake, ninja, ccache, gettext, ANDROID_HOME with platform 36 and the NDK of versions.env, JAVA_HOME with Java 21.
# JOBS and MEM (such as 6 and 10G) limit how much of the computer it takes. TAB_KEYSTORE and TAB_KEY_PASSWORD_FILE name your signing key.
set -eu
what=$1; cd "$(dirname "$0")/.."; . ./versions.env; w=$PWD/work; src=$w/src; deps=$src/_install
export KDECI_WORKDIR_PATH=$w/build KDECI_SHARED_INSTALL_PATH=$deps KDECI_ANDROID_ABI=arm64-v8a
# the build folder must be outside the source tree, or androiddeployqt skips the QML modules
b=$KDECI_WORKDIR_PATH/krita/_build; mkdir -p "$b"
export ANDROID_SDK_ROOT=${ANDROID_HOME:?} KDECI_ANDROID_SDK_ROOT=$ANDROID_HOME KDECI_ANDROID_NDK_ROOT=$ANDROID_HOME/ndk/$NDK
export ANDROID_NDK_ROOT=$KDECI_ANDROID_NDK_ROOT ANDROID_NDK_HOME=$KDECI_ANDROID_NDK_ROOT
export PATH=$w/venv/bin:$deps/bin:$PATH CCACHE_BASEDIR=$w CCACHE_NOHASHDIR=1
export PKG_CONFIG_LIBDIR=$deps/lib/pkgconfig:$deps/share/pkgconfig PKG_CONFIG_PATH= XDG_DATA_DIRS=$deps/share:/usr/share
map="-ffile-prefix-map=$src=/krita -ffile-prefix-map=$b=/build -ffile-prefix-map=$ANDROID_NDK_ROOT=/ndk"
cap(){ systemd-run --user --scope -q -p MemoryMax="${MEM:-10G}" -p MemorySwapMax=2G nice -n 12 "$@"; }
case $what in
configure) cap cmake -G Ninja -S "$src" -B "$b" -DCMAKE_BUILD_TYPE=Release -DHIDE_SAFE_ASSERTS=ON -DBUILD_TESTING=OFF -DGETTEXT_MSGFMT_EXECUTABLE="$(command -v msgfmt)" \
  -DCMAKE_INSTALL_PREFIX="$deps" -DCMAKE_TOOLCHAIN_FILE="$src/krita-deps-management/tools/android-toolchain-krita.cmake" \
  -DCMAKE_C_FLAGS="$map" -DCMAKE_CXX_FLAGS="$map" -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache ;;
build) cap ninja -C "$b" -j"${JOBS:-6}" install ;;
app) cd "$w/build/krita"; cap python3 "$src/build-tools/ci-scripts/build-android-package.py" --package-type release; ls -lh _packaging ;;
*) sed -n 2,5p "$0"; exit 1 ;;
esac
