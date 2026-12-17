#!/bin/sh
set -eu

# Local unsigned Xcode-free build for iOS 16 + ad-hoc signature for TrollStore.
ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
TOOLS_DIR="${IOS_DEV_TOOLS_DIR:-$HOME/Projects/Tooling}"
SWIFTC="$TOOLS_DIR/swift-5.8.1/usr/bin/swiftc"
SDK="$TOOLS_DIR/theos/sdks/iPhoneOS16.5.sdk"
LDID="$TOOLS_DIR/bin/ldid"
BUILD_DIR="$ROOT_DIR/build/trollstore"
APP_PATH="$BUILD_DIR/package/Payload/Reskala.app"
OUTPUT_IPA="$ROOT_DIR/build/Reskala-TrollStore.ipa"

for REQUIRED in "$SWIFTC" "$LDID"; do
    if [ ! -x "$REQUIRED" ]; then
        echo "Не найден инструмент: $REQUIRED" >&2
        exit 1
    fi
done
if [ ! -d "$SDK" ]; then
    echo "Не найден iOS 16.5 SDK: $SDK" >&2
    exit 1
fi

rm -rf "$BUILD_DIR" "$OUTPUT_IPA"
mkdir -p "$APP_PATH"

"$SWIFTC" \
    -target arm64-apple-ios16.0 \
    -sdk "$SDK" \
    -swift-version 5 \
    -module-name Reskala \
    -emit-executable \
    $(find "$ROOT_DIR/Reskala" -name '*.swift' -type f | sort) \
    -framework SwiftUI \
    -framework UIKit \
    -framework UniformTypeIdentifiers \
    -o "$APP_PATH/Reskala"

cp "$ROOT_DIR/Reskala/Resources/Info.manual.plist" "$APP_PATH/Info.plist"
ICON="$ROOT_DIR/Reskala/Resources/Assets.xcassets/AppIcon.appiconset/Reskala-1024.png"
cp "$ICON" "$APP_PATH/AppIcon60x60@2x.png"
cp "$ICON" "$APP_PATH/AppIcon60x60@3x.png"
sips -z 120 120 "$APP_PATH/AppIcon60x60@2x.png" >/dev/null
sips -z 180 180 "$APP_PATH/AppIcon60x60@3x.png" >/dev/null

chmod 755 "$APP_PATH/Reskala"
"$LDID" -S "$APP_PATH/Reskala"

(
    cd "$BUILD_DIR/package"
    zip -qry "$OUTPUT_IPA" Payload
)

echo "\nГотово: $OUTPUT_IPA"
echo "arm64, iOS 16+, ad-hoc signature. Установите через TrollStore."
