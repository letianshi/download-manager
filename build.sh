#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 从源代码构建 DownloadManager.app：bash build.sh
# 需要 Apple 芯片、macOS 14 和 Command Line Tools
# 第一次会从 GitHub、PyPI、ffmpeg.org 和 SourceForge 下载依赖并核对 SHA-256，编译 FFmpeg、LAME 和 aria2 约需几分钟
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
PYV=3.12.16 PYR=20261215 PYSUM=608715a9847420a9928bdf8d2fb8138b85fdd688880a5f957c25513160597255
PY=vendor/python/bin/python3
if [ ! -x $PY ];then
 mkdir -p vendor/source;T=vendor/source/python-$PYV.tar.gz
 [ -f $T ] || { curl -fL --proto "=https" -o $T.part "https://github.com/astral-sh/python-build-standalone/releases/download/$PYR/cpython-$PYV%2B$PYR-aarch64-apple-darwin-install_only_stripped.tar.gz";mv $T.part $T; }
 echo "$PYSUM  $T" | shasum -a 256 -c -;tar -xzf $T -C vendor
fi
[ -d vendor/modules/yt_dlp ] || $PY -m pip install --quiet --disable-pip-version-check --require-hashes --only-binary :all: --target vendor/modules -r requirements.txt
vendor/ffmpeg -hide_banner -encoders 2>/dev/null | grep mov_text >/dev/null || bash ffmpeg.sh
grep -qs FLUX_BLOCK vendor/aria2c || bash aria2.sh
APP=build/DownloadManager.app;R=$APP/Contents/Resources
mkdir -p build/cache build/art;if [ -e "$APP" ];then rm -r "$APP";fi
mkdir -p "$APP/Contents/MacOS" "$R"
# 应用版本与扩展相同
V=$($PY -I -c 'import json;print(json.load(open("Chrome/manifest.json"))["version"])')
cp Info.plist "$APP/Contents/";for k in CFBundleShortVersionString CFBundleVersion;do plutil -replace $k -string "$V" "$APP/Contents/Info.plist";done
plutil -replace LSMinimumSystemVersion -string 14.0 "$APP/Contents/Info.plist"
cp vendor/ffmpeg vendor/aria2c "$APP/Contents/MacOS/";rsync -a --exclude /bin --exclude /share --exclude __pycache__ vendor/modules/ "$R/modules/"
cp Remote/remote.html Remote/dm Remote/askpass Source/cli.py Source/listing.py Source/feeds.py Source/unlock.py "$R/";chmod 755 "$R/dm" "$R/askpass"
cp Source/transfer.py Source/grabber.py Source/engine.py Source/bridge.py Source/bridge-host LICENSE THIRD_PARTY.md TERMS.md PRIVACY.md "$R/";cp -R docs/legal "$R/Legal";cp -R LICENSES "$R/";cp vendor/python/lib/python3.12/LICENSE.txt "$R/LICENSES/python.txt"
$PY -I Locale/build.py "$R";cp -R Chrome "$R/Extension";$PY -I Firefox/make.py "$R/FirefoxExtension";find "$R" -name .DS_Store -delete;chmod 755 "$R/bridge-host"
# Python 只带运行需要的部分。python3.12 已包含解释器本身，不需要 libpython；应用不读浏览器 Cookie，不需要 sqlite
rsync -a --exclude '/include' --exclude '/share' --exclude '/lib/tcl*' --exclude '/lib/tk*' --exclude '/lib/itcl*' --exclude '/lib/thread*' --exclude '/lib/libtcl*' --exclude '/lib/pkgconfig' --exclude '*.tbd.in' \
 --exclude '/lib/python3.12/site-packages/*' --exclude='/lib/python3.12/'{ensurepip,idlelib,tkinter,turtledemo,lib2to3,pydoc_data,test,config-3.12-darwin} --exclude '/lib/libpython*' --exclude='/lib/python3.12/'{unittest,doctest.py,pydoc.py,turtle.py,curses,sqlite3,wsgiref,dbm} --exclude='/lib/python3.12/lib-dynload/'{_sqlite3,_curses,_curses_panel,_dbm,_xxtestfuzz,xxsubtype}'.*' --exclude '_tkinter*.so' --exclude '__pycache__' \
 --include '/bin/python3' --include '/bin/python3.12' --exclude '/bin/*' vendor/python/ "$R/python/"
