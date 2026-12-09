#!/bin/zsh
# 编译 EVERYAI 并安装到 /Applications
set -e
cd "$(dirname "$0")"
APP="/Applications/EVERYAI.app"
rm -rf "$HOME/Applications/EVERYAI.app"  # 旧位置不留副本
BUILD="$(mktemp -d)"

swiftc -O -swift-version 5 -target arm64-apple-macosx14.0 \
  -import-objc-header Sources/MTBridge.h Sources/*.swift \
  -o "$BUILD/EVERYAI"

mkdir -p "$BUILD/AppIcon.iconset"
swift make_icon.swift "$BUILD/AppIcon.iconset"
iconutil -c icns "$BUILD/AppIcon.iconset" -o "$BUILD/AppIcon.icns"

pkill -x EVERYAI 2>/dev/null || true
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BUILD/EVERYAI" "$APP/Contents/MacOS/EVERYAI"
cp "$BUILD/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp Resources/l10n.json "$APP/Contents/Resources/l10n.json"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.everyai</string>
  <key>CFBundleName</key><string>EVERYAI</string>
  <key>CFBundleDisplayName</key><string>EVERYAI</string>
  <key>CFBundleExecutable</key><string>EVERYAI</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSMicrophoneUsageDescription</key><string>EVERYAI 需要听你说话，把语音变成给 AI 的指令。</string>
  <key>NSSpeechRecognitionUsageDescription</key><string>EVERYAI 用系统语音识别把你说的话转成文字。</string>
</dict></plist>
PLIST

codesign --force --sign - --identifier local.everyai "$APP"
rm -rf "$BUILD"
echo "已安装: $APP"
