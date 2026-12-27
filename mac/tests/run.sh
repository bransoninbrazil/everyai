#!/bin/bash
# EVERYAI 的测试：临时用户目录 + 假中转站，不弹窗口、不碰真实账号和已装的软件
# 用法：tests/run.sh；TSAN=1 tests/run.sh 加并发检查
set -e
cd "$(dirname "$0")/.."
G=../_module-upgrade/test-guard/guard.sh; if [ -f "$G" ]; then . "$G"; guard_lock || exit 2; trap guard_unlock EXIT; fi   # 同一时间只跑一个，结束核对没有残留
PORT="${PORT:-$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')}"   # 默认挑一个空闲端口
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN > /dev/null 2>&1; then echo "端口 $PORT 有别的软件在用，换一个"; exit 2; fi
NAME="EVERYAITest-$$"   # 偏好设置按程序名存，每次用不同的名字，跑完清掉
OUT="$(mktemp -d)"; mkdir -p "$OUT/src" "$OUT/home/Library/Application Support"
node tests/mock-server.js "$PORT" > /dev/null & PID=$!
trap 'kill $PID 2>/dev/null; defaults delete "$NAME" 2>/dev/null; rm -f "$HOME/Library/Preferences/$NAME.plist"; rm -rf "$OUT"; [ ! -f "$G" ] || guard_unlock' EXIT
cp Sources/*.swift Sources/MTBridge.h "$OUT/src/"
sed '/^let app = NSApplication.shared/,$d' Sources/main.swift > "$OUT/src/AppDelegate.swift"   # 去掉启动那几行
cp tests/main.swift "$OUT/src/main.swift"
swiftc -Onone -g -swift-version 5 -target arm64-apple-macosx14.0 ${TSAN:+-sanitize=thread} -suppress-warnings \
  -import-objc-header "$OUT/src/MTBridge.h" "$OUT"/src/*.swift -o "$OUT/$NAME"
HOME="$OUT/home" CFFIXED_USER_HOME="$OUT/home" "$OUT/$NAME" "$OUT/home" "http://127.0.0.1:$PORT" && R=0 || R=$?
if [ -f "$G" ]; then guard_left "$OUT" || R=1; fi
exit $R
