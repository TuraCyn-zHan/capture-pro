#!/bin/bash
# 构建「安装 Capture Pro.dmg」：经典拖拽安装（App + 应用程序文件夹快捷方式）
set -e
cd "$(dirname "$0")"

APP="Capture Pro.app"
OUT="${1:-$(pwd)/Capture Pro.dmg}"
[ -d "$APP" ] || { echo "找不到 $APP，先运行 ./build.sh"; exit 1; }

STAGE=$(mktemp -d /tmp/cpdmg.XXXXXX)
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
mkdir -p "$STAGE/.background"
cp dmg_bg.png "$STAGE/.background/bg.png"
cp dmg_bg@2x.png "$STAGE/.background/bg@2x.png" 2>/dev/null || true
cp AppIcon.icns "$STAGE/.VolumeIcon.icns"

RW=$(mktemp -u /tmp/cp_rw.XXXXXX.dmg)
hdiutil create -srcfolder "$STAGE" -volname "Capture Pro" -format UDRW -ov "$RW" >/dev/null
hdiutil attach "$RW" -nobrowse >/dev/null
sleep 1
VOL="/Volumes/Capture Pro"
[ -d "$VOL" ] || { echo "挂载失败"; exit 1; }
SetFile -a C "$VOL" 2>/dev/null || true

osascript <<'OSA'
tell application "Finder"
  tell disk "Capture Pro"
    open
    set w to container window
    set current view of w to icon view
    set toolbar visible of w to false
    set statusbar visible of w to false
    set the bounds of w to {100, 100, 700, 500}
    set vo to icon view options of w
    set arrangement of vo to not arranged
    set icon size of vo to 96
    set text size of vo to 13
    set background picture of vo to file ".background:bg.png"
    set position of item "Capture Pro.app" of w to {150, 170}
    set position of item "Applications" of w to {430, 170}
    close
    open
    update without registering applications
    delay 2
    close
  end tell
end tell
OSA
sleep 1
hdiutil detach "$VOL" >/dev/null 2>&1 || hdiutil detach -force "$VOL" >/dev/null 2>&1 || true
hdiutil convert "$RW" -format UDZO -imagekey zlib-level=9 -o "$OUT" -ov >/dev/null
rm -f "$RW"
rm -rf "$STAGE"
echo "DMG_OK $OUT"