# 运行时不写缓存，所以在签名前预先编译，路径不写入本机目录；编译后的文件直接放在原位，不再另带一份源码
"$R/python/bin/python3" -I -B -m compileall -q -b -j 0 --invalidation-mode unchecked-hash -s "$R/" "$R/modules" "$R/python/lib"
find "$R/modules" "$R/python/lib" -name "*.py" -delete
swiftc -module-cache-path build/cache Source/icons.swift -o build/draw
build/draw build/art
cp build/art/*.png "$R/"
$PY -I -B - <<'P'
from pathlib import Path
from struct import pack
def block(label,data):return label.encode()+pack('>I',len(data)+8)+data
body=b''
for n,a,b in [(16,'icp4','ic11'),(32,'icp5','ic12'),(128,'ic07','ic13'),(256,'ic08','ic14'),(512,'ic09','ic10')]:
 for label,suffix in [(a,''),(b,'@2x')]:body+=block(label,Path(f'build/art/Flux.iconset/icon_{n}x{n}{suffix}.png').read_bytes())
Path('build/DownloadManager.app/Contents/Resources/Flux.icns').write_bytes(block('icns',body))
P
swiftc -O -target arm64-apple-macos14.0 -module-name Flux -module-cache-path build/cache Source/main.swift Source/connect.swift Source/legal.swift Source/language.swift Source/tools.swift Source/extras.swift Source/torrent.swift Source/bittorrent.swift Source/sources.swift Source/theme.swift Source/daily.swift Source/clips.swift Source/video.swift Source/control.swift Source/listing.swift Source/rules.swift Source/automation.swift Source/aria.swift Source/captions.swift Source/intents.swift Source/plus.swift Source/mactools.swift Source/mac.swift Source/access.swift -o "$APP/Contents/MacOS/DownloadManager"
# 快捷指令的说明由 Xcode 的工具预先生成；共享菜单是单独的小扩展，按系统要求在沙盒里运行
cp -R Remote/Metadata.appintents "$R/";S="$APP/Contents/PlugIns/Share.appex";mkdir -p "$S/Contents/MacOS";cp Remote/Share.plist "$S/Contents/Info.plist"
for k in CFBundleShortVersionString CFBundleVersion;do plutil -replace $k -string "$V" "$S/Contents/Info.plist";done
swiftc -O -target arm64-apple-macos14.0 -module-cache-path build/cache -module-name Share -application-extension -parse-as-library Source/share.swift -Xlinker -e -Xlinker _NSExtensionMain -o "$S/Contents/MacOS/Share"
# 去掉只供调试用的本地符号
strip -x "$APP/Contents/MacOS/DownloadManager" "$S/Contents/MacOS/Share" 2>/dev/null
# 从内到外签名；没有开发者证书，使用临时签名
find "$R" "$APP/Contents/MacOS" -type f | while IFS= read -r f;do if file -b "$f" | grep -q Mach-O;then codesign --force --sign - "$f" 2>/dev/null;fi;done
codesign --force --sign - --entitlements Remote/share.entitlements "$S" 2>/dev/null
codesign --force --sign - "$APP" 2>/dev/null
codesign --verify --deep --strict "$APP"
if grep -rlI "/opt/homebrew\|$HOME" "$APP";then echo "应用里有本机路径";exit 1;fi
if [ -e DownloadManager.app ];then rm -r DownloadManager.app;fi;mv "$APP" DownloadManager.app
echo "构建完成：DownloadManager.app $V"
