# 常见问题

[English](faq.md) | 简体中文 | [返回 README](../README.zh-CN.md)

## 浏览器和网站

### 网页上没有下载按钮

先播放视频，再刷新网页试一次。仍然没有时，点 Chrome 工具栏上的 Download Manager 查看连接状态，并确认“开发者模式”还开着。

### 某个网站下载不了

网站经常变化，不保证都能用。受 DRM 保护的视频（例如 Netflix）不支持。

### Firefox 里的扩展不见了

Firefox 只保留经过 Mozilla 签名的扩展，这份扩展没有签名。每次重新打开 Firefox 后，在 Download Manager 里打开“连接浏览器”，选 Firefox，再按步骤装一次。已经交给 Download Manager 的下载不受影响。

## 下载

### 换新地址后从头开始

服务器支持续传才能接着下。使用代理或站点登录时也会从头开始。

### 多个地址

按文件大小和随机抽查的内容核对，不是逐字节比较。需要完全确定时，请用网站公布的校验值核对下载好的文件。

### 压缩包密码

只支持 ZIP，不支持加密的 7z 和 RAR。

### SFTP

使用你自己的 SSH 密钥，或你填写的用户名和密码。服务器的身份变了，Download Manager 会拒绝连接。

### 订阅

Download Manager 开着时每小时检查一次，只能找到不登录就能访问的内容。

### 怎么核对下载的文件

在终端运行 `shasum -a 256`，后面跟安装包的路径，与 Releases 里的 SHA256SUMS.txt 比较。

### 校验值和开发者签名

右键点已完成的文件。“**核对网站公布的校验值**”会在下载地址旁边找 `SHA256SUMS` 这类校验文件。一致只说明文件和网站公布的一样，不代表它安全。

DMG、PKG 和应用还可以“**检查开发者签名**”，看看是谁签的名、苹果有没有检查过。有签名也不能保证应用没有问题。

## 视频

### 直播

从添加时开始录，够了就点“停止录制并保存”。暂不支持 DASH 直播。

### 自动生成字幕

需要 macOS 26 或更高版本，使用 macOS 自带的语音识别，结果可能有错字。第一次使用一种语言时，macOS 会从 Apple 下载语音模型。

### 转换视频

原文件始终保留。压缩后没有变小时，不保留新文件。HDR 视频做成 GIF 后颜色可能不同。

### 广告片段

时间来自 [SponsorBlock](https://sponsor.ajay.app/)，只适用于有人标记过的 YouTube 视频。

## BT

### BT 很慢或一直没有进度

速度取决于有没有人在分享。如果 macOS 询问是否允许 Download Manager 或 aria2c 接受传入连接，允许后通常会更快。Download Manager 边下载边上传，没有打开做种时，下载完成后停止上传，BT 不使用你设置的代理。

### BT 边下边看

Download Manager 可以先下载开头和结尾，但不能严格按顺序下载，预览可能停在还没下载的地方。

### 拒绝只下载不上传的客户端

按对方报出的名称识别，隐藏名称的客户端仍能连接。

## 应用

### 怎么看有没有新版本

点“帮助 → 关于 Download Manager → 查看新版本”。也可以在选项里打开每天检查，默认关闭。它只提示，不会自动下载或安装。

### 共享菜单里没有 Download Manager

先打开一次 Download Manager，再到“系统设置 → 通用 → 登录项与扩展 → 共享”里打开。

### 设置备份

包含设置、分类、网站规则和订阅，不含密码、站点登录和下载记录。能运行程序或让别人控制 Download Manager 的选项也不含，换 Mac 后需要重新打开。

### 怎么卸载

1. 如果保存过站点登录，先在“选项 → 站点登录”里删除，钥匙串里的密码会一起删除。
2. 在浏览器的扩展页面移除 Download Manager。
3. 退出 Download Manager，再从“应用程序”里删除它。
4. 要清除下载记录和设置，删除个人文件夹里的 `Library/Application Support/FluxLocal` 文件夹。
5. 要清除所有痕迹，再删除 `Library/Preferences` 里的 `local.flux.macdownload.plist`，以及每个浏览器的 `NativeMessagingHosts` 文件夹里的 `local.flux.bridge.json`。Chrome 的这个文件夹在 `Library/Application Support/Google/Chrome`，Firefox 的在 `Library/Application Support/Mozilla`。

下载好的文件不受影响。
