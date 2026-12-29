<div align="center">

<img src="docs/images/icon.png" width="112" alt="">

# Mac Download Manager

Mac 上的多线程下载管理器。<br>分段下载、断点续传、接管浏览器下载、保存网页视频。

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=版本&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/语言-32-2e7d32) [![License](https://img.shields.io/badge/许可-PolyForm%20Noncommercial-8a6d3b)](LICENSE)

[安装](#安装) · [功能](#功能) · [文档](#文档) · [常见问题](docs/faq.zh-CN.md)

<sub>[English](README.md) · **简体中文** · [繁體中文](docs/i18n/README.zh-Hant.md) · [Español](docs/i18n/README.es.md) · [Français](docs/i18n/README.fr.md) · [Deutsch](docs/i18n/README.de.md) · [Italiano](docs/i18n/README.it.md) · [Português](docs/i18n/README.pt.md) · [Nederlands](docs/i18n/README.nl.md) · [Svenska](docs/i18n/README.sv.md) · [Polski](docs/i18n/README.pl.md) · [Čeština](docs/i18n/README.cs.md) · [Magyar](docs/i18n/README.hu.md) · [Română](docs/i18n/README.ro.md) · [Ελληνικά](docs/i18n/README.el.md) · [Русский](docs/i18n/README.ru.md) · [Українська](docs/i18n/README.uk.md) · [Türkçe](docs/i18n/README.tr.md) · [العربية](docs/i18n/README.ar.md) · [فارسی](docs/i18n/README.fa.md) · [עברית](docs/i18n/README.he.md) · [اردو](docs/i18n/README.ur.md) · [हिन्दी](docs/i18n/README.hi.md) · [বাংলা](docs/i18n/README.bn.md) · [தமிழ்](docs/i18n/README.ta.md) · [ไทย](docs/i18n/README.th.md) · [Tiếng Việt](docs/i18n/README.vi.md) · [Bahasa Indonesia](docs/i18n/README.id.md) · [Bahasa Melayu](docs/i18n/README.ms.md) · [Filipino](docs/i18n/README.fil.md) · [日本語](docs/i18n/README.ja.md) · [한국어](docs/i18n/README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/main-zh-dark.png">
  <img src="docs/images/main-zh.png" width="900" alt="主窗口">
</picture>

</div>

## 为什么用 Mac Download Manager

- **快。** 大文件分段下载，分段在下载中自动调整，每个文件最多 32 个连接。
- **不怕中断。** 断网或睡眠后自动接着下。链接过期了，换上新地址也能继续。拼接前先确认文件没有变过。
- **和浏览器配合。** 接管 Chrome 的下载，在网页上直接选择视频清晰度。
- **保护隐私。** 不用注册，没有广告，不收集使用数据。浏览器扩展不读取 Cookie。

## 安装

需要 macOS 14 或更高版本，以及 Apple 芯片的 Mac（M1 或更新）。

### 用终端安装

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

脚本会下载最新版本，核对 SHA-256，再装到“应用程序”。不需要管理员密码，也不改系统设置。更新时先退出应用，再运行同一行。

这样安装通常会跳过 macOS 对网上下载的应用的检查，运行前可以先看一遍 [install.sh](install.sh)。

### 用安装包安装

1. 在 [Releases](https://github.com/letianshi/mac-download-manager/releases/latest) 下载 dmg 文件，打开后把 Mac Download Manager 拖到“应用程序”。
2. 打开应用。它没有经过苹果公证，macOS 会提示无法验证开发者，点“**完成**”。
3. 到“**系统设置 → 隐私与安全**”，在页面下方找到 Mac Download Manager，点“**仍要打开**”。只需要一次。

安装包里有 32 种语言的安装说明。更新时先退出应用，再替换“应用程序”里的旧版本，下载记录和设置会保留。

### 连接浏览器

第一次打开时按“**连接浏览器**”的提示操作：在 Chrome 的扩展程序页面打开开发者模式，再把应用显示的文件夹拖进去。开发者模式要一直开着。扩展没有上架 Chrome 应用商店。

Microsoft Edge、Brave、Vivaldi、Opera、Arc 和 Chromium 可以使用同一个扩展，但还没有完整测试。不支持 Safari 和 Firefox。

## 功能

### 看清每一个分段

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/progress-zh-dark.png">
  <img src="docs/images/progress-zh.png" width="620" alt="进度窗口，显示实时分段和每个连接的速度">
</picture>

</div>

可以查看每个连接的速度，下载中随时改限速，也可以暂停，以后再继续。

### 在网页上保存视频

<div align="center">

<img src="docs/images/video-zh.png" width="760" alt="网页视频上的清晰度菜单">

</div>

播放视频后，在播放器上的按钮里选择清晰度。网页只提供分段时，Mac Download Manager 可以边播放边保存。

### 更多功能

| 类别 | 内容 |
| --- | --- |
| **下载** | 多个地址同时下载一个文件 · 链接过期后换新地址 · 队列和计划任务 · 批量链接和 `photo[001-100].jpg` 这样的编号链接 · Metalink · BT 和磁力链接 · MD5 和 SHA 校验 |
| **来源** | 从 GitHub、Hugging Face、Internet Archive、Dropbox、Google Drive、pixeldrain、WebDAV 和 SFTP 选择文件 · 站点抓取 · 网页上的全部图片和视频 · [插件](docs/plugins.md) |
| **视频和声音** | 录制 HLS 直播 · 截取片段 · 字幕和播放列表 · M4A 和 MP3 · HEVC 压缩 · GIF · 把字幕、封面和章节放进视频 · 在本机把语音转成字幕（macOS 26 或更高版本） |
| **整理** | 分类 · 自动命名 · 按网站设置速度、连接数和文件夹 · 用保存的密码解压 ZIP · 查找重复文件 · 下载统计 |
| **自动化** | 订阅播客、RSS、频道和播放列表 · 分时段限速 · 下载完成后运行快捷指令 · 备份设置 |
| **控制** | [手机、命令行、AI 助手（MCP）和 aria2 脚本](docs/automation.zh-CN.md) · 共享菜单 · 服务菜单 · 快捷指令 |
| **系统** | 浅色和深色外观 · 程序坞进度 · 系统通知 · 快速查看 · 下载时不让 Mac 睡眠 · 32 种语言 |

## 限制

- 不支持受 DRM 保护的内容，例如 Netflix 和 Spotify。Mac Download Manager 不绕过付费、登录或人机验证。
- 网站经常变化，不保证每个网站都能用。
- 暂不支持 DASH 直播。
- 目前只在一台 Mac 上测试过，欢迎反馈其他机型和 macOS 14 的使用情况。

## 隐私和安全

- 作者不收集你的任何数据。应用只连接你要下载的网站和你选择使用的服务，见[隐私政策](PRIVACY.md)。
- 手机、命令行和 aria2 控制默认关闭。打开后也不能删除任务、读取文件或修改设置。
- 每天检查新版本默认关闭。它只提示，不会自动安装。
- 每个版本都附有 `SHA256SUMS.txt`，也可以[自己构建](docs/development.zh-CN.md)。

## 文档

| 文档 | 内容 |
| --- | --- |
| [常见问题](docs/faq.zh-CN.md) | 解决问题、已知限制、更新和卸载 |
| [命令行、AI 助手和手机](docs/automation.zh-CN.md) | `mdm` 命令、MCP、aria2 和手机控制 |
| [编写插件](docs/plugins.md) | 增加对某个网站的支持 |
| [开发说明](docs/development.zh-CN.md) | 构建、测试和代码结构 |

<details>
<summary><b>支持的语言</b></summary>

<br>

English、简体中文、繁體中文、Español、Français、Deutsch、Italiano、Português、Nederlands、Svenska、Polski、Čeština、Magyar、Română、Ελληνικά、Русский、Українська、Türkçe、العربية、فارسی、עברית、اردو、हिन्दी、বাংলা、தமிழ்、ไทย、Tiếng Việt、Bahasa Indonesia、Bahasa Melayu、Filipino、日本語、한국어

第一次打开时选择语言，以后可以在“**查看 → 🌐 选择语言…**”里更换。扩展使用浏览器的语言。Chrome 不提供乌尔都语，扩展会显示英文。

译文没有请母语者校对。用户协议和隐私政策只有中文和英文。

</details>

## 参与

遇到问题或有建议，欢迎[提交 Issue](https://github.com/letianshi/mac-download-manager/issues/new/choose)。Issue 是公开的，不要填写密码或带签名的链接。也特别欢迎改进译文，方法见[开发说明](docs/development.zh-CN.md#翻译)。

## 许可

Copyright © 2026 lts。采用 [PolyForm Noncommercial 1.0.0](LICENSE)。

可以学习、个人使用、修改和非商业分享。**不可以用于商业用途**，包括出售、收费提供、放进付费产品。再分发时必须保留 LICENSE 里的 Required Notice。因此它属于“源码可见”，不是 OSI 定义的开源软件。

Mac Download Manager 使用了 [yt-dlp](https://github.com/yt-dlp/yt-dlp)、[FFmpeg](https://ffmpeg.org)、[LAME](https://lame.sourceforge.io) 和 [aria2](https://aria2.github.io)，它们的许可见 [THIRD_PARTY.md](THIRD_PARTY.md)。

## 使用须知

使用前请阅读[用户协议](TERMS.md)。只下载你拥有权利或已获授权的内容，并遵守当地法律和网站条款。软件按现状提供，没有任何担保。

本项目与文中提到的网站和软件没有关联，也与 Apple Inc. 没有关联。Mac 和 macOS 是 Apple Inc. 的商标。
