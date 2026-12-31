# 开发说明

[English](development.md) | 简体中文 | [返回 README](../README.zh-CN.md)

## 从源代码构建

需要 Command Line Tools，不需要 Homebrew。

```bash
bash build.sh
```

第一次构建会下载 Python、yt-dlp、FFmpeg、LAME 和 aria2 源代码，核对 SHA-256，并编译后三个。`ARCH=x86_64 bash build.sh` 生成 Intel 版，放在 `build/intel`。两个都构建好以后，用 `bash dmg.sh` 做两个安装镜像。

## 测试

需要 Node 22 和带 libx264 的 ffmpeg（`brew install node ffmpeg`），只用来生成样片。

```bash
bash test.sh
```

## 目录

| 位置 | 内容 |
| --- | --- |
| Source/main.swift | 主程序和界面 |
| Source/connect.swift | 登记桥接、连接 Chrome |
| Source/legal.swift | 用户协议和隐私政策页面 |
| Source/tools.swift、extras.swift | 核对、解压、取声音、字幕和播放列表 |
| Source/sources.swift | 换新地址、同一文件多个地址 |
| Source/theme.swift | 浅色和深色配色、程序坞进度 |
| Source/torrent.swift、bittorrent.swift | 种子、磁力链接和 aria2 进程 |
| Source/calc.swift、calm.swift、after.swift、catch.swift | 不带界面的计算（单独测试）；让速、全屏、丢失的文件和分组；下载后的处理、改名和新版本；Click'n'Load、PAC、编号分段、图集和 PDF |
| Chrome/savepage.js | 把打开的网页存成一个文件 |
| Source/daily.swift | 防睡眠、通知、登录时打开、网站规则、分时段限速、悬浮小窗 |
| Source/clips.swift、video.swift | 片段、封面、广告片段、直播录制 |
| Source/control.swift、cli.py、Remote/ | 手机、命令行和 MCP |
| Source/listing.swift、listing.py | 从链接选择文件、WebDAV、SFTP、插件 |
| Source/rules.swift、automation.swift、feeds.py、unlock.py | 自动重试、命名、订阅、压缩包密码、重复文件和统计 |
| Source/mac.swift、mactools.swift | 菜单栏、拖放、监视文件夹、网站公布的校验值、开发者签名和访达信息 |
| Source/plus.swift | 视频转换、设置备份、快捷指令、检查新版本 |
| Source/captions.swift、media.swift | 自动生成字幕、翻译字幕、制作种子 |
| Source/links.swift, network.swift | 迅雷链接和复制的命令、多个网络、每个网站的限制、按星期安排 |
| Source/convert.swift, live.swift, library.swift | 弹幕、指定大小、音量、歌曲信息、歌词和 NFO；等待开播；发消息和聚焦搜索 |
| Source/nas.swift, Server/ | 控制 NAS 上的服务端，以及服务端本身 |
| Source/updates.swift | 更新应用和视频引擎 |
| Source/gate.swift | 热点和 VPN 规则、检查连接 |
| Source/collect.swift | 图集、把任务搬到另一台 Mac |
| Source/nearby.swift、nearby.py | 与附近的设备互传文件（LocalSend 协议） |
| Source/dashlive.py | 录制 DASH 直播 |
| Source/aria.swift | 供 aria2 脚本使用的接口 |
| Source/intents.swift、share.swift | 快捷指令和共享菜单 |
| Source/make.swift, more.swift | 图片、CBZ、PDF、有声书、播放列表文件和上传地址（单独测试）；对应的窗口、常用设置、下载小窗口、上传、存成文字 |
| Source/formats.swift、watch.swift、shelf.swift、systems.swift | 列表文件、IP 范围和标题（单独测试）；边下边看；给电视用的 WebDAV 服务；系统文件 |
| Source/menus.swift | 右键菜单，以及选项里的“常规”和“浏览器”页 |
| Chrome/readable.js | 把网页变成 Markdown，应用也用它 |
| aria2.patch | 对 aria2 的唯一一处改动 |
| Source/transfer.py | 分段下载 |
| Source/bridge.py | Chrome 与主程序之间的桥接 |
| Source/engine.py、grabber.py | 流媒体引擎、站点抓取 |
| Chrome/ | 浏览器扩展 |
| Firefox/make.py | 由 Chrome 目录生成 Firefox 扩展 |
| install.sh | 终端安装脚本 |
| Installer/ | 安装窗口的背景、布局和各种语言的安装说明 |
| Locale/ | 各语言译文，`python3 Locale/build.py` 重新生成扩展的语言包 |
| docs/i18n/、docs/legal/ | 其他语言的 README、用户协议和隐私政策 |

## 翻译

修改 `Locale/语言.tsv`：第一列是中文原文，第二列是译文。第一列不要改。

用户协议和隐私政策的英文正本是 `TERMS.md` 和 `PRIVACY.md`，译文在 `docs/legal/`，应用按界面语言显示。含义有变化时，要同时改各语言的文件、每个文件里的日期和 `Source/legal.swift` 的 `legalVersion`，应用会请用户重新同意。`Tests/legal.py` 会检查它们是否一致。
