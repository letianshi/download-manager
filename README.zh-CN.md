# Mac Download Manager

Mac 上的多线程下载管理器：分段下载大文件，断网后接着下，接管 Chrome 和同类浏览器的下载，保存你有权保存的网页视频。

[English](README.md) | 简体中文

![主窗口](docs/main-zh.png)

## 功能

- 动态分段下载、断点续传、限速、每个任务单独设置连接数
- 链接过期了，可以给没下完的任务换新地址，或回网页重新点一次下载。Mac Download Manager 核对是同一个文件后接着下
- 同一个文件可以同时从多个地址下载，内容不同或中途失效的地址会自动停用
- BT 下载：种子文件和磁力链接，可以只选需要的文件，可以限制上传速度、拒绝只下载不上传的客户端。也可以完成后做种、使用公共 Tracker 列表、先下载开头和结尾方便预览
- 从链接选择文件：GitHub 项目和发布页、Hugging Face、Internet Archive、Dropbox、Google Drive、pixeldrain，以及 WebDAV 和 SFTP 文件夹
- 录制 HLS 直播，只下载视频的一段，选择音轨语言，写入封面和章节；下载后也能截取片段、去掉标记的广告片段
- 按网站设置连接数、限速和保存位置，分时段限速，可以拖入链接的悬浮小窗
- 用手机、命令行或 AI 助手控制 Mac Download Manager，默认全部关闭
- 用插件支持更多网站，见[插件说明](docs/plugins.md)
- 下载时不让 Mac 睡眠，发系统通知，可以登录时自动打开
- 断网或睡眠后自动接着下
- 订阅播客、RSS、视频频道和播放列表，有新内容自动下载
- 按你写的格式给新下载命名、分文件夹，并记住你选的清晰度和格式
- 用你保存的密码解压带密码的 ZIP
- 从共享菜单、服务菜单或快捷指令添加下载，按空格键预览下好的文件
- 接收支持 aria2 的脚本和扩展发来的下载，默认关闭
- 在本机自动生成字幕，查找重复文件，查看下载统计
- 转换下好的视频：压缩为 HEVC 或 720p、做成 GIF、把字幕文件放进视频
- 支持 `photo[001-100].jpg` 这样的编号链接，以及带多个地址和校验值的 Metalink 文件
- 备份和恢复设置，下载完成后可以运行你的快捷指令
- 队列、计划任务、分类、批量下载、站点抓取
- 浅色和深色外观，程序坞图标显示下载进度
- 在网页上点右键，下载本页的全部图片和视频
- 接管 Chrome 下载，用浏览器现有的登录状态下载附件，扩展不读取 Cookie
- 在网页播放器上选择清晰度；网页只提供分段时可以边播边存
- 核对 MD5、SHA 校验值，解压压缩包，把视频的声音另存为 M4A 或 MP3
- 导入播放列表、下载字幕，适用于不登录就能访问的网站
- 续传前核对文件版本，不把不同版本的内容拼在一起

不破解 DRM，不绕过付费、登录和人机验证。

## 界面语言

第一次打开 Mac Download Manager 时先选择语言，默认是英语，共 32 种。浏览器扩展跟随浏览器的语言设置。

简体中文、繁體中文、English、Español、Français、Deutsch、Italiano、Português、Nederlands、Svenska、Polski、Čeština、Magyar、Română、Ελληνικά、Русский、Українська、Türkçe、العربية、فارسی、עברית、اردو、हिन्दी、বাংলা、தமிழ்、ไทย、Tiếng Việt、Bahasa Indonesia、Bahasa Melayu、Filipino、日本語、한국어

- 其他语言显示英文。Chrome 不提供乌尔都语，所以扩展里没有这一种。
- 之后想换语言，点“查看 → 🌐 选择语言…”，重新打开 Mac Download Manager 后生效。也可以在“系统设置 → 通用 → 语言与地区 → 应用程序”里改。
- 译文没有请母语者逐条校对，发现不对的地方欢迎提 Issue，或直接改 `Locale/语言.tsv`。
- 用户协议和隐私政策只有中文和英文。

## 安装

需要 Apple 芯片的 Mac（M1 或更新）和 macOS 14 或更高版本。

