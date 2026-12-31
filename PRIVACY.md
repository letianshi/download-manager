# Privacy Policy · Download Manager

<!--nav-->

[Terms of Use](TERMS.md) · [Download Manager](README.md)

<sub>**English** · [简体中文](docs/legal/PRIVACY.zh-Hans.md) · [繁體中文](docs/legal/PRIVACY.zh-Hant.md) · [Español](docs/legal/PRIVACY.es.md) · [Français](docs/legal/PRIVACY.fr.md) · [Deutsch](docs/legal/PRIVACY.de.md) · [Italiano](docs/legal/PRIVACY.it.md) · [Português](docs/legal/PRIVACY.pt.md) · [Nederlands](docs/legal/PRIVACY.nl.md) · [Svenska](docs/legal/PRIVACY.sv.md) · [Polski](docs/legal/PRIVACY.pl.md) · [Čeština](docs/legal/PRIVACY.cs.md) · [Magyar](docs/legal/PRIVACY.hu.md) · [Română](docs/legal/PRIVACY.ro.md) · [Ελληνικά](docs/legal/PRIVACY.el.md) · [Русский](docs/legal/PRIVACY.ru.md) · [Українська](docs/legal/PRIVACY.uk.md) · [Türkçe](docs/legal/PRIVACY.tr.md) · [العربية](docs/legal/PRIVACY.ar.md) · [فارسی](docs/legal/PRIVACY.fa.md) · [עברית](docs/legal/PRIVACY.he.md) · [اردو](docs/legal/PRIVACY.ur.md) · [हिन्दी](docs/legal/PRIVACY.hi.md) · [বাংলা](docs/legal/PRIVACY.bn.md) · [தமிழ்](docs/legal/PRIVACY.ta.md) · [ไทย](docs/legal/PRIVACY.th.md) · [Tiếng Việt](docs/legal/PRIVACY.vi.md) · [Bahasa Indonesia](docs/legal/PRIVACY.id.md) · [Bahasa Melayu](docs/legal/PRIVACY.ms.md) · [Filipino](docs/legal/PRIVACY.fil.md) · [日本語](docs/legal/PRIVACY.ja.md) · [한국어](docs/legal/PRIVACY.ko.md)</sub>

<!--/nav-->

Effective⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ date: 2027-01-15

## In short

- The author doesn't receive, collect, sell or share your data.
- There are no accounts, ads or analytics, and the author runs no server.
- Your downloads, history and settings stay on your Mac.
- The app connects only to the sites you download from and the services you choose to use.

This policy covers Download Manager (“the app”) and its browser extension.

## 1. Who is responsible for your data

- The app works on your Mac, under your control. The author never receives the data it handles and can't see it, change it or hand it over to anyone. If an authority or a company asked for it, there would be nothing to give.
- You decide what is saved, for how long and who gets it. If you use the app only for yourself or your household, data protection law usually places no duties on you. If an organization uses the app, the organization is responsible for the personal data it handles with it.
- Sites and services that you reach through the app are responsible for the data they receive. Section 5 to section 8 say which ones those are.
- This policy doesn't cover versions of the app that other people have changed, plug-ins made by others, or your browser and macOS.

## 2. What stays on your Mac

- Downloads, links, source page addresses, settings, unfinished files, subscriptions, plug-ins and the identities of SFTP servers. They stay in the folder Library/Application Support/FluxLocal until you delete them.
- Purpose: the app needs this list to show your downloads, to continue them after an interruption, to avoid downloading something twice and to run your rules and schedules.
- Technical details of each task, such as which parts have arrived and what the server answered. They may contain the full link. They are deleted when you delete the task.
- Accounts you save under Options → Site logins. The passwords are in the macOS keychain and are used only for the sites you chose. A user name and password entered for a single download stay in memory only, until you quit the app.
- Archive passwords you save. Only your Mac account can read the file, but it isn't encrypted.
- Statistics: how much finished each day from each site, for up to 400 days. You can clear them on their page.
- If you choose to leave no record of a download, the app removes it from its list, statistics and copies of the list when it finishes. The file stays, and the site, your browser or macOS may still have a record.
- Speech for subtitles. It is recognised on your Mac and never uploaded. macOS may download a speech model from Apple.
- Subtitles are translated by macOS on your Mac, and the app uploads nothing. macOS may download languages from Apple.
- If you let Spotlight find your downloads, the app gives macOS their names, locations, sites and notes for search on this Mac. When you turn this off, the app removes them again.
- Settings backups, saved only where you choose. They list your subscriptions, site rules and folders, so treat them as private.
- The app keeps several recent copies of the download list in the FluxLocal folder, so that it can repair a damaged list. They may still name downloads that you have deleted from the list. You can delete all copies under Tasks → Backup and transfer → Restore download list….
- Comments and descriptions you save contain what other people wrote, often with their names. Respect their privacy if you pass these files on.
- A saved live chat comes from the site of the stream and contains what viewers wrote, with their names. Respect their privacy if you pass it on.
- The file for moving downloads to another Mac contains the links and the parts downloaded so far. Give it only to people you trust.
- The clipboard is read only if you turn on “Watch the clipboard for download links”.
- If you choose a shortcut to run after each download, the finished file is passed to it.
- When you convert or cut a file, the app makes temporary files and deletes them afterwards. If the app is interrupted, macOS removes them later.

