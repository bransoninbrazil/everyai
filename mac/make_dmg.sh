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
xattr -cr "$APP"
codesign --force --deep --sign - --identifier com.creaduck.everyai "$APP"; codesign --verify --deep --strict "$APP"
# 个人信息检查：命中就停，不出安装包。放行：公开的源码地址、对外邮箱、程序里接旧设置用的旧标识
CHK="$(mktemp -d)"; cp -R "$APP/Contents" "$CHK/c"; cp 安装说明.txt "$CHK/"; strings -a "$APP/Contents/MacOS/EVERYAI" > "$CHK/c/MacOS/EVERYAI"
HIT="$(grep -rnoiE '.{0,24}branson.{0,24}|/Users/[A-Za-z0-9_]+|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.(com|cn|net)|sk-[A-Za-z0-9_-]{12,}|127\.0\.0\.1:[0-9]+|local\.everyai' "$CHK" | sed "s#$CHK/##" | grep -v 'github\.com/bransoninbrazil/everyai' | grep -v 'business@creaduck\.com' | grep -v '^c/MacOS/EVERYAI:[0-9]*:local\.everyai' || true)"
JUNK="$(find "$APP" -type f \( -name '*.map' -o -name '.env*' -o -name '*.log' -o -name '.DS_Store' \))"; rm -rf "$CHK"
[ -z "$HIT$JUNK" ] && echo "✓ 个人信息检查没有命中" || { echo "✗ 个人信息检查命中："; echo "$HIT$JUNK"; exit 1; }
cp 安装说明.txt "$STAGE/安装说明.txt"
ln -s /Applications "$STAGE/应用程序"
rm -f "$DMG"
hdiutil create -volname "EVERYAI" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"
echo "已生成: $DMG"
