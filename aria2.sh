#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 下载官方源代码并编译 BT 下载用的 aria2，结果是 vendor/aria2c；ARCH=x86_64 bash aria2.sh 编译 Intel 版，结果在 vendor-x86_64
# 只加了几处改动（拒绝指定的客户端和 IP、手动添加连接对象），见 aria2.patch（GPL 2.0 或更高版本），只用 macOS 系统库；作为独立程序运行
set -euo pipefail
cd "$(dirname "$0")";export DEVELOPER_DIR=/Library/Developer/CommandLineTools MACOSX_DEPLOYMENT_TARGET=14.0
A=${ARCH:-arm64};D=vendor;H=;[ $A = arm64 ] || { D=vendor-$A;H=--host=$A-apple-darwin; };mkdir -p $D
V=1.37.0;SUM=60a420ad7085eb616cb6e2bdf0a7206d68ff3d37fb5a956dc44242eb2f79b66b;F=vendor/source/aria2-$V.tar.xz
mkdir -p vendor/source;[ -f $F ] || { curl -fL --proto "=https" -o $F.part "https://github.com/aria2/aria2/releases/download/release-$V/aria2-$V.tar.xz";mv $F.part $F; }
echo "$SUM  $F" | shasum -a 256 -c -
T=$(mktemp -d);trap 'rm -r "${T:?}"' EXIT
tar -xJf $F -C "$T";OUT=$PWD/$D/aria2c;patch -s -p1 -d "$T/aria2-$V" <aria2.patch;cd "$T/aria2-$V";M="-arch $A -mmacosx-version-min=14.0"
./configure $H --prefix=/flux CC=clang CXX=clang++ CFLAGS="-O2 $M" CXXFLAGS="-O2 $M" LDFLAGS="$M" PKG_CONFIG=/usr/bin/false --with-appletls \
 --without-{openssl,gnutls,libnettle,libgmp,libgcrypt,libxml2,libexpat,sqlite3,libssh2,libcares} --disable-nls --disable-metalink --disable-websocket >configure.txt 2>&1 || { tail -30 configure.txt;exit 1; }
make -j"${JOBS:-6}" >make.txt 2>&1 || { tail -30 make.txt;exit 1; }
if otool -L src/aria2c | tail -n +2 | grep -v '^[[:space:]]*/\(usr/lib\|System/Library\)/';then echo "依赖了系统以外的库";exit 1;fi
strip -x src/aria2c;cp src/aria2c "$OUT.new";mv "$OUT.new" "$OUT";ls -l "$OUT"
