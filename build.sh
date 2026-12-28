#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 从源代码构建 Flux.app：bash build.sh
# 需要 Apple 芯片、macOS 14、Command Line Tools，以及 brew install python@3.12
# 第一次会从 PyPI 和 ffmpeg.org 下载依赖并核对 SHA-256，编译 FFmpeg 约需几分钟
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
PY=/opt/homebrew/opt/python@3.12/libexec/bin/python3
[ -x "$PY" ] || { echo "缺少 Python 3.12：brew install python@3.12";exit 1; }
[ -d vendor/modules/yt_dlp ] || "$PY" -m pip install --quiet --require-hashes --only-binary :all: --target vendor/modules -r requirements.txt
[ -x vendor/ffmpeg ] || bash ffmpeg.sh
APP=build/Flux.app;R=$APP/Contents/Resources
mkdir -p build/cache build/art;if [ -e "$APP" ];then rm -r "$APP";fi
mkdir -p "$APP/Contents/MacOS" "$R"
cp Info.plist "$APP/Contents/";cp vendor/ffmpeg "$APP/Contents/MacOS/";cp -R vendor/modules "$R/modules"
cp Source/transfer.py Source/grabber.py Source/engine.py LICENSE THIRD_PARTY.md "$R/"
swiftc -module-cache-path build/cache Source/icons.swift -o build/draw
build/draw build/art
cp build/art/*.png "$R/"
"$PY" -I -B - <<'P'
from pathlib import Path
from struct import pack
def block(label,data):return label.encode()+pack('>I',len(data)+8)+data
body=b''
for n,a,b in [(16,'icp4','ic11'),(32,'icp5','ic12'),(128,'ic07','ic13'),(256,'ic08','ic14'),(512,'ic09','ic10')]:
 for label,suffix in [(a,''),(b,'@2x')]:body+=block(label,Path(f'build/art/Flux.iconset/icon_{n}x{n}{suffix}.png').read_bytes())
Path('build/Flux.app/Contents/Resources/Flux.icns').write_bytes(block('icns',body))
P
swiftc -O -target arm64-apple-macos14.0 -module-cache-path build/cache Source/main.swift -o "$APP/Contents/MacOS/Flux"
find "$R" -name __pycache__ -type d -prune -exec rm -r {} +
codesign --force --sign - "$APP/Contents/MacOS/ffmpeg"
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"
if [ -e Flux.app ];then rm -r Flux.app;fi;mv "$APP" Flux.app
echo "构建完成：Flux.app"
