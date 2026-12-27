#!/bin/bash
# 编译 + 打包 + 签名
# 关键：ad-hoc 签名时显式指定 designated requirement 为 identifier（而不是默认的 cdhash），
# 这样重新构建后屏幕录制授权（TCC 按 designated requirement 校验）不会失效，不用每次重新授权。
set -euo pipefail
cd "$(dirname "$0")"
BUNDLE="Capture Pro.app"
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources" "$BUNDLE/Contents/Library/LaunchAgents"
cp Info.plist "$BUNDLE/Contents/Info.plist"
cp AppIcon.icns "$BUNDLE/Contents/Resources/AppIcon.icns"
cp local.turacyn.screenrec.login.plist "$BUNDLE/Contents/Library/LaunchAgents/local.turacyn.screenrec.login.plist"
swiftc -O -target arm64-apple-macos13.0 -o "$BUNDLE/Contents/MacOS/CapturePro" main.swift
printf 'designated => identifier "local.turacyn.screenrec"\n' > req.txt
codesign --force --sign - --identifier local.turacyn.screenrec -r req.txt "$BUNDLE"
echo "BUILD_OK size=$(du -sh "$BUNDLE" | cut -f1)"
