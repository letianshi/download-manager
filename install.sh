#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
# 从 GitHub Releases 下载最新的 Download Manager，核对 SHA-256 后装到“应用程序”。不需要管理员密码，不改系统安全设置
#   curl -fsSL https://github.com/letianshi/download-manager/raw/main/install.sh | bash
# DM_DIR=目录 可以换安装位置；重新运行就是更新，下载记录和设置不受影响
set -euo pipefail
# 全部放进函数，下载中断时不会只执行一半
main(){
 local base=${DM_BASE:-https://github.com/letianshi/download-manager/releases/latest/download}
 local zh=0;case "${DM_LANG:-$(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p)}" in *zh*)zh=1;;esac
 say(){ if [ $zh = 1 ];then echo "$1";else echo "$2";fi;}
 fail(){ say "没有安装：$1" "Not installed: $2" >&2;exit 1;}
 [ "$(uname -s)" = Darwin ] || fail "Download Manager 只能在 Mac 上使用" "Download Manager only runs on a Mac"
 # 按处理器选安装包；在 Rosetta 里运行的终端也算 Apple 芯片
 local cpu="" kind=${FLUX_CPU:-$(sysctl -n hw.optional.arm64 2>/dev/null || true)};if [ "$kind" != 1 ];then cpu=-Intel;fi
 [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ] || fail "需要 macOS 14 或更高版本" "macOS 14 or later is required"
 local dir=${DM_DIR:-/Applications}
 if [ -z "${DM_DIR:-}" ] && [ ! -w "$dir" ];then dir=$HOME/Applications;fi
 mkdir -p "$dir" && [ -w "$dir" ] || fail "不能写入 $dir" "cannot write to $dir"
 # 0.25.4 及以前叫 Mac Download Manager，装好新版后换掉它
 local app="$dir/Download Manager.app" was="$dir/Mac Download Manager.app" id
 if [ -e "$app" ];then
  id=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist" 2>/dev/null || true)
  [ "$id" = local.flux.macdownload ] || fail "$app 是另一个软件" "$app is a different app"
 fi
 [ "$(plutil -extract CFBundleIdentifier raw "$was/Contents/Info.plist" 2>/dev/null)" = local.flux.macdownload ] || was=$app
 running(){ ps -axo command= | grep -F -e "$app/Contents/MacOS/" -e "$was/Contents/MacOS/" | grep -vqF grep;}
 if running;then fail "请先退出 Download Manager 再运行一次" "quit Download Manager, then run this again";fi
 # 换成真实路径：系统的 TMPDIR 以斜杠结尾，还带符号链接，和 mount 显示的不一样
 T=$(mktemp -d "${TMPDIR:-/tmp}/dm.XXXXXX");T=$(cd "$T" && pwd -P);M=$T/disk;NEW=$dir/.dm.new.$$;OLD=$dir/.dm.old.$$;APP=$app
 trap finish EXIT
 say "正在下载 Download Manager…" "Downloading Download Manager…"
 # 不用 --retry：macOS 自带的 curl 加上它，下载失败也会返回成功
 get(){ local o=$1 n;shift;for n in 1 2 3;do if curl -fL --connect-timeout 20 --speed-limit 1 --speed-time ${DM_STALL:-60} -o "$o" "$@" && [ -s "$o" ];then return 0;fi;[ $n = 3 ] || sleep 2;done;return 1;}
 get "$T/sums" -sS "$base/SHA256SUMS.txt" || fail "下载失败，请检查网络" "download failed, check your connection"
 local line;line=$(grep -E "^[0-9a-f]{64}  DownloadManager-[0-9.]+$cpu\.dmg\$" "$T/sums" | head -1) || fail "校验文件不正确" "the checksum file is not valid"
 local file=${line#*  }
 get "$T/$file" --progress-bar "$base/$file" || fail "下载失败，请检查网络" "download failed, check your connection"
 (cd "$T" && echo "$line" | shasum -a 256 -c - >/dev/null 2>&1) || fail "安装包校验不一致，已放弃" "the download does not match its checksum"
 mkdir "$M";hdiutil attach -quiet -nobrowse -readonly -mountpoint "$M" "$T/$file" 2>/dev/null || fail "打不开安装包" "the disk image cannot be opened"
 [ "$(plutil -extract CFBundleIdentifier raw "$M/Download Manager.app/Contents/Info.plist" 2>/dev/null)" = local.flux.macdownload ] || fail "安装包里不是 Download Manager" "the disk image does not contain Download Manager"
 ditto "$M/Download Manager.app" "$NEW" && codesign --verify --deep --strict "$NEW" 2>/dev/null || fail "应用文件不完整" "the app is damaged"
 # 下载期间可能又打开了 Download Manager
 if running;then fail "请先退出 Download Manager 再运行一次" "quit Download Manager, then run this again";fi
 # 新版本就位后才删旧版本
 if [ -e "$app" ];then mv "$app" "$OLD";fi
 mv "$NEW" "$app"
 if [ "$was" != "$app" ];then rm -rf "$was";fi
 local v;v=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
 say "已安装 Download Manager ${v}：$app" "Installed Download Manager $v: $app"
 if [ -z "${DM_NO_OPEN:-}" ];then open "$app";fi
}
finish(){
 # 不管镜像里是什么，挂载了就推出；一次不成就稍等再试
 local n;for n in 1 2 3 4 5 6 7 8 9 10;do
  mount | grep -qF "$T/disk (" || break
  hdiutil detach -quiet "$M" 2>/dev/null || hdiutil detach -quiet -force "$M" 2>/dev/null || sleep 1
 done
 # 中途失败时把旧版本放回去
 if [ -e "$OLD" ];then if [ -e "$APP" ];then rm -rf "$OLD";else mv "$OLD" "$APP";fi;fi
 if [ -e "$NEW" ];then rm -rf "$NEW";fi
 if ! mount | grep -qF "$T/disk (";then rm -rfx "$T";fi
}
main
