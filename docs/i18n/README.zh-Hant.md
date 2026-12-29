<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Mac 上的免費下載管理程式。**<br>用想要的畫質存下網頁影片，大檔案中斷了也能接著下載。

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[你可以用它做什麼](#use) · [安裝 Mac Download Manager](#install) · [功能](#features) · [限制](#limits) · [文件](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · **繁體中文** · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-zh.gif" width="900" alt="存下正在看的影片">

<sub>以示範影片在 App 中實際錄製，下載過程經過加速。</sub>

</div>

<a id="use"></a>

## 你可以用它做什麼

### 存下正在看的影片

播放影片，按一下播放器上的按鈕，再選畫質。

### 大檔案不必從頭再來

Wi-Fi 斷了，或 Mac 睡眠了？App 會自己接著下載。你也可以先暫停，晚點再繼續。連結過期時貼上新的，就能從原來的位置接著下載。

<div align="center">

<img src="../images/demo-resume-zh.gif" width="900" alt="大檔案不必從頭再來">

</div>

### 還可以這樣用

- **留住整個網頁的內容。** 列出網頁上的圖片、影片和檔案，勾選想要的就好。
- **追蹤 Podcast、頻道或播放清單。** 訂閱一次，App 開著時就會下載新內容。
- **晚上再下載。** 排好佇列，設定開始時間，下載完還能讓 Mac 關機。
- **只要聲音，或只要一段。** 存成 M4A 或 MP3，剪出片段，也能把語音轉成字幕。
- **從 GitHub、Hugging Face 或 Google Drive 挑檔案。** 貼上連結，勾選想要的檔案。
- **用手機或 AI 助理。** 兩者都能加入下載項目。

<a id="install"></a>

## 安裝 Mac Download Manager

需要 Apple 晶片的 Mac（M1 或更新）和 macOS 14 或以上版本。

### 終端機

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

指令稿會下載最新版本，核對 SHA-256 後再安裝。更新時先結束 App，再執行同一行。這種方式通常會略過 macOS 對網路下載 App 的檢查，執行前可以先閱讀 [install.sh](../../install.sh)。

### 安裝映像檔

1. [安裝映像檔 (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. 將 Mac Download Manager 拖到「**應用程式**」檔案夾。
3. 從「**應用程式**」打開 Mac Download Manager。macOS 會提示無法驗證開發者，按「**完成**」。
4. 打開「**系統設定**」→「**隱私權與安全性**」，向下捲動找到 Mac Download Manager，按「**強制打開**」。只需要做一次。
5. 選擇語言，閱讀並同意協議。

### 連線瀏覽器

依照 Mac Download Manager 裡的提示連接 Chrome：

1. 開啟 Chrome，把網址 chrome://extensions 貼上到網址列並按 Return。
2. 開啟頁面右上角的「開發人員模式」，之後請保持開啟。
3. 把 Finder 裡的 Mac Download Manager Extension 資料夾拖到這個頁面上。

<a id="features"></a>

## 功能

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-zh-Hant-dark.webp">
  <img src="images/main-zh-Hant.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **快。** 大型檔案分段下載，每個檔案最多 32 個連線。
- **下載：** 多個網址同時下載一個檔案、佇列與排程、批次與編號連結、Metalink、BitTorrent 與磁力連結、MD5 與 SHA 核對。
- **來源：** GitHub、Hugging Face、Internet Archive、Dropbox、Google Drive、pixeldrain、WebDAV、SFTP、網站抓取與外掛程式。
- **影片與聲音：** 錄製 HLS 直播、擷取片段、字幕、播放列表、M4A 與 MP3、HEVC 壓縮、GIF，以及在本機把語音轉成字幕（macOS 26 或以上版本）。
- **整理與自動化：** 分類、自動命名、網站規則、解壓縮、尋找重複檔案、訂閱、分時段限速、捷徑與設定備份。
- **控制：** 手機、命令列、AI 助理（MCP）與 aria2 指令稿。預設全部關閉。
- **保護隱私。** 不用註冊，沒有廣告，不收集使用資料。擴充功能不讀取 Cookie。

<a id="limits"></a>

## 限制

- 不支援受 DRM 保護的內容，例如 Netflix 與 Spotify，也不會繞過付費、登入或真人驗證。
- 網站經常變動，不保證每個網站都能使用。目前只在一台 Mac 上測試過，譯文未經母語人士校對。

<a id="documentation"></a>

## 文件

詳細說明只有英文與簡體中文：

- [常見問題](../faq.zh-CN.md)
- [命令列、AI 助理與手機](../automation.zh-CN.md)
- [外掛程式（英文）](../plugins.md)
- [開發說明](../development.zh-CN.md)

<a id="license"></a>

## 授權

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

僅可免費用於非商業用途。不得出售、收費提供或放進付費產品。再次散布時必須保留 LICENSE 中的 Required Notice。

請只下載你擁有權利或已獲授權的內容。軟體依現狀提供，不附任何保證。本專案與 Apple Inc. 無關，Mac 與 macOS 是 Apple Inc. 的商標。

[使用者條款](../legal/TERMS.zh-Hant.md) · [隱私政策](../legal/PRIVACY.zh-Hant.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
