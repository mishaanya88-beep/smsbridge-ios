#!/bin/bash
# Сборка iOS-приложения SMS Bridge в .ipa.
# Запускается на macOS (локально или на GitHub Actions) с установленным Xcode и ldid в PATH.
set -euo pipefail

APP_NAME="SmsBridge"
SRC_DIR="Sources"
SDKROOT="$(xcrun --sdk iphoneos --show-sdk-path)"
FLAGS="-arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -isysroot $SDKROOT -I$SRC_DIR"

rm -rf build Payload
mkdir -p build/obj "Payload/$APP_NAME.app"

OBJ=""
for f in "$SRC_DIR"/*.m; do
  o="build/obj/$(basename "$f" .m).o"
  xcrun --sdk iphoneos clang $FLAGS -c "$f" -o "$o"
  OBJ="$OBJ $o"
done

xcrun --sdk iphoneos clang $FLAGS \
  -framework UIKit -framework Foundation -framework CoreTelephony \
  $OBJ -o "build/$APP_NAME"

cp "build/$APP_NAME" "Payload/$APP_NAME.app/$APP_NAME"
cp "Info.plist" "Payload/$APP_NAME.app/Info.plist"

# Фейк-подпись с приватным entitlement для отправки SMS (jailbreak).
ldid -Sentitlements.plist "Payload/$APP_NAME.app/$APP_NAME"

rm -f "$APP_NAME.ipa"
ditto -c -k --keepParent "Payload" "$APP_NAME.ipa"

echo "OK: $APP_NAME.ipa"