## 3. What macOS and your browser keep

- macOS keeps a small settings file for the app with its language and the position of its windows. If you turn on notifications, macOS shows the names of finished files in Notification Center. If you let the app open at login, macOS remembers that.
- So that the extension can reach the app, the app puts a small file named local.flux.bridge.json in the settings folder of each supported browser. It contains only where the app is and which extension may use it.
- Your browser keeps its own history and list of downloads, which the app doesn't clear. Your backups, for example with Time Machine, may contain copies of the FluxLocal folder.
- Anyone who can use your Mac account can see your downloads. If several people use the Mac, give each of them an account. FileVault protects the data if the Mac is lost.

## 4. The browser extension

To find v⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ideos and take over downloads, the extension needs access to the pages you open in Chrome or another browser based on Chromium.

- It reads video addresses, qualities, titles and response types to show the download button.
- It passes the link, file name, size, source page address or content of what you choose to download to the app on your Mac.
- For files that need sign-in, it lets the browser fetch them with your existing session. It doesn't read or store cookies or passwords.
- It stores settings such as the position of the button, and a random number used to resume downloads.
- These settings include the names of sites on which you moved or hid the button. They stay in the browser and disappear when you remove the extension. What it notes about open videos is deleted when you close the browser.
- When you save a video while it plays, the extension reads the unencrypted video and sound data that the page receives and passes it to the app. It does so only for the video you chose, and it stops when you stop it or close the page.
- If you choose to save a web page, the extension reads what the page shows at that moment, including content visible only after you sign in, and passes it to the app. It fetches missing pictures and fonts without your sign-in. Check the file before you pass it on.
- If Douyin gives the extension an address that only works in its own player, the extension opens the page of that video in a muted background tab, reads the ordinary address there and closes the tab.
- If you open the extension’s window while the app is running, it shows the names and progress of unfinished downloads. The extension doesn't keep them.

What each permission is for:

- Access to all sites and to web requests: to recognise files and videos on whichever page you open. It looks at addresses and response types, and reads a response or the player's data on the page only to find the video and its qualities.
- Downloads: to pause a browser download, hand it to the app and give it back if the app can't take it.
- Native messaging: to talk to the app on your Mac. This connection doesn't use the network.
- Menus, storage, navigation and alarms: for the entries in the right-click menu, for your settings, to notice when a page changes, and to check once a minute whether an interrupted download can continue.
- Changing request headers: to send the address of the source page to sites that require it. This applies only to requests made by the extension itself.

The exten⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠sion sends none of this to the author, doesn't use it for advertising and doesn't sell it. It follows the Limited Use requirements of the Chrome Web Store User Data Policy. “Copy Diagnostics” only puts the extension version, time, site name and player state on your clipboard, without full links. You decide whether to share it.

The extension doesn't work in private windows unless you allow it in the browser's settings. Even then, it doesn't take over downloads there.

## 5. Sites you download from

