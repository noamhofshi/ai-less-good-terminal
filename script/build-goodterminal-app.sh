#!/usr/bin/env bash
# Builds a minimal GoodTerminal.app bundle on macOS for GoodTerminal.
#
# Prerequisites:
#   - target/release/goodterminal already built (cargo build --release --bin goodterminal)
#
# Usage:
#   script/build-goodterminal-app.sh
#
# Output:
#   ./GoodTerminal.app   (drag into /Applications)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

BIN="target/release/goodterminal"
APP="GoodTerminal.app"
APP_VERSION="0.5.10"
APP_SHORT_VERSION="0.5.10-lite"
APP_IDENTIFIER="dev.goodterminal.GoodTerminal"
SRC_PNG="app/channels/oss/icon/no-padding/512x512.png"

if [[ ! -f "$BIN" ]]; then
    echo "Error: $BIN not found. Run: cargo build --release --bin goodterminal" >&2
    exit 1
fi

if [[ ! -f "$SRC_PNG" ]]; then
    echo "Error: source icon $SRC_PNG not found." >&2
    exit 1
fi

# Wipe any prior bundle
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# 1) Copy the binary
cp "$BIN" "$APP/Contents/MacOS/goodterminal"
chmod +x "$APP/Contents/MacOS/goodterminal"

# 2) Convert the app icon to the macOS bundle format.
sips -s format icns "$SRC_PNG" --out "$APP/Contents/Resources/AppIcon.icns" >/dev/null

# 3) Info.plist
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>GoodTerminal</string>
    <key>CFBundleDisplayName</key>
    <string>GoodTerminal</string>
    <key>CFBundleIdentifier</key>
    <string>$APP_IDENTIFIER</string>
    <key>CFBundleVersion</key>
    <string>$APP_VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$APP_SHORT_VERSION</string>
    <key>CFBundleExecutable</key>
    <string>goodterminal</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleSignature</key>
    <string>GTRM</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.developer-tools</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.14</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLName</key>
            <string>GoodTerminal</string>
            <key>CFBundleURLSchemes</key>
            <array><string>goodterminal</string></array>
        </dict>
    </array>
    <key>NSHumanReadableCopyright</key>
    <string>© Denver Technologies, Inc. and GoodTerminal contributors — AGPL-3.0-only</string>
</dict>
</plist>
EOF

# 4) Ad-hoc codesign so Gatekeeper does not refuse the binary outright.
codesign --force --deep --sign - "$APP" >/dev/null

echo "Built $APP ($(du -sh "$APP" | awk '{print $1}'))"
echo "  Identifier: $APP_IDENTIFIER"
echo "  Version:    $APP_SHORT_VERSION"
echo "Drag $APP into /Applications, or run: open $APP"
