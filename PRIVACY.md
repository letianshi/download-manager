# Mac Download Manager Privacy policy

Version: 2026-12-29

**The author of Mac Download Manager does not receive or collect any of your data.** Mac Download Manager has no accounts, analytics or advertising, and no server of its own. Your downloads and download history stay on your Mac.

## What stays on your Mac

- Downloads, links, source page addresses, folders, settings and unfinished parts, in the folder Library/Application Support/FluxLocal. Plug-ins and the identities of SFTP servers are kept there too.
- Accounts you enter under 站点登录 (Site logins). Passwords are stored in the macOS keychain and used only when connecting to the sites you chose.
- A user name and password entered for a single download are kept only in memory and cleared when you quit Mac Download Manager.
- Subscriptions, passwords you save for archives, and statistics: how much finished each day from each site, kept for up to 400 days. They are in the FluxLocal folder, and the statistics are never sent anywhere. The archive password file can be read only by your Mac account, but it isn't encrypted. You can clear the statistics on their page.
- Generated subtitles: speech is recognised on your Mac and the audio isn't uploaded. macOS may download the speech model for a language from Apple.
- A settings backup is saved only where you choose. It lists your subscriptions, site rules and folders, so treat it as private.
- If you choose a shortcut to run after downloads, the finished file is handed to it. What happens next depends on that shortcut.
- Clipboard: not read by default. Mac Download Manager looks for download links there only if you turn on 监视剪贴板中的下载链接 (Watch the clipboard for download links) in the options.

## Browser extension

The same ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠applies when you use the extension in another browser based on Chromium, such as Microsoft Edge or Brave.

The extension needs access to the pages you open to find video addresses and take over downloads. It:

- reads video addresses, qualities, titles and response type information in the page, to show the download button.
- passes the link, file name, size, source page address or file content of what you choose to download to Mac Download Manager on your Mac.
- lets Chrome fetch files that need sign-in or a visitor session, using your existing state on that site. The extension does not read or store cookies or passwords.
- stores settings such as the panel position in Chrome, plus a random number used to resume unfinished downloads.

The exten⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠sion does not send this data to the author, use it for advertising, or sell it.

复制诊断信息 (Copy diagnostics) only puts text on your clipboard: the extension version, time, website name and player state, without full links. You decide whether to share it.

## Sites that receive requests

When you ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠download, or look up available qualities, Mac Download Manager and the extension connect directly to the site that hosts the video or file and the content servers it uses. They can see your IP address, and some also receive the source page address, much as when you visit them in a browser. If you set a proxy, ordinary file downloads go through it. Video, the site grabber, file lists, subscriptions, plug-ins, SFTP and BitTorrent do not use it. Those sites handle data under their own privacy policies.

**BitTorrent works differently.** When you download a torrent or magnet link, or view what a magnet link contains, Mac Download Manager connects to the trackers it lists, to other people sharing the same content, and to the public BitTorrent network (DHT), which it joins through dht.transmissionbt.com. They can see your IP address and what you are downloading. BitTorrent does not use the proxy you set. Private torrents do not use DHT. Mac Download Manager keeps a list of recent DHT addresses in the FluxLocal folder. If you never use torrents or magnet links, Mac Download Manager makes none of these connections.

If you turn on seeding, Mac Download Manager keeps uploading a finished torrent until it reaches the ratio you chose, for up to 24 hours or until you quit.

**Some features contact another service, and only when you use them:**

- Choosing files from a link asks GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain or the server you entered for the list of files.
- Removing sponsor segments sends the first four characters of a fingerprint (SHA-256) of the YouTube video ID to sponsor.ajay.app, which returns the times for many videos. Mac Download Manager picks out yours on your Mac.
- Subscriptions contact each address you subscribed to once an hour while Mac Download Manager is open. You can turn off or delete each one.
- The public tracker list is downloaded from GitHub once a day if you turn it on. Private torrents don't use it.
- A plug-in can contact the sites it declares. Mac Download Manager shows them before you add it.

**Phone, command line and aria2 control are off by default.** The command line and the aria2 interface work only on this Mac. The phone page is served by your Mac to your local network, not through any other server. Requests are signed but not encrypted, so others on the same network may be able to see file names and the links you add. Keys are kept in the FluxLocal folder. You can revoke all phones at any time. If you connect an AI assistant, it can see your downloads list, and its provider's privacy policy applies to what it does with it.

Mac Downl⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠oad Manager checks for new versions only if you turn it on. It then asks GitHub once a day for the latest version number, and GitHub can see your IP address. If you download Mac Download Manager from a publishing platform such as GitHub, that platform's privacy policy applies.

## Deleting your data

1. Remove saved accounts under 选项 → 站点登录 (Options → Site logins). Their keychain passwords are deleted with them.
2. Remove Mac Download Manager on Chrome's extensions page.
3. Quit and delete Mac Download Manager, then delete the FluxLocal folder mentioned above.

Files you downloaded are not affected. Because the author holds no data about you, you can view, correct, export and delete it yourself on your own Mac, without asking the author.

## Changes

If the wa⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠y data is handled changes in a way that matters, this policy will be updated and a new version of the app will ask you to confirm again.

This policy is available in Chinese and English. If the two differ, the Chinese version applies unless your local law says otherwise.

# Mac Download Manager 隐私政策

版本日期：2026-12-29

**Mac Download Manager 的作者不会收到或收集你的任何数据。**Mac Download Manager 没有账号、统计、广告，也没有自己的服务器。下载内容和下载记录都留在你的电脑上。

## 只保存在你电脑上的数据