- The app connects directly to the site that hosts the file or video and to its content servers. They can see your IP address and sometimes the source page address, as they do when you use a browser. They may be in other countries, and their own privacy policies apply.
- They also see technical details such as the time, the file requested, the number of connections and a short text that names the app or a browser. If you signed in, they can connect the download with your account.
- If you enter several addresses for one file, or a plug-in or list names other servers, the app contacts those servers too.
- If you let the app use several networks for one file, the site sees the IP address of each of them.
- If you set a proxy, ordinary file downloads go through it. Videos, the site grabber, file lists, subscriptions, plug-ins, SFTP and BitTorrent don't use it.
- If you enter the address of an automatic proxy configuration (PAC), the app downloads this script and runs it on your Mac to choose a proxy for each address.
- Some addresses start with http and not https. Data sent to them isn't encrypted, so your network operator can see it.

## 6. BitTorrent

- **With BitTorrent, other people can see your IP address and what you are downloading.** For a torrent or magnet link, the app connects to its trackers, to people sharing the same content and to the public BitTorrent network (DHT), which it joins through dht.transmissionbt.com.
- Private torrents don't use DHT. Recent DHT addresses are kept in the FluxLocal folder. If you turn on seeding, a finished torrent is uploaded until it reaches the ratio you chose, for up to 24 hours or until you quit. If you never use torrents or magnet links, none of these connections are made.
- If you create a torrent and share it right away, others can see your IP address until you quit the app or 24 hours have passed.
- Nobody can take back what others have seen or received this way. The people you exchange data with may be anywhere in the world, and no privacy policy binds them.

## 7. Services you choose to use

- Choosing files from a link asks GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain or the server you entered for the file list.
- Removing sponsor segments sends the first four characters of a fingerprint (SHA-256) of the YouTube video ID to sponsor.ajay.app. The app picks out your video on your Mac.
- Crowd-sourced titles are off until you turn them on. They send the first four characters of a fingerprint (SHA-256) of the YouTube video ID to sponsor.ajay.app and ask YouTube for the original title.
- Subscriptions contact each address you subscribed to once an hour while the app is open.
- If you ask to be told when a file changes, the app checks its site once a day while it is open.
- Looking up lyrics sends the song title and, if known, the artist to lrclib.net. Descriptions, comments and bullet comments come from the site of the video.
- If the app waits for a live stream, it asks the site about once a minute whether the stream has started.
- If you enter an address for messages, the app sends the file name, size, site name and result there whenever a download finishes or fails. The service you chose may keep them.
- If you turn on automatic upload, the app sends finished files to the server you entered. Anyone who runs that server can see them. The password is stored in the macOS Keychain.
- If you look for an old copy of a file, the app sends its address to web.archive.org. This happens only when you ask for it, and addresses that contain a sign-in or a signature are never sent.
- If you turn on the public tracker list, it is downloaded from GitHub once a day. Private torrents don't use it.
- If you turn on the version check, the app asks GitHub for the latest version number once a day.
- When you update the app, it is downloaded from GitHub. The video engine is downloaded from PyPI when you click, or once a day if you turn that on.
- The page for system files asks ipsw.me for iPhone and iPad models and versions, and Apple for macOS versions. The files come from Apple.
- “Check connection” contacts the site of the download. If that fails, it also opens a test page at captive.apple.com to find out whether the problem is in your network. Downloading a gallery contacts its site and the servers that hold the images.
- Plug-ins can contact the sites they declare. The app shows these sites before you add a plug-in.
- Each of these services sees your IP address and the time of the request. The app sends no name, email address or device number with it. If you don't use a feature, its service isn't contacted.

## 8. Phone, command line and AI assistants

- All of these are off by default. The command line and the aria2 interface work only on this Mac. Your Mac serves the phone page to your local network, not through any other server.
- Phone requests are signed but not encrypted, so others on the same network may see file names and links. The keys are in the FluxLocal folder, and you can revoke all phones at any time.
- If you accept Click’n’Load buttons, any web page you open can send links to the app through port 9666 on this Mac. The app only lists them, and nothing downloads until you confirm.
- The phone's browser saves its key so that you don't have to scan the code again. Clear the browser's data for that page to remove it. Use this feature only on networks you trust.
- While the window for nearby devices is open, or if you let the app receive files after you close it, your Mac tells your local network its name and address. Others on that network can see them. Files go straight from device to device, not through a server on the internet.
- Transfers between two apps are encrypted unless the other device has turned that off. The page for browsers isn't encrypted, so use it only on networks you trust.
- If you connect a NAS, the links you send it and the download list are stored there, and the NAS contacts the sites itself. The key stays in the FluxLocal folder until you disconnect the NAS. Requests are signed but not encrypted. The server sends nothing to the author.
- If you turn on the podcast for your phone, your Mac offers the files you added to your local network. Anyone there who has the address can play and copy them, and the connection isn't encrypted. This ends when you turn it off, remove the files, revoke access or quit the app.
- If you let a TV or tablet play your downloads, your Mac offers finished videos and music to your local network. A user name and password are required, but the connection isn't encrypted. Devices can't change or delete anything. This ends when you turn it off or quit the app.
- An AI assistant you connect can see your download list. Its provider's privacy policy applies to what it does with it.

