# Privacy Policy · Mac Download Manager

<!--nav-->

[Terms of Use](TERMS.md) · [Mac Download Manager](README.md)

<sub>**English** · [简体中文](docs/legal/PRIVACY.zh-Hans.md) · [繁體中文](docs/legal/PRIVACY.zh-Hant.md) · [Español](docs/legal/PRIVACY.es.md) · [Français](docs/legal/PRIVACY.fr.md) · [Deutsch](docs/legal/PRIVACY.de.md) · [Italiano](docs/legal/PRIVACY.it.md) · [Português](docs/legal/PRIVACY.pt.md) · [Nederlands](docs/legal/PRIVACY.nl.md) · [Svenska](docs/legal/PRIVACY.sv.md) · [Polski](docs/legal/PRIVACY.pl.md) · [Čeština](docs/legal/PRIVACY.cs.md) · [Magyar](docs/legal/PRIVACY.hu.md) · [Română](docs/legal/PRIVACY.ro.md) · [Ελληνικά](docs/legal/PRIVACY.el.md) · [Русский](docs/legal/PRIVACY.ru.md) · [Українська](docs/legal/PRIVACY.uk.md) · [Türkçe](docs/legal/PRIVACY.tr.md) · [العربية](docs/legal/PRIVACY.ar.md) · [فارسی](docs/legal/PRIVACY.fa.md) · [עברית](docs/legal/PRIVACY.he.md) · [اردو](docs/legal/PRIVACY.ur.md) · [हिन्दी](docs/legal/PRIVACY.hi.md) · [বাংলা](docs/legal/PRIVACY.bn.md) · [தமிழ்](docs/legal/PRIVACY.ta.md) · [ไทย](docs/legal/PRIVACY.th.md) · [Tiếng Việt](docs/legal/PRIVACY.vi.md) · [Bahasa Indonesia](docs/legal/PRIVACY.id.md) · [Bahasa Melayu](docs/legal/PRIVACY.ms.md) · [Filipino](docs/legal/PRIVACY.fil.md) · [日本語](docs/legal/PRIVACY.ja.md) · [한국어](docs/legal/PRIVACY.ko.md)</sub>

<!--/nav-->

Effective⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ date: 2026-12-30

## In short

- The author doesn't receive, collect, sell or share your data.
- There are no accounts, ads or analytics, and the author runs no server.
- Your downloads, history and settings stay on your Mac.
- The app connects only to the sites you download from and the services you choose to use.

This policy covers Mac Download Manager (“the app”) and its browser extension.

## 1. What stays on your Mac

- Downloads, links, source page addresses, settings, unfinished files, subscriptions, plug-ins and the identities of SFTP servers. They stay in the folder Library/Application Support/FluxLocal until you delete them.
- Accounts you save under Options → Site logins. The passwords are in the macOS keychain and are used only for the sites you chose. A user name and password entered for a single download stay in memory only, until you quit the app.
- Archive passwords you save. Only your Mac account can read the file, but it isn't encrypted.
- Statistics: how much finished each day from each site, for up to 400 days. You can clear them on their page.
- Speech for subtitles. It is recognised on your Mac and never uploaded. macOS may download a speech model from Apple.
- Settings backups, saved only where you choose. They list your subscriptions, site rules and folders, so treat them as private.
- The clipboard is read only if you turn on “Watch the clipboard for download links”.
- If you choose a shortcut to run after each download, the finished file is passed to it.

## 2. Browser extension

To find v⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ideos and take over downloads, the extension needs access to the pages you open in Chrome or another browser based on Chromium.

- It reads video addresses, qualities, titles and response types to show the download button.
- It passes the link, file name, size, source page address or content of what you choose to download to the app on your Mac.
- For files that need sign-in, it lets the browser fetch them with your existing session. It doesn't read or store cookies or passwords.
- It stores settings such as the position of the button, and a random number used to resume downloads.

The extension sends none of this to the author, doesn't use it for advertising and doesn't sell it. It follows the Limited Use requirements of the Chrome Web Store User Data Policy. “Copy Diagnostics” only puts the extension version, time, site name and player state on your clipboard, without full links. You decide whether to share it.

## 3. Sites you download from

- The app connects directly to the site that hosts the file or video and to its content servers. They can see your IP address and sometimes the source page address, as they do when you use a browser. They may be in other countries, and their own privacy policies apply.
- If you set a proxy, ordinary file downloads go through it. Videos, the site grabber, file lists, subscriptions, plug-ins, SFTP and BitTorrent don't use it.

## 4. BitTorrent

- **With BitTorrent, other people can see your IP address and what you are downloading.** For a torrent or magnet link, the app connects to its trackers, to people sharing the same content and to the public BitTorrent network (DHT), which it joins through dht.transmissionbt.com.
- Private torrents don't use DHT. Recent DHT addresses are kept in the FluxLocal folder. If you turn on seeding, a finished torrent is uploaded until it reaches the ratio you chose, for up to 24 hours or until you quit. If you never use torrents or magnet links, none of these connections are made.

## 5. Services you choose to use

- Choosing files from a link asks GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain or the server you entered for the file list.
- Removing sponsor segments sends the first four characters of a fingerprint (SHA-256) of the YouTube video ID to sponsor.ajay.app. The app picks out your video on your Mac.
- Subscriptions contact each address you subscribed to once an hour while the app is open.
- If you turn on the public tracker list, it is downloaded from GitHub once a day. Private torrents don't use it.
- If you turn on the version check, the app asks GitHub for the latest version number once a day.
- Plug-ins can contact the sites they declare. The app shows these sites before you add a plug-in.

## 6. Phone, command line and AI assistants

- All of these are off by default. The command line and the aria2 interface work only on this Mac. Your Mac serves the phone page to your local network, not through any other server.
- Phone requests are signed but not encrypted, so others on the same network may see file names and links. The keys are in the FluxLocal folder, and you can revoke all phones at any time.
- An AI assistant you connect can see your download list. Its provider's privacy policy applies to what it does with it.

## 7. Your rights

- Privacy laws give you rights over your personal data, such as seeing, correcting, deleting and moving it, or objecting to its use or sale. Examples are the GDPR in the European Union and the United Kingdom, the CCPA in California, the LGPD in Brazil, the PIPL in China, the APPI in Japan, the PIPA in South Korea and the DPDP Act in India.
- The author holds no data about you and makes no automated decisions about you. You can see, change, copy and delete everything yourself on your Mac, without asking anyone. No data is collected from children either.
- For data held by a site or service you used, contact that site or service. You can also complain to the data protection authority where you live.

## 8. Deleting your data

1. Remove saved accounts under Options → Site logins. Their keychain passwords are deleted with them.
2. Remove the extension on your browser's extensions page.
3. Quit and delete the app, then delete the FluxLocal folder.

Files you⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ downloaded are not affected.

## 9. GitHub and changes

- If you download the app from GitHub or write to the project there, GitHub's privacy policy applies. What you post there is public, so leave out private links and passwords.
- If this policy changes in a way that matters, the new version of the app asks you to read it again. If a translation differs from the English text, the English text applies, unless the law where you live says otherwise.