- 下载任务、链接、来源网页地址、保存位置、设置和未完成的分段，在“资源库/Application Support/FluxLocal”文件夹里。插件和 SFTP 服务器的身份记录也在这里。
- 你在“站点登录”里填写的账号密码，密码存放在 macOS 钥匙串中。只有连接你指定的网站时才会用到。
- 为单个任务填写的用户名和密码只留在内存里，退出 Mac Download Manager 后清除。
- 订阅、你保存的压缩包密码，以及下载统计：每天从每个网站完成了多少，最多保留 400 天。这些都在 FluxLocal 文件夹里，统计不会发给任何人。压缩包密码文件只有你的 Mac 账户能读取，但没有加密。统计可以在它的页面里清空。
- 自动生成字幕：在你的 Mac 上识别，声音不会上传。macOS 可能会从 Apple 下载某种语言的语音模型。
- 设置备份只存到你选择的位置，里面有订阅、网站规则和文件夹位置，请当作私人文件保管。
- 如果选择了下载完成后运行的快捷指令，下好的文件会交给它，之后怎么处理由那个快捷指令决定。
- 剪贴板：默认不读取。只有你在选项里开启“监视剪贴板中的下载链接”后，Mac Download Manager 才会查看剪贴板中是否有下载链接。

## 浏览器扩展

以下以 Chrom⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠e 为例，在 Microsoft Edge、Brave 等同类浏览器里使用时也一样。

扩展需要访问你打开的网页，才能找到视频地址和接管下载。它会：

- 读取网页里的视频地址、清晰度、标题和响应的类型信息，用来显示下载按钮。
- 把你选择下载的链接、文件名、大小、来源网页地址或文件内容，交给你电脑上的 Mac Download Manager。
- 下载需要登录或访客身份的文件时，由 Chrome 使用你在该网站现有的登录状态读取文件内容。扩展不会读取或保存 Cookie 和密码。
- 在 Chrome 里保存面板位置等设置，以及一个随机编号，用于继续未完成的下载。

扩展不会把这些数据发给作者，不用于广告，也不出售。

“复制诊断信息”只把内容放进剪贴板，包括扩展版本、时间、网站名称和播放器状态，不含完整链接。是否发给别人由你决定。

## 会收到请求的网站

下载或查询清晰度时⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠，Mac Download Manager 和扩展会直接连接视频或文件所在的网站，以及它们使用的内容服务器。对方能看到你的 IP 地址，部分网站还会收到来源网页地址，这和用浏览器访问时类似。如果你设置了代理，普通文件下载会经过代理；视频、站点抓取、文件列表、订阅、插件、SFTP 和 BT 不使用代理。这些网站如何处理数据，适用它们自己的隐私政策。

**BT 的情况不同。**下载种子或磁力链接，或查看磁力链接的内容时，Mac Download Manager 会连接其中列出的追踪服务器、分享同一内容的其他用户，以及公共 BT 网络（DHT，经 dht.transmissionbt.com 加入）。对方能看到你的 IP 地址和你在下载什么。BT 不使用你设置的代理。私有种子不使用 DHT。Mac Download Manager 会在 FluxLocal 文件夹里保存一份最近的 DHT 地址。如果你从不使用种子和磁力链接，Mac Download Manager 不会建立这些连接。

打开做种后，BT 下载完成时 Mac Download Manager 会继续上传，直到达到你选择的分享率，最长 24 小时，退出 Mac Download Manager 即停止。

**有些功能会连接其他服务，只在你使用时才会：**

- 从链接选择文件时，向 GitHub、Hugging Face、Internet Archive、Google Drive、pixeldrain 或你填写的服务器查询文件列表。
- 去掉广告片段时，把 YouTube 视频编号的指纹（SHA-256）的前四个字符发给 sponsor.ajay.app。对方返回许多视频的时间，由 Mac Download Manager 在你的电脑上挑出这一个。
- 订阅会在 Mac Download Manager 开着时每小时访问一次你订阅的地址，可以逐个关闭或删除。
- 打开“每天更新公共 Tracker 列表”后，每天从 GitHub 下载一次列表。私有种子不使用它。
- 插件可以访问它声明的网站，添加前 Mac Download Manager 会列出来。

**手机、命令行和 aria2 接口默认关闭。**命令行和 aria2 接口只在这台 Mac 上有效。手机页面由你的 Mac 直接提供给所在的局域网，不经过其他服务器。请求有签名但没有加密，同一网络里的人可能看到文件名和你添加的链接。密钥保存在 FluxLocal 文件夹里，你可以随时取消所有手机的权限。如果接入 AI 助手，它能看到你的下载列表，之后如何处理适用它的提供方的隐私政策。

只有你打开“每天检⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠查一次新版本”后，Mac Download Manager 才会每天向 GitHub 查询一次最新版本号，GitHub 能看到你的 IP 地址。从发布平台（例如 GitHub）下载 Mac Download Manager 时，适用该平台的隐私政策。

## 删除数据

1. 在“选项 → 站点登录”里移除保存的账号，钥匙串中的密码会一起删除。
2. 在 Chrome 的扩展页面移除 Mac Download Manager。
3. 退出并删除 Mac Download Manager，再删除上面提到的 FluxLocal 文件夹。

你下载好的文件不会受影响。因为作者没有你的数据，查看、更正、导出和删除都由你在自己的电脑上完成，不需要向作者申请。

## 政策变更

处理数据的方式有实⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠质变化时，会更新本页，并在新版应用里请你重新确认。

本政策有中文和英文两个版本。内容不一致时以中文版本为准，但当地法律另有规定的除外。
