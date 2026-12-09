#!/bin/zsh
# 打包可分发的 EVERYAI.dmg（不含任何个人数据：Key、设置、词库都不在 app 里）
set -e
cd "$(dirname "$0")"
OUT="$PWD/dist"; STAGE="$(mktemp -d)"
APP="$STAGE/EVERYAI.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$OUT"
swiftc -O -swift-version 5 -target arm64-apple-macosx14.0 \
  -import-objc-header Sources/MTBridge.h Sources/*.swift -o "$APP/Contents/MacOS/EVERYAI"
mkdir -p "$STAGE/icon.iconset"; swift make_icon.swift "$STAGE/icon.iconset"
iconutil -c icns "$STAGE/icon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"; rm -rf "$STAGE/icon.iconset"
cp Resources/l10n.json "$APP/Contents/Resources/l10n.json"
# 复用 install.sh 里的 Info.plist
sed -n '/<?xml/,/<\/plist>/p' install.sh > "$APP/Contents/Info.plist"
codesign --force --sign - --identifier local.everyai "$APP"
cp dist/安装说明.txt "$STAGE/安装说明.txt"
ln -s /Applications "$STAGE/应用程序"
rm -f "$OUT/EVERYAI.dmg"
hdiutil create -volname "EVERYAI" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$OUT/EVERYAI.dmg" >/dev/null
rm -rf "$STAGE"
echo "已生成: $OUT/EVERYAI.dmg"
