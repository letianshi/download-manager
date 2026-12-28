# Flux Download Manager for Mac

Mac 上的多线程⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠下载管理器：分段下载大文件，断网后接着下，接管 Chrome 的下载，保存你有权保存的网页视频。

*A multi-threaded download manager for macOS with a Chrome extension. Source-available for noncommercial use only. Chinese UI.*

![主窗口](docs/main.png)

## 功能

- 动态分段下载、断点续传、限速、每个任务单独设置连接数
- 队列、计划任务、分类、批量下载、站点抓取
- 接管 Chrome 下载，用浏览器现有的登录状态下载附件，扩展不读取 Cookie
- 在网页播放器上选择清晰度；网页只提供分段时可以边播边存
- 续传前核对文件版本，不把不同版本的内容拼在一起

不破解 DRM，不绕过付费、登录和人机验证。

## 构建

需要 Apple 芯片、macOS 14 或更高版本，以及 Command Line Tools。

```bash
brew install python@3.12
```

```bash
bash build.sh
```

第一次构建会从 P⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠yPI 和 ffmpeg.org 下载依赖、核对 SHA-256，并编译 FFmpeg。完成后把 Flux.app 放到固定位置并打开。

## 连接 Chrome

1. 在仓库目录运行 `bash register.sh`，登记本机桥接。移动 Flux.app 后要重新运行。
2. 打开 `chrome://extensions`，开启“开发者模式”。
3. 点“加载已解压的扩展程序”，选择仓库里的 Chrome 文件夹。

## 测试

需要 Node 22 和带 libx264 的 ffmpeg（`brew install node ffmpeg`），只用来生成样片。

```bash
bash test.sh
```

## 目录

| 位置 | 内容 |
| --- | --- |
| Source/main.swift | 主程序和界面 |
| Source/transfer.py | 分段下载 |
| Source/bridge.py | Chrome 与主程序之间的桥接 |
| Source/engine.py、grabber.py | 流媒体引擎、站点抓取 |
| Chrome/ | 浏览器扩展 |

## 许可

Copyright⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ © 2026 lts。采用 [PolyForm Noncommercial 1.0.0](LICENSE)：可以学习、个人使用、修改和非商业分享，**不可以用于商业用途**，包括出售、收费提供、放进付费产品。再分发时必须保留 LICENSE 里的 Required Notice。

因为限制商业用途，它属于“源码可见”，不是 OSI 定义的开源软件。第三方组件见 [THIRD_PARTY.md](THIRD_PARTY.md)。

## 使用须知

只下载你拥有权利或⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠已获授权的内容，并遵守当地法律和网站条款。软件按现状提供，没有任何担保。本项目与文中提到的网站和软件没有关联。
