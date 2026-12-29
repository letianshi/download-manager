#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 把 MacDownloadManager.app 做成安装镜像，并把 FFmpeg、LAME 和 aria2 源代码放在旁边一起发布：bash dmg.sh
set -euo pipefail
cd "$(dirname "$0")"
V=$(plutil -extract CFBundleShortVersionString raw MacDownloadManager.app/Contents/Info.plist);D=build/release
mkdir -p "$D";OUT=$D/MacDownloadManager-$V.dmg
export DEVELOPER_DIR=/Library/Developer/CommandLineTools PYTHONDONTWRITEBYTECODE=1;PY=$PWD/MacDownloadManager.app/Contents/Resources/python/bin/python3
T=$(mktemp -d);trap 'if [ -d "$T/m/Mac Download Manager.app" ];then hdiutil detach -quiet -force "$T/m";fi;rm -r "${T:?}"' EXIT
# 背景图和各种语言的安装说明
mkdir -p "$T/d/.background" "$T/m";swiftc -module-cache-path build/cache Installer/draw.swift -o "$T/draw";"$T/draw" Installer/text.json "$T"
tiffutil -cathidpicheck "$T/bg.png" "$T/bg@2x.png" -out "$T/d/.background/bg.tiff" 2>/dev/null
"$PY" -I Installer/make.py page "$T/d"
ditto MacDownloadManager.app "$T/d/Mac Download Manager.app";ln -s /Applications "$T/d/Applications"
if [ -e "$OUT" ];then rm "$OUT";fi
# 先做可写镜像，写入窗口布局后再压缩
hdiutil create -quiet -volname "Mac Download Manager" -srcfolder "$T/d" -fs HFS+ -format UDRW "$T/rw.dmg"
hdiutil attach -quiet -nobrowse -noautoopen -mountpoint "$T/m" "$T/rw.dmg"
"$PY" -I Installer/make.py layout "$T/m";rm -rf "$T/m/.fseventsd";sync
hdiutil detach -quiet "$T/m";hdiutil convert -quiet "$T/rw.dmg" -format ULMO -o "$OUT"
hdiutil verify -quiet "$OUT";cp aria2.patch vendor/source/{ffmpeg,aria2}-*.tar.xz vendor/source/lame-*.tar.gz "$D/"
(cd "$D" && shasum -a 256 "MacDownloadManager-$V.dmg" {ffmpeg,aria2}-*.tar.xz lame-*.tar.gz aria2.patch | tee SHA256SUMS.txt)
