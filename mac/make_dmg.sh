#!/bin/zsh
# 打包可分发的 EVERYAI.dmg（不含任何个人数据：Key、设置、词库都不在 app 里）
set -e
cd "$(dirname "$0")"
# 出厂检查（只在官方工作区里跑，要用到旁边的 CREADUCK-API 法律文件和 CDK）；公开源码里 legal/ 和 NOTICE 已经是生成好的
if [ -d ../CreaDuckAPI/Resources/legal ] || [ -n "$LEGAL_DIR" ]; then node tools/charter-check.js; else echo "跳过出厂检查（公开源码构建）"; fi
OUT="${OUT:-$PWD/dist}"; DMG="$OUT/${DMG_NAME:-EVERYAI.dmg}"   # 可用环境变量换输出文件夹和文件名
STAGE="$(mktemp -d)"
APP="$STAGE/EVERYAI.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$OUT"
swiftc -O -swift-version 5 -target arm64-apple-macosx14.0 \
  -import-objc-header Sources/MTBridge.h Sources/*.swift -o "$APP/Contents/MacOS/EVERYAI"
mkdir -p "$STAGE/icon.iconset"; swift make_icon.swift "$STAGE/icon.iconset"
rm -rf "$STAGE/icon.iconset"
cp Resources/UI/EveryAI.icns "$APP/Contents/Resources/AppIcon.icns"   # 设计稿 1.0 的图标
cp -R Resources/UI "$APP/Contents/Resources/UI"
cp Resources/l10n.json "$APP/Contents/Resources/l10n.json"
cp -R charter.json LICENSE NOTICE legal "$APP/Contents/Resources/"   # 章程、许可证、署名、法律文件
# 复用 install.sh 里的 Info.plist
sed -n '/<?xml/,/<\/plist>/p' install.sh > "$APP/Contents/Info.plist"
codesign --force --sign - --identifier local.everyai "$APP"
cp 安装说明.txt "$STAGE/安装说明.txt"
ln -s /Applications "$STAGE/应用程序"
rm -f "$DMG"
hdiutil create -volname "EVERYAI" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"
echo "已生成: $DMG"
