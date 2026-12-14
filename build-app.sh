#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
APP_PATH="$ROOT_DIR/build/Logo Light.app"
CONTENTS_PATH="$APP_PATH/Contents"
ICONSET_PATH="$ROOT_DIR/build/LogoLight.iconset"

cd "$ROOT_DIR"
swift build -c release

rm -rf "$APP_PATH"
rm -rf "$ICONSET_PATH"
mkdir -p "$CONTENTS_PATH/MacOS" "$CONTENTS_PATH/Library/LaunchDaemons" "$CONTENTS_PATH/Resources"
cp "$ROOT_DIR/.build/release/LogoLight" "$CONTENTS_PATH/MacOS/LogoLight"
cp "$ROOT_DIR/.build/release/LogoLightHelper" "$CONTENTS_PATH/MacOS/LogoLightHelper"

swift "$ROOT_DIR/Scripts/GenerateAppIcon.swift" "$ICONSET_PATH"
iconutil --convert icns "$ICONSET_PATH" --output "$CONTENTS_PATH/Resources/LogoLight.icns"
rm -rf "$ICONSET_PATH"

cat > "$CONTENTS_PATH/Library/LaunchDaemons/local.codex.LogoLight.Helper.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>local.codex.LogoLight.Helper</string>
    <key>BundleProgram</key>
    <string>Contents/MacOS/LogoLightHelper</string>
    <key>MachServices</key>
    <dict>
        <key>local.codex.LogoLight.Helper</key>
        <true/>
    </dict>
</dict>
</plist>
PLIST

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
    <key>CFBundleIconFile</key>
    <string>LogoLight.icns</string>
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
xattr -cr "$APP_PATH"
codesign --force --deep --sign - "$APP_PATH"
printf 'Built: %s\n' "$APP_PATH"
