# 隱私政策 · Mac Download Manager

<!--nav-->

[使用者條款](TERMS.zh-Hant.md) · [Mac Download Manager](../i18n/README.zh-Hant.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · **繁體中文** · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

生效日期：2026-12-30

## 重點

- 作者不接收、收集、出售或分享你的資料。
- 沒有帳號、廣告或使用分析，作者也沒有營運任何伺服器。
- 下載內容、下載記錄與設定都留在你的 Mac 上。
- 本 App 只連接你要下載的網站與你選擇使用的服務。

本政策適用於 Mac Download Manager（以下稱「本 App」）及其瀏覽器擴充功能。

## 1. 留在你 Mac 上的內容

- 下載內容、連結、來源頁面網址、設定、未完成的檔案、訂閱、外掛程式與 SFTP 伺服器的身分資訊。它們儲存在 Library/Application Support/FluxLocal 檔案夾中，直到你刪除為止。
- 你在「選項 → 網站登入」中儲存的帳號。密碼存放在 macOS 鑰匙圈中，只用於你選擇的網站。為單次下載輸入的使用者名稱與密碼只留在記憶體中，結束本 App 後清除。
- 你儲存的壓縮檔密碼。只有你的 Mac 帳號能讀取這個檔案，但它沒有加密。
- 統計：每天從每個網站完成了多少下載，最多保留 400 天。你可以在統計頁面清除。
- 製作字幕用的語音。辨識在你的 Mac 上進行，聲音不會上傳。macOS 可能會從 Apple 下載語音模型。
- 設定備份只儲存到你選擇的位置。其中包含你的訂閱、網站規則與檔案夾，請當作私人檔案保管。
- 只有開啟「監視剪貼簿中的下載連結」後，才會讀取剪貼簿。
- 如果你選擇了下載完成後執行的捷徑，完成的檔案會交給它。

## 2. 瀏覽器擴充功能

為了找到影片並接管下載，擴充功能需要存取你在 Chrome 或其他以 Chromium 為基礎的瀏覽器中開啟的網頁。

- 它讀取影片網址、畫質、標題與回應類型，用來顯示下載按鈕。
- 它把你選擇下載之內容的連結、檔案名稱、大小、來源頁面網址或檔案內容，交給你 Mac 上的本 App。
- 對於需要登入的檔案，它讓瀏覽器以你現有的登入狀態取得。它不讀取也不儲存 Cookie 或密碼。
- 它儲存按鈕位置等設定，以及一個用來繼續下載的隨機編號。

擴充功能不會把這些資料傳送給作者，不用於廣告，也不出售。它遵守 Chrome Web Store 使用者資料政策中的「有限使用」規定。「複製診斷資訊」只會把擴充功能版本、時間、網站名稱與播放器狀態放到剪貼簿，不含完整連結。是否分享由你決定。

## 3. 你下載內容的網站

- 本 App 直接連接存放檔案或影片的網站及其內容伺服器。它們能看到你的 IP 位址，有時還能看到來源頁面網址，和你使用瀏覽器時一樣。它們可能位於其他國家，並適用各自的隱私政策。
- 如果你設定了代理伺服器，一般檔案下載會經過它。影片、網站擷取、檔案列表、訂閱、外掛程式、SFTP 與 BitTorrent 不使用代理伺服器。

## 4. BitTorrent

- **使用 BitTorrent 時，其他人能看到你的 IP 位址與正在下載的內容。** 對於種子或磁力連結，本 App 會連接其中的 Tracker、分享相同內容的其他人，以及公共 BitTorrent 網路（DHT），並透過 dht.transmissionbt.com 加入該網路。
- 私有種子不使用 DHT。最近用過的 DHT 位址儲存在 FluxLocal 檔案夾中。如果開啟做種，完成的種子會繼續上傳，直到達到你設定的分享率，最長 24 小時，或到你結束 App 為止。如果從不使用種子或磁力連結，就不會有這些連線。

## 5. 你選擇使用的服務

- 從連結選擇檔案時，會向 GitHub、Hugging Face、Internet Archive、Google Drive、pixeldrain 或你輸入的伺服器查詢檔案列表。
- 移除贊助片段時，會把 YouTube 影片編號之指紋（SHA-256）的前四個字元傳送給 sponsor.ajay.app，再於你的 Mac 上找出對應的影片。
- 訂閱：App 開啟時，每小時連接一次你訂閱的每個網址。
- 如果開啟公共 Tracker 列表，每天會從 GitHub 下載一次。私有種子不使用它。
- 如果開啟版本檢查，每天會向 GitHub 查詢一次最新版本號。
- 外掛程式可以連接它聲明的網站。加入外掛程式前，本 App 會顯示這些網站。

## 6. 手機、命令列與 AI 助理

- 這些功能預設全部關閉。命令列與 aria2 介面只能在這台 Mac 上使用。手機頁面由你的 Mac 提供給區域網路，不經過其他伺服器。
- 手機的請求有簽章但沒有加密，因此同一網路中的其他人可能看到檔案名稱與連結。金鑰儲存在 FluxLocal 檔案夾中，你可以隨時撤銷所有手機。
- 你連接的 AI 助理能看到你的下載列表。它如何處理這些內容，適用其供應商的隱私政策。

## 7. 你的權利

- 隱私法律賦予你對個人資料的權利，例如查看、更正、刪除與轉移資料，或反對使用或出售資料。這些法律包括歐盟與英國的 GDPR、美國加州的 CCPA、巴西的 LGPD、中國的 PIPL、日本的 APPI、韓國的 PIPA 與印度的 DPDP 法案。
- 作者沒有關於你的任何資料，也不會對你作自動化決策。你可以在自己的 Mac 上查看、修改、複製與刪除全部內容，不需要向任何人申請。本 App 同樣不收集兒童的資料。
- 對於你使用過的網站或服務所保存的資料，請聯絡該網站或服務。你也可以向所在地的資料保護機關申訴。

## 8. 刪除你的資料

1. 在「選項 → 網站登入」中移除已儲存的帳號，它們在鑰匙圈中的密碼會一併刪除。
2. 在瀏覽器的擴充功能頁面移除擴充功能。
3. 結束並刪除本 App，再刪除 FluxLocal 檔案夾。

你下載的檔案不受影響。

## 9. GitHub 與政策變更

- 如果你從 GitHub 下載本 App，或在那裡給專案留言，適用 GitHub 的隱私政策。你在那裡發布的內容是公開的，請不要寫上私人連結與密碼。
- 如果本政策有重要變更，新版本會請你重新閱讀。如果譯文與英文不一致，以英文為準，除非你所在地的法律另有規定。
