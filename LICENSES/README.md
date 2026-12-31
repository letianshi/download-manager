第三方组件 / T⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠hird-party components

Download Manager 自身的代码适用应用包内的 LICENSE，不适用下列许可证。Download Manager's own code is covered by LICENSE, not by the licenses below.

FFmpeg 9.0
  独立程序，位于应用包内的 Contents/MacOS/ffmpeg。LGPL 2.1 或更高版本，未修改源代码。
  A separate program inside the app at Contents/MacOS/ffmpeg. LGPL version 2.1 or later. The source code is unmodified.
  源代码 / Source code: 与安装包一起放在 GitHub 的 Releases 页，编译脚本是仓库里的 ffmpeg.sh。
  Provided next to the installer on the GitHub Releases page; the build script is ffmpeg.sh in the repository.
  https://github.com/letianshi/download-manager/releases
  许可全文 / License text: ffmpeg-LGPLv2.1

LAME 4.1
  编入 Contents/MacOS/ffmpeg，用来把声音存为 MP3。LGPL 2 或更高版本，未修改源代码。
  Built into Contents/MacOS/ffmpeg to save audio as MP3. LGPL version 2 or later. The source code is unmodified.
  源代码 / Source code: 与安装包一起放在 GitHub 的 Releases 页，编译脚本是仓库里的 ffmpeg.sh。
  Provided next to the installer on the GitHub Releases page; the build script is ffmpeg.sh in the repository.
  https://lame.sourceforge.io
  许可全文 / License text: lame-LGPLv2

aria2 1.37.0
  独立程序，位于应用包内的 Contents/MacOS/aria2c。GPL 2.0 或更高版本。Download Manager 于 2026-12-29 和 2026-12-31 修改，用来拒绝指定的客户端和地址、手动添加连接对象，改动见 aria2.patch。
  A separate program inside the app at Contents/MacOS/aria2c. GPL version 2.0 or later. Modified by Download Manager on 2026-12-29 and 2026-12-31 to refuse chosen clients and addresses and to accept peers added by hand; the changes are in aria2.patch.
  源代码和 aria2.patch / Source code: 与安装包一起放在 GitHub 的 Releases 页，编译脚本是仓库里的 aria2.sh。
  Provided with aria2.patch next to the installer on the GitHub Releases page; the build script is aria2.sh in the repository.
  https://github.com/letianshi/download-manager/releases
  许可全文 / License text: aria2-GPLv2

gallery-dl 1.32.23
  独立程序，位于应用包内的 Contents/Resources/gallery。仅 GPL 2.0，未修改源代码，编译成 Python 字节码。
  A separate program inside the app at Contents/Resources/gallery. GPL version 2 only. The source code is unmodified and compiled to Python bytecode.
  源代码 / Source code: 与安装包一起放在 GitHub 的 Releases 页 / Provided next to the installer on the GitHub Releases page.
  https://github.com/letianshi/download-manager/releases
  许可全文 / License text: gallery-dl-GPLv2
  它使用 / It uses: Requests 2.34.2 (requests-Apache2), urllib3 2.8.1 (urllib3-MIT), idna 3.22 (idna-BSD), charset-normalizer 3.5.3 (charset-normalizer-MIT), certifi 2026.11.20 (certifi-MPL2, https://github.com/certifi/python-certifi)

yt-dlp 2026.12.12
  Unlicense. 许可全文 / License text: yt-dlp

Python 3.12.16
  PSF License. 许可全文 / License text: python
  包含以下组件 / Includes:
  OpenSSL 3.5.10 (Apache License 2.0), zlib 1.2.12 (zlib License),
  Expat 2.11.0 (MIT License), libffi (MIT License), bzip2 (bzip2 License), XZ Utils liblzma (0BSD), mpdecimal (BSD 2-Clause),
  ncurses (MIT-style License), libedit (BSD License).
