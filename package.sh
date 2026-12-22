#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
export OUT_DIR="build/$version"
export CLANG_MODULE_CACHE_PATH="$PWD/.cache"
bash build.sh
image="$OUT_DIR/MacUnlockAlert.dmg"
build/dmg-env/bin/python3 Tools/dmg.py "$OUT_DIR/Mac Unlock Alert.app" "$image"
hdiutil verify "$image"
(cd "$OUT_DIR" && shasum -a 256 "MacUnlockAlert.dmg" > SHA256SUMS && shasum -a 256 -c SHA256SUMS)
