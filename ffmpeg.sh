#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 下载官方源代码并编译应用自带的 FFmpeg，结果是 vendor/ffmpeg；ARCH=x86_64 bash ffmpeg.sh 编译 Intel 版，结果在 vendor-x86_64
# 只用 FFmpeg（LGPL 2.1 或更高版本）、LAME（LGPL 2 或更高版本，用来存 MP3）和 macOS 系统库，都没有修改源代码
# 全部解码器、格式和协议都保留；编码器只留合并视频要用的
set -euo pipefail
cd "$(dirname "$0")";export DEVELOPER_DIR=/Library/Developer/CommandLineTools MACOSX_DEPLOYMENT_TARGET=14.0
A=${ARCH:-arm64};D=vendor;[ $A = arm64 ] || D=vendor-$A;mkdir -p $D
V=9.0;SUM=7f607a00dd0d28a729d5a4811205812eef01cf6ef6155025febb6f36a9062d52
mkdir -p vendor/source;[ -f "vendor/source/ffmpeg-$V.tar.xz" ] || curl -fL --proto "=https" -C - -o "vendor/source/ffmpeg-$V.tar.xz" "https://ffmpeg.org/releases/ffmpeg-$V.tar.xz"
echo "$SUM  vendor/source/ffmpeg-$V.tar.xz" | shasum -a 256 -c -
LV=4.1;LS=9e429838b6f7d222c1c8b13aba22adf51a3dbb5e85ef835a1a9dc3d17967bb11;L=vendor/source/lame-$LV.tar.gz
[ -f $L ] || { curl -fL --proto "=https" -o $L.part "https://downloads.sourceforge.net/project/lame/lame/$LV/lame-$LV.tar.gz";mv $L.part $L; }
echo "$LS  $L" | shasum -a 256 -c -
T=$(mktemp -d);trap 'rm -r "${T:?}"' EXIT
tar -xJf "vendor/source/ffmpeg-$V.tar.xz" -C "$T";tar -xzf $L -C "$T";OUT=$PWD/$D/ffmpeg;H=;X=;[ $A = arm64 ] || { H=--host=$A-apple-darwin;X="--enable-cross-compile --target-os=darwin"; }
# Intel 版的解码器有汇编代码，编译时要用 NASM；它不会放进应用
if [ $A = x86_64 ] && ! command -v nasm >/dev/null;then NV=2.16.03;NS=1412a1c760bbd05db026b6c0d1657affd6631cd0a63cddb6f73cc6d4aa616148;N=vendor/source/nasm-$NV.tar.xz
 [ -f $N ] || { curl -fL --proto "=https" -o $N.part "https://www.nasm.us/pub/nasm/releasebuilds/$NV/nasm-$NV.tar.xz";mv $N.part $N; }
 echo "$NS  $N" | shasum -a 256 -c -;tar -xJf $N -C "$T";(cd "$T/nasm-$NV";{ ./configure CC=clang && make -j"${JOBS:-6}" nasm; } >"$T/nasm.txt" 2>&1 || { tail -30 "$T/nasm.txt";exit 1; });export PATH="$T/nasm-$NV:$PATH"
fi
cd "$T/lame-$LV";M="-arch $A -mmacosx-version-min=14.0"
{ ./configure $H --prefix="$T/ffmpeg-$V/lame" CC=clang CFLAGS="-O2 $M" LDFLAGS="$M" --disable-shared --disable-frontend --disable-decoder --disable-analyzer-hooks --disable-nls && make -j"${JOBS:-6}" && make install; } >"$T/lame.txt" 2>&1 || { tail -30 "$T/lame.txt";exit 1; }
cd "$T/ffmpeg-$V"
./configure --prefix=/flux --arch=$A $X --cc=clang --extra-cflags="$M -Ilame/include" --extra-ldflags="$M -Llame/lib" \
 --disable-autodetect --enable-zlib --enable-securetransport --enable-videotoolbox --enable-pthreads --enable-libmp3lame \
 --disable-doc --disable-debug --disable-ffplay --disable-ffprobe --disable-devices \
 --disable-encoders --enable-encoder=aac,gif,libmp3lame,alac,flac,pcm_s16le,mjpeg,png,h264_videotoolbox,hevc_videotoolbox,wrapped_avframe,movtext,srt,subrip,webvtt,ass,ssa >configure.txt
grep -i '^license' configure.txt
make -j"${JOBS:-6}" ffmpeg >make.txt 2>&1 || { tail -30 make.txt;exit 1; }
if otool -L ffmpeg | tail -n +2 | grep -v '^[[:space:]]*/\(usr/lib\|System/Library\)/';then echo "依赖了系统以外的库";exit 1;fi
strip -x ffmpeg;cp ffmpeg "$OUT.new";mv "$OUT.new" "$OUT";ls -l "$OUT"
