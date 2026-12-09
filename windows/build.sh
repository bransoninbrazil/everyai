#!/bin/zsh
# 在 Mac 上编译 EVERYAI Windows 版，输出 dist/EVERYAI-Windows.zip
set -e
cd "$(dirname "$0")"
export PATH=$HOME/.dotnet:$PATH DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
dotnet publish -c Release -o out
rm -f dist/EVERYAI-Windows.zip
cp out/EVERYAI.exe dist/ && (cd dist && zip -q -9 -j EVERYAI-Windows.zip EVERYAI.exe ../安装说明.txt && rm EVERYAI.exe)
echo "已生成: $PWD/dist/EVERYAI-Windows.zip"