## 9. What the app doesn't do

- It doesn't show ads, build profiles or follow you across sites or apps. It has no advertising ID and uses no cookies of its own. Because nothing is tracked, it doesn't need to react to “Do Not Track” or similar signals.
- It doesn't send crash reports or usage data to the author. macOS may offer to send crash reports to Apple. That is a setting in macOS.
- Your data isn't used to train artificial intelligence.
- It doesn't use your location, contacts, photos, camera or microphone.
- It makes no decisions about you.

## 10. How your data is protected

- The app sends as little as possible, and most connections are off until you use the feature. It checks certificates on encrypted connections and refuses an SFTP server whose identity has changed.
- Plug-ins run separately, without access to your files, settings or sign-ins. Phones and other programs need a key, and they can't delete tasks or change settings. Of your files, they can read only those you added to the podcast for your phone.
- No software is completely secure. Keep macOS, your browser and the app up to date. SECURITY.md in the project explains how to report a security problem privately.
- Because the author holds no data about you, a break-in at the author's could not expose your downloads. If a site you used has a data breach, that site has to inform you.

## 11. Your rights

- Privacy laws give you rights over your personal data, such as seeing, correcting, deleting and moving it, or objecting to its use or sale. Examples are the GDPR in the European Union and the United Kingdom, the CCPA in California, the LGPD in Brazil, the PIPL in China, the APPI in Japan, the PIPA in South Korea and the DPDP Act in India.
- The author holds no data about you and makes no automated decisions about you. You can see, change, copy and delete everything yourself on your Mac, without asking anyone. No data is collected from children either.
- For data held by a site or service you used, contact that site or service. You can also complain to the data protection authority where you live.
- European Union, European Economic Area, Switzerland and United Kingdom: the author doesn't process your personal data through the app, so no legal basis, retention period or transfer to another country applies on the author's side.
- California and other US states: the author doesn't sell your personal information or share it for advertising, and hasn't done so in the past. Nobody is treated worse for using a privacy right.
- Mainland China: the author doesn't handle your personal information and doesn't send it abroad. When you download from a site in another country, your Mac contacts that site directly because you asked it to.
- Other countries: many more have such laws, including Canada, Australia, South Africa, Türkiye, Thailand, Vietnam and Indonesia. The answer is the same everywhere: the author has no data about you.

## 12. Children

The app i⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠sn't aimed at children, and the author collects nothing from anyone, whatever their age. A parent or guardian should decide whether a child may use the app. The sites a child reaches through it may have their own age limits and may collect data.

## 13. Deleting your data

1. Remove saved accounts under Options → Site logins. Their keychain passwords are deleted with them.
2. Remove the extension on your browser's extensions page.
3. Quit and delete the app, then delete the FluxLocal folder.
4. If you want to remove every trace, also delete local.flux.macdownload.plist in Library/Preferences, and local.flux.bridge.json in the NativeMessagingHosts folder of each browser.

Files you downloaded are not affected.

You can a⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠lso delete parts of it at any time: single tasks from the list, subscriptions, site rules, statistics and plug-ins on their pages. Deleting a task doesn't delete it from your backups or from the site.

## 14. GitHub and changes

- If you download the app from GitHub or write to the project there, GitHub's privacy policy applies. What you post there is public, so leave out private links and passwords.
- GitHub shows the author how often each file was downloaded, but not by whom. If you write to the project, the author sees your GitHub name and what you wrote, and uses it only to answer and to improve the app. You can edit or delete your posts on GitHub.
- The pictures and buttons on the project page are loaded through GitHub's own servers.
- If this policy changes in a way that matters, the new version of the app asks you to read it again. If a translation differs from the English text, the English text applies, unless the law where you live says otherwise.
