#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 先运行 build.sh 和 ARCH=x86_64 build.sh。把两个 DownloadManager.app 做成安装镜像，并把 FFmpeg、LAME、aria2 和 gallery-dl 源代码放在旁边一起发布：bash dmg.sh
set -euo pipefail
cd "$(dirname "$0")"
V=$(plutil -extract CFBundleShortVersionString raw DownloadManager.app/Contents/Info.plist);D=build/release
mkdir -p "$D"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools PYTHONDONTWRITEBYTECODE=1;PY=$PWD/DownloadManager.app/Contents/Resources/python/bin/python3
T=$(mktemp -d);trap 'if [ -d "$T/m/Download Manager.app" ];then hdiutil detach -quiet -force "$T/m";fi;rm -r "${T:?}"' EXIT
# 背景图和各种语言的安装说明
mkdir -p "$T/d/.background" "$T/m";swiftc -module-cache-path build/cache Installer/draw.swift -o "$T/draw";"$T/draw" Installer/text.json "$T"
tiffutil -cathidpicheck "$T/bg.png" "$T/bg@2x.png" -out "$T/d/.background/bg.tiff" 2>/dev/null
"$PY" -I Installer/make.py page "$T/d";ln -s /Applications "$T/d/Applications"
image(){
 local app=$1 out=$2;[ "$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")" = "$V" ] || { echo "$app 不是 $V 版";exit 1; }
 if [ -e "$T/d/Download Manager.app" ];then rm -r "$T/d/Download Manager.app" "$T/rw.dmg";fi
 ditto "$app" "$T/d/Download Manager.app";if [ -e "$out" ];then rm "$out";fi
 # 先做可写镜像，写入窗口布局后再压缩
 hdiutil create -quiet -volname "Download Manager" -srcfolder "$T/d" -fs HFS+ -format UDRW "$T/rw.dmg"
 hdiutil attach -quiet -nobrowse -noautoopen -mountpoint "$T/m" "$T/rw.dmg"
 "$PY" -I Installer/make.py layout "$T/m";rm -rf "$T/m/.fseventsd";sync
 hdiutil detach -quiet "$T/m";hdiutil convert -quiet "$T/rw.dmg" -format ULMO -o "$out";hdiutil verify -quiet "$out"
}
image DownloadManager.app "$D/DownloadManager-$V.dmg";image build/intel/DownloadManager.app "$D/DownloadManager-$V-Intel.dmg"
cp aria2.patch vendor/source/{ffmpeg,aria2}-*.tar.xz vendor/source/lame-*.tar.gz "$D/"
# gallery-dl 的官方安装包就是全部源代码，按 GPL 一起发布
tar --exclude __pycache__ -C vendor/gallery -cJf "$D/gallery-dl-1.32.23.tar.xz" gallery_dl gallery_dl-1.32.23.dist-info
(cd "$D" && shasum -a 256 "DownloadManager-$V.dmg" "DownloadManager-$V-Intel.dmg" {ffmpeg,aria2,gallery-dl}-*.tar.xz lame-*.tar.gz aria2.patch | tee SHA256SUMS.txt)
