#!/bin/zsh
# 编译 EVERYAI 并安装到 /Applications
set -e
cd "$(dirname "$0")"
# 模块文件不在这里自动同步：从 creaduck-cdk 仓库的定版复制到 Sources/，再改下面 Info.plist 的版本标记
# 出厂检查（只在官方工作区里跑，要用到旁边的 CREADUCK-API 法律文件和 CDK）；公开源码里 legal/ 和 NOTICE 已经是生成好的
if [ -d ../CreaDuckAPI/Resources/legal ] || [ -n "$LEGAL_DIR" ]; then node tools/charter-check.js; else echo "跳过出厂检查（公开源码构建）"; fi
APP="${APP:-/Applications/EVERYAI.app}"   # 可以用 APP=别的路径 先装到别处试
# 先检查要打进去的文件都在，缺了就停，不动已经装好的 EVERYAI
for f in Sources/MTBridge.h make_icon.swift Resources/UI/EveryAI.icns Resources/UI Resources/l10n.json charter.json LICENSE NOTICE legal/privacy.html legal/terms.html legal/version.txt; do
  [ -e "$f" ] || { echo "缺少 $f，已停止（原来装的 EVERYAI 没有动）"; exit 1; }
done
BUILD="$(mktemp -d)"
NEW="$BUILD/EVERYAI.app"   # 先在临时目录里装好、签好名，最后再替换

swiftc -O -swift-version 5 -target arm64-apple-macosx14.0 \
  -import-objc-header Sources/MTBridge.h Sources/*.swift \
  -o "$BUILD/EVERYAI"

mkdir -p "$BUILD/AppIcon.iconset"
swift make_icon.swift "$BUILD/AppIcon.iconset"
iconutil -c icns "$BUILD/AppIcon.iconset" -o "$BUILD/AppIcon.icns"

mkdir -p "$NEW/Contents/MacOS" "$NEW/Contents/Resources"
cp "$BUILD/EVERYAI" "$NEW/Contents/MacOS/EVERYAI"
cp Resources/UI/EveryAI.icns "$NEW/Contents/Resources/AppIcon.icns"   # 设计稿 1.0 的图标
cp -R Resources/UI "$NEW/Contents/Resources/UI"
cp Resources/l10n.json "$NEW/Contents/Resources/l10n.json"
cp -R charter.json LICENSE NOTICE legal "$NEW/Contents/Resources/"   # 章程、许可证、署名、法律文件

cat > "$NEW/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.creaduck.everyai</string>
  <key>CFBundleName</key><string>EVERYAI</string>
  <key>CFBundleDisplayName</key><string>EVERYAI</string>
  <key>CFBundleExecutable</key><string>EVERYAI</string>
  <key>CFBundleURLTypes</key><array><dict>
    <key>CFBundleURLName</key><string>com.creaduck.everyai</string>
    <key>CFBundleURLSchemes</key><array><string>everyai</string></array>
  </dict></array>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.4.4</string>
  <key>CFBundleVersion</key><string>0.4.4</string>
  <key>CreaDuckKit</key><string>1.15.2</string>
  <key>CreaDuckInduction</key><string>1.1.2</string>
  <key>CreaDuckCharter</key><string>1.2.3</string>
  <key>CreaDuckCharterVariant</key><string>A</string>
  <key>CreaDuckCharterSHA256</key><string>290da99d4d53acc084ff1b07440c50c8ad33ba9e62e660ed8a1dbcdb2b1e3190</string>
  <key>CreaDuckAdslot</key><string>1.2.2</string>
  <key>LSUIElement</key><true/>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSMicrophoneUsageDescription</key><string>EVERYAI 需要听你说话，把语音变成给 AI 的指令。</string>
  <key>NSSpeechRecognitionUsageDescription</key><string>EVERYAI 用系统语音识别把你说的话转成文字。</string>
</dict></plist>
PLIST

codesign --force --sign - --identifier com.creaduck.everyai "$NEW"

# 都准备好了，才关掉并替换旧版
[ "$APP" = "/Applications/EVERYAI.app" ] && { pkill -x EVERYAI 2>/dev/null || true; rm -rf "$HOME/Applications/EVERYAI.app"; }   # 旧位置不留副本
rm -rf "$APP"; mkdir -p "$(dirname "$APP")"
mv "$NEW" "$APP"
rm -rf "$BUILD"
echo "已安装: $APP"