1. 在 [Releases](https://github.com/letianshi/mac-download-manager/releases) 页下载 Mac Download Manager 的 dmg 文件，打开后把 Mac Download Manager 拖到“应用程序”。安装窗口里有 32 种语言的提示，旁边的“Install Guide 安装说明”会按你的语言列出完整步骤。
2. 第一次打开时，macOS 会提示无法验证开发者，因为 Mac Download Manager 没有苹果开发者证书。点“完成”，再到“系统设置 → 隐私与安全”，在页面下方找到 Mac Download Manager 并点“仍要打开”。只需要一次。
3. 阅读并同意用户协议和隐私政策。
4. 按 Mac Download Manager 里的“连接浏览器”提示，打开 Chrome 的开发者模式，把 Mac Download Manager Extension 文件夹拖进扩展页面。开发者模式要一直开着。以后也可以从“帮助”菜单打开这个提示。Microsoft Edge、Brave、Vivaldi、Opera、Arc 和 Chromium 使用同一个扩展，在这个窗口里选择浏览器即可。这些浏览器还没有完整测试过。

**也可以用终端安装。** 打开“终端”，粘贴这一行并按回车：

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

它下载最新版本，核对 SHA-256，再装到“应用程序”，不需要管理员密码，也不改系统设置。这样安装通常不会出现第 2 步的提示，也就是跳过了 macOS 对网上下载的应用的检查，所以运行前可以先看一遍 [install.sh](install.sh)。更新时退出 Mac Download Manager，再运行同一行。

用安装包更新时，退出 Mac Download Manager，用新版本替换“应用程序”里的旧版本，扩展会跟着更新，下载记录会保留。

## 命令行、AI 助手和手机

在“下载 → 手机和命令行”里打开。它们可以查看、添加、暂停和继续下载，不能删除任务、读取文件或修改设置。

```bash
"/Applications/Mac Download Manager.app/Contents/Resources/mdm" add https://example.org/file.zip
```

把 `add` 换成 `help` 可以看到 `list`、`pause`、`resume` 和 `wait` 的用法。接入 Claude Code 或其他支持 MCP（stdio）的助手：

```bash
claude mcp add mdm -- "/Applications/Mac Download Manager.app/Contents/Resources/mdm" mcp
```

支持 aria2 的脚本和扩展可以连接 `http://127.0.0.1:6800/jsonrpc`，密钥显示在同一页。它们可以添加、查看、暂停和继续下载。Mac Download Manager 不采用它们发来的保存位置和 Cookie，也不允许删除任务或修改设置。

手机和 Mac 连同一个 Wi-Fi，扫描二维码即可。每个请求都用密钥签名，密钥不会经网络发送。但连接没有加密，同一网络里的人可能看到文件名和链接。

## 常见问题

- **网页上没有下载按钮：** 先播放视频，再刷新网页试一次。仍然没有时，点 Chrome 工具栏上的 Mac Download Manager 查看连接状态，并确认“开发者模式”还开着。
- **某个网站下载不了：** 网站经常变化，不保证都能用。受 DRM 保护的视频（例如 Netflix）不支持。
- **BT 很慢或一直没有进度：** 速度取决于有没有人在分享。如果 macOS 询问是否允许 Mac Download Manager 或 aria2c 接受传入连接，允许后通常会更快。Mac Download Manager 边下载边上传，没有打开做种时，下载完成后停止上传，BT 不使用你设置的代理。
- **怎么看有没有新版本：** 点“帮助 → 关于 Mac Download Manager → 查看新版本”。也可以在选项里打开每天检查，默认关闭。它只提示，不会自动下载或安装。
- **BT 边下边看：** Mac Download Manager 可以先下载开头和结尾，但不能严格按顺序下载，预览可能停在还没下载的地方。
- **直播：** 从添加时开始录，够了就点“停止录制并保存”。暂不支持 DASH 直播。
- **自动生成字幕：** 需要 macOS 26 或更高版本，使用 macOS 自带的语音识别，结果可能有错字。第一次使用一种语言时，macOS 会从 Apple 下载语音模型。
- **订阅：** Mac Download Manager 开着时每小时检查一次，只能找到不登录就能访问的内容。
- **转换视频：** 原文件始终保留。压缩后没有变小时，不保留新文件。HDR 视频做成 GIF 后颜色可能不同。
- **设置备份：** 包含设置、分类、网站规则和订阅，不含密码、站点登录和下载记录。能运行程序或让别人控制 Mac Download Manager 的选项也不含，换 Mac 后需要重新打开。
- **压缩包密码：** 只支持 ZIP，不支持加密的 7z 和 RAR。
- **共享菜单里没有 Mac Download Manager：** 先打开一次 Mac Download Manager，再到“系统设置 → 通用 → 登录项与扩展 → 共享”里打开。
- **拒绝只下载不上传的客户端：** 按对方报出的名称识别，隐藏名称的客户端仍能连接。
- **广告片段：** 时间来自 [SponsorBlock](https://sponsor.ajay.app/)，只适用于有人标记过的 YouTube 视频。
- **SFTP：** 使用你自己的 SSH 密钥，或你填写的用户名和密码。服务器的身份变了，Mac Download Manager 会拒绝连接。
- **换新地址后从头开始：** 服务器支持续传才能接着下。使用代理或站点登录时也会从头开始。
- **多个地址：** 按文件大小和随机抽查的内容核对，不是逐字节比较。需要完全确定时，请用网站公布的校验值核对下载好的文件。
- **怎么卸载：** 在 Chrome 的扩展页面移除 Mac Download Manager，退出并删除“应用程序”里的 Mac Download Manager。要清除下载记录和设置，再删除“资源库/Application Support/FluxLocal”文件夹。
- **怎么核对下载的文件：** 在终端运行 `shasum -a 256`，后面跟安装包的路径，与 Releases 里的 SHA256SUMS.txt 比较。

## 从源代码构建

需要 Command Line Tools，不需要 Homebrew。

```bash
bash build.sh
```

第一次构建会下载 Python、yt-dlp、FFmpeg、LAME 和 aria2 源代码，核对 SHA-256，并编译后三个。做安装镜像用 `bash dmg.sh`。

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
| Source/daily.swift | 防睡眠、通知、登录时打开、网站规则、分时段限速、悬浮小窗 |
| Source/clips.swift、video.swift | 片段、封面、广告片段、直播录制 |
| Source/control.swift、cli.py、Remote/ | 手机、命令行和 MCP |
| Source/listing.swift、listing.py | 从链接选择文件、WebDAV、SFTP、插件 |
| Source/rules.swift、automation.swift、feeds.py、unlock.py | 自动重试、命名、订阅、压缩包密码、重复文件和统计 |
| Source/plus.swift | 视频转换、设置备份、快捷指令、检查新版本 |
| Source/captions.swift | 自动生成字幕 |
| Source/aria.swift | 供 aria2 脚本使用的接口 |
| Source/intents.swift、share.swift | 快捷指令和共享菜单 |
| aria2.patch | 对 aria2 的唯一一处改动 |
| Source/transfer.py | 分段下载 |
| Source/bridge.py | Chrome 与主程序之间的桥接 |
| Source/engine.py、grabber.py | 流媒体引擎、站点抓取 |
| Chrome/ | 浏览器扩展 |
| install.sh | 终端安装脚本 |
| Installer/ | 安装窗口的背景、布局和各种语言的安装说明 |
| Locale/ | 各语言译文，`python3 Locale/build.py` 重新生成扩展的语言包 |

## 许可

Copyright © 2026 lts。采用 [PolyForm Noncommercial 1.0.0](LICENSE)：可以学习、个人使用、修改和非商业分享，**不可以用于商业用途**，包括出售、收费提供、放进付费产品。再分发时必须保留 LICENSE 里的 Required Notice。

因为限制商业用途，它属于“源码可见”，不是 OSI 定义的开源软件。第三方组件见 [THIRD_PARTY.md](THIRD_PARTY.md)。

## 使用须知

使用前请阅读[用户协议](TERMS.md)和[隐私政策](PRIVACY.md)。Mac Download Manager 的作者不会收集你的任何数据。

只下载你拥有权利或已获授权的内容，并遵守当地法律和网站条款。软件按现状提供，没有任何担保。本项目与文中提到的网站和软件没有关联，也与 Apple Inc. 没有关联。Mac 是 Apple Inc. 的商标。
