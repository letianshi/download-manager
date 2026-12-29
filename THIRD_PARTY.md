# Third-party components

These com⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ponents are not in the repository. The build downloads them from their official sources, and the installer includes compiled copies. Full license texts are in LICENSES. They are not covered by this project's LICENSE; each has its own.

| Component | Purpose | License |
| --- | --- | --- |
| [FFmpeg](https://ffmpeg.org) 9.0 | Merges audio and video. Separate program, source not modified | LGPL 2.1 or later |
| [LAME](https://lame.sourceforge.io) 4.1 | Saves audio as MP3. Built into the FFmpeg program, source not modified | LGPL 2 or later |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) 2026.12.12 | Reads streaming media. Runs as a separate process | Unlicense |
| [aria2](https://aria2.github.io) 1.37.0 | BitTorrent downloads. Separate program, modified by Mac Download Manager on 2026-12-29 to refuse chosen clients (aria2.patch) | GPL 2.0 or later |
| [Python](https://www.python.org) 3.12.16 (built by [python-build-standalone](https://github.com/astral-sh/python-build-standalone)) | Runs the bridge and the downloader | PSF License, plus OpenSSL and other components |

Sponsor segment times come from [SponsorBlock](https://sponsor.ajay.app/) under CC BY-NC-SA 4.0 and are looked up only when you use that feature. The optional public tracker list comes from [ngosang/trackerslist](https://github.com/ngosang/trackerslist).

# 第三方组件

仓库里不包含这些组⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件，构建时从官方来源下载；安装包里带有编译好的版本，许可全文见 LICENSES。它们不适用本项目的 LICENSE，各有自己的许可。

| 组件 | 用途 | 许可 |
| --- | --- | --- |
| [FFmpeg](https://ffmpeg.org) 9.0 | 合并音视频，独立程序，未修改源代码 | LGPL 2.1 或更高版本 |
| [LAME](https://lame.sourceforge.io) 4.1 | 把声音存为 MP3，编入 FFmpeg 程序，未修改源代码 | LGPL 2 或更高版本 |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) 2026.12.12 | 解析流媒体，独立进程调用 | Unlicense |
| [aria2](https://aria2.github.io) 1.37.0 | BT 下载，独立程序，Mac Download Manager 于 2026-12-29 修改，可拒绝指定的客户端（见 aria2.patch） | GPL 2.0 或更高版本 |
| [Python](https://www.python.org) 3.12.16（[python-build-standalone](https://github.com/astral-sh/python-build-standalone) 编译） | 运行桥接和下载程序 | PSF License，另含 OpenSSL 等组件 |

广告片段的时间来自 [SponsorBlock](https://sponsor.ajay.app/)，采用 CC BY-NC-SA 4.0，只在你使用该功能时查询。可选的公共 Tracker 列表来自 [ngosang/trackerslist](https://github.com/ngosang/trackerslist)。
