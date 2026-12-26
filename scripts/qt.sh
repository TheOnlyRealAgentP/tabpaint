#!/usr/bin/env bash
# qt.sh : rebuild the parts of Qt that patches/qt changes, and put them into the folder with KDE's libraries
set -eu
cd "$(dirname "$0")/.."; root=$PWD; . ./versions.env; q=$root/work/qtbase; i=$root/work/src/_install
so=plugins/platforms/libplugins_platforms_qtforandroid_arm64-v8a.so
export ANDROID_SDK_ROOT=${ANDROID_HOME:?} ANDROID_NDK_ROOT=$ANDROID_HOME/ndk/$NDK ANDROID_NDK_HOST=linux-x86_64
if [ ! -d "$q" ]; then
  git clone -q --filter=blob:none --no-checkout "$QT_REPO" "$q"
  (cd "$q"; git sparse-checkout set --no-cone /.qmake.conf /src/plugins/platforms/android /src/android /src/3rdparty/android
   git checkout -q "$QT_BASE"; git apply "$root/patches/qt/qtbase-android.patch")
fi
# qmake writes next to the source tree: a shadow build outside it fails with "Cannot write cache file"
touch "$q/.qmake.stash"; cd "$q/src/plugins/platforms/android"
"$i/bin/qmake" android.pro ANDROID_ABIS=arm64-v8a CONFIG+=release; make -j"${JOBS:-6}"
"$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" --strip-unneeded -o "$i/$so" "$q/$so"
# the Java side: only the changed class, into the jar that is already there
t=$(mktemp -d); jar=$i/jar/QtAndroid.jar
"$JAVA_HOME/bin/javac" -nowarn -source 8 -target 8 -bootclasspath "$ANDROID_HOME/platforms/android-36/android.jar" -cp "$jar" -d "$t" "$q/src/android/jar/src/org/qtproject/qt5/android/QtLayout.java"
"$JAVA_HOME/bin/jar" uf "$jar" -C "$t" org; rm -r "$t"
