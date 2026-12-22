#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${OUT_DIR:-build}"
app="$out/Mac Unlock Alert.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build/Alert.iconset
export CLANG_MODULE_CACHE_PATH="$PWD/.cache"
for arch in arm64 x86_64; do
    swiftc -target "$arch-apple-macos14.0" Sources/*.swift -o "build/$arch"
done
lipo -create build/arm64 build/x86_64 -output "$app/Contents/MacOS/MacUnlockAlert"
swiftc Tools/Icon.swift -o build/Icon
build/Icon
iconutil -c icns build/Alert.iconset -o "$app/Contents/Resources/Alert.icns"
swiftc Tools/Backdrop.swift -o build/Backdrop
build/Backdrop
tiffutil -cathidpicheck build/Install.png build/Install@2x.png -out "$app/Contents/Resources/Install.tiff"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp -R Resources/*.lproj "$app/Contents/Resources/"
cp LICENSE "$app/Contents/Resources/LICENSE"
codesign --force --sign - "$app"
codesign --verify --strict --verbose "$app"
ditto -c -k --keepParent "$app" "$out/MacUnlockAlert.zip"
