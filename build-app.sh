#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
APP_PATH="$ROOT_DIR/build/Logo Light.app"
CONTENTS_PATH="$APP_PATH/Contents"

cd "$ROOT_DIR"
swift build -c release --product LogoLight

rm -rf "$APP_PATH"
mkdir -p "$CONTENTS_PATH/MacOS"
cp "$ROOT_DIR/.build/release/LogoLight" "$CONTENTS_PATH/MacOS/LogoLight"

cat > "$CONTENTS_PATH/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>LogoLight</string>
    <key>CFBundleIdentifier</key>
    <string>local.codex.LogoLight</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Logo Light</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

plutil -lint "$CONTENTS_PATH/Info.plist"
codesign --force --deep --sign - "$APP_PATH"
printf 'Built: %s\n' "$APP_PATH"
