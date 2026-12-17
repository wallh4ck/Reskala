#!/bin/sh
set -eu

# Usage: ./Scripts/build-ipa.sh ABCDE12345
# The Team ID is taken from the first argument or DEVELOPMENT_TEAM.
ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
TEAM_ID="${1:-${DEVELOPMENT_TEAM:-}}"

if [ -z "$TEAM_ID" ]; then
    echo "Укажите Apple Team ID: $0 ABCDE12345" >&2
    exit 2
fi
if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "Для сборки .ipa установите полный Xcode и выберите его через xcode-select." >&2
    exit 1
fi

BUILD_DIR="$ROOT_DIR/build"
ARCHIVE_PATH="$BUILD_DIR/Reskala.xcarchive"
EXPORT_PATH="$BUILD_DIR/ipa"
EXPORT_OPTIONS="$BUILD_DIR/ExportOptions.plist"
rm -rf "$ARCHIVE_PATH" "$EXPORT_PATH"
mkdir -p "$BUILD_DIR"

xcodebuild \
    -project "$ROOT_DIR/Reskala.xcodeproj" \
    -scheme Reskala \
    -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE_PATH" \
    -allowProvisioningUpdates \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    CODE_SIGN_STYLE=Automatic \
    archive

cat > "$EXPORT_OPTIONS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>teamID</key>
    <string>$TEAM_ID</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>compileBitcode</key>
    <false/>
    <key>stripSwiftSymbols</key>
    <true/>
</dict>
</plist>
PLIST

xcodebuild \
    -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportPath "$EXPORT_PATH" \
    -exportOptionsPlist "$EXPORT_OPTIONS" \
    -allowProvisioningUpdates

echo "\nГотово: $EXPORT_PATH/Reskala.ipa"
