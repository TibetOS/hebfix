#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="HebFix"
BUNDLE_ID="com.tibetos.hebfix"
VERSION="${VERSION:-0.1.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
APP_DIR="${APP_DIR:-$PWD/$APP_NAME.app}"
# Prefer an explicit hash when the human-readable name is ambiguous in Keychain.
DEV_IDENTITY="${CODESIGN_IDENTITY:-}"
if [[ -z "$DEV_IDENTITY" ]]; then
  DEV_IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
    | awk '/Apple Development: galtibet@gmail.com \(NXVYDJC69A\)/ { print $2; exit }')"
fi
if [[ -z "$DEV_IDENTITY" ]]; then
  DEV_IDENTITY="Apple Development: galtibet@gmail.com (NXVYDJC69A)"
fi

swift build -c release --product "$APP_NAME"
BIN_PATH="$(swift build -c release --show-bin-path)/$APP_NAME"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/$APP_NAME"

cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>$BUILD_NUMBER</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026 TibetOS. MIT License.</string>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
                <string>Convert Keyboard Layout</string>
            </dict>
            <key>NSMessage</key>
            <string>convertKeyboardLayout</string>
            <key>NSPortName</key>
            <string>$APP_NAME</string>
            <key>NSSendTypes</key>
            <array>
                <string>public.utf8-plain-text</string>
                <string>NSStringPboardType</string>
            </array>
            <key>NSReturnTypes</key>
            <array>
                <string>public.utf8-plain-text</string>
                <string>NSStringPboardType</string>
            </array>
            <key>NSRequiredContext</key>
            <dict/>
        </dict>
    </array>
</dict>
</plist>
PLIST

plutil -lint "$APP_DIR/Contents/Info.plist" >/dev/null

SIGN_MODE="ad-hoc"
if codesign --force --options runtime --sign "$DEV_IDENTITY" "$APP_DIR" 2>/tmp/hebfix-codesign.err; then
    SIGN_MODE="apple-development"
    echo "Signed with: $DEV_IDENTITY"
else
    echo "Apple Development signing failed; falling back to ad-hoc." >&2
    if [[ -f /tmp/hebfix-codesign.err ]]; then
        sed -n '1,20p' /tmp/hebfix-codesign.err >&2 || true
    fi
    codesign --force --sign - "$APP_DIR"
    echo "Signed ad-hoc. TCC may reset after rebuild; see README."
fi

echo "Built $APP_DIR (signing: $SIGN_MODE)"
