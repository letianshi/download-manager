#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 先构建，再运行全部测试：bash test.sh。需要 Node 22 或更高版本，以及带 libx264 的 ffmpeg（只用来生成样片）
cd "$(dirname "$0")";export DEVELOPER_DIR=/Library/Developer/CommandLineTools PYTHONDONTWRITEBYTECODE=1
export NODE=${NODE:-node} PY=$PWD/MacDownloadManager.app/Contents/Resources/python/bin/python3 O=$(mktemp -d)
one(){ b=$(basename "$1");case $1 in *.cjs) "$NODE" "$1";;*) "$PY" -B "$1";;esac >"$O/$b" 2>&1&&echo "OK   $1"||{ echo "FAIL $1";tail -8 "$O/$b";exit 1; };}
export -f one
ls Tests/*.cjs Tests/*.py|xargs -P4 -I{} bash -c 'one {}'
