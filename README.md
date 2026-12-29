# Mac Download Manager

English |⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ [简体中文](README.zh-CN.md)

A multi-threaded download manager for the Mac. It downloads large files in segments, resumes after a lost connection, takes over downloads from Chrome and similar browsers, and saves web videos you have the right to keep.

![Main window](docs/main.png)

## Features

- Dynamic segmented downloads, resume, speed limits, and a connection count for each task
- Expired link? Give the unfinished download a new address, or click the download again in your browser. Mac Download Manager checks that it is the same file and continues where it stopped
- Download one file from several addresses at once. An address that has a different file or stops working is dropped
- BitTorrent: torrent files and magnet links, choose which files to download, limit the upload speed, refuse clients that only take. Optionally keep seeding, use a public tracker list, or fetch the beginning and end first for previewing
- Choose files from a link: GitHub projects and releases, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, and WebDAV and SFTP folders
- Record HLS live streams, download only part of a video, choose the audio language, and add the cover and chapters. Cut clips or remove marked sponsor segments afterwards
- Site rules for connections, speed and folder, a speed limit for certain hours, and a floating window to drop links on
- Control Mac Download Manager from your phone, the command line or an AI assistant. All of this is off until you turn it on
- Plug-ins for more sites. See [how to write one](docs/plugins.md)
- Keeps the Mac awake while downloading, sends notifications, and can open at login
- Resumes by itself after the network drops or the Mac sleeps
- Subscriptions: new items from podcasts, RSS, video channels and playlists download automatically
- Names new downloads and sorts them into folders by your own pattern, and remembers the video quality and format you chose
- Extracts password-protected ZIP files with passwords you saved
- Add downloads from the Share menu, the Services menu or Shortcuts, and press Space to preview a finished file
- Accepts downloads from scripts and extensions made for aria2 (off by default)
- Generates subtitles on your Mac, finds duplicate files and shows download statistics
- Converts finished videos: compress to HEVC or 720p, make a GIF, or add subtitle files to the video
- Numbered links such as `photo[001-100].jpg`, and Metalink files with several addresses and a checksum
- Backs up and restores settings, and can run one of your shortcuts after each download
- Queues, scheduler, categories, batch downloads and a site grabber
- Light and dark appearance, and download progress on the Dock icon
- Right-click a page to download all its images and videos
- Takes over Chrome downloads and uses your existing browser session for attachments. The extension doesn't read cookies
- Choose the video quality on the page's player. If a page only offers segments, Mac Download Manager can save the video while it plays
- Verifies MD5 and SHA checksums, extracts archives, and saves a video's sound as M4A or MP3
- Imports playlists and downloads subtitles from sites that allow it without signing in
- Checks the file version before resuming, so parts of different versions are never joined

Mac Downl⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠oad Manager doesn't break DRM or get around payment, sign-in or human verification.

## Languages

You choose a language the first time you open Mac Download Manager. English is the default, and there are 32 languages. The browser extension follows the browser's own language.

English, ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠简体中文, 繁體中文, Español, Français, Deutsch, Italiano, Português, Nederlands, Svenska, Polski, Čeština, Magyar, Română, Ελληνικά, Русский, Українська, Türkçe, العربية, فارسی, עברית, اردو, हिन्दी, বাংলা, தமிழ், ไทย, Tiếng Việt, Bahasa Indonesia, Bahasa Melayu, Filipino, 日本語, 한국어

- Chrome has no Urdu, so the extension shows English instead.
- To change the language later, choose View → 🌐 Choose a language…, then reopen Mac Download Manager. You can also change it in System Settings → General → Language & Region → Applications.
- Translations have not been proofread by native speakers. Corrections are welcome: open an issue or edit `Locale/<language>.tsv`.
- The terms of use and privacy policy are in English and Chinese only.

## Install

Mac Download Manager needs a Mac with Apple silicon (M1 or later) and macOS 14 or later.

1. Download the dmg from [Releases](https://github.com/letianshi/mac-download-manager/releases), open it and drag Mac Download Manager to Applications. The window has hints in 32 languages, and the Install Guide next to it lists every step in yours.
2. The first time you open Mac Download Manager, macOS says it can't verify the developer, because Mac Download Manager has no Apple developer certificate. Click Done, go to System Settings → Privacy & Security, scroll down to Mac Download Manager and click Open Anyway. You only do this once.
3. Choose your language, then read and accept the terms of use and privacy policy.
4. Follow the Connect a Browser steps in Mac Download Manager: turn on Developer mode in Chrome and drag the Mac Download Manager Extension folder onto the extensions page. Leave Developer mode on. You can open these steps again from the Help menu. Microsoft Edge, Brave, Vivaldi, Opera, Arc and Chromium use the same extension: choose the browser in this window. These browsers have not been fully tested yet.

**Or install from Terminal.** Paste this line and press Return:

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

It downlo⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ads the latest version, checks its SHA-256 and installs it to Applications. It needs no administrator password and doesn't change system settings. You usually won't see the message in step 2, which also means macOS skips its check for apps downloaded from the internet, so you may want to read [install.sh](install.sh) first. To update, quit Mac Download Manager and run the same line again.

To update from the dmg, quit Mac Download Manager and replace the old copy in Applications. The extension updates with it, and your downloads list is kept.

## Command line, AI assistants and phone

Turn thes⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠e on under Downloads → Phone and command line. They can view, add, pause and resume downloads. They can't delete anything, read your files or change settings.

```bash
"/Applications/Mac Download Manager.app/Contents/Resources/mdm" add https://example.org/file.zip
```

Run it with `help` to see `list`, `pause`, `resume` and `wait`. To connect Claude Code, or another assistant that supports MCP over stdio, use:

```bash
claude mcp add mdm -- "/Applications/Mac Download Manager.app/Contents/Resources/mdm" mcp
```

Scripts a⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠nd extensions made for aria2 can use `http://127.0.0.1:6800/jsonrpc` with the secret token shown on the same page. They can add, view, pause and resume downloads. Mac Download Manager ignores the folder and cookies they send, and refuses to delete anything or change settings.

For a phone, scan the QR code while both devices are on the same Wi-Fi. Every request is signed with a key that is never sent over the network, but the connection isn't encrypted, so others on that network may see file names and links.

## Common questions

- **No download button on a page:** play the video, then reload the page and try again. If it still doesn't appear, click Mac Download Manager in the Chrome toolbar to check the connection, and make sure Developer mode is still on.
- **A site doesn't work:** sites change often, so not every site will work. DRM-protected media, such as Netflix and Spotify, is not supported.
- **BitTorrent is slow or stuck:** it depends on other people sharing the file. If macOS asks whether Mac Download Manager or aria2c may accept incoming connections, allowing it usually helps. Mac Download Manager uploads while it downloads, stops when the download finishes unless you turned on seeding, and doesn't use your proxy for BitTorrent.
- **Check for a new version:** choose Help → About Mac Download Manager → Check for new versions. You can also turn on a daily check in the options. It's off by default, and only shows a hint; it never downloads or installs anything.
- **Watching a torrent while it downloads:** Mac Download Manager can fetch the beginning and end first, but it can't download strictly in order, so a preview may stop at a gap.
- **Live streams:** recording starts from the moment you add it. Choose Stop recording and save when you have enough. DASH live streams aren't supported yet.
- **Generated subtitles:** they need macOS 26 or later and use the speech recognition built into macOS. The result may contain mistakes. The first time you use a language, macOS downloads its speech model from Apple.
- **Subscriptions:** Mac Download Manager checks every hour while it is open, and only finds content that can be reached without signing in.
- **Converting videos:** the original is always kept. If a compressed copy isn't smaller, Mac Download Manager discards the copy. HDR may look different in a GIF.
- **Settings backup:** it contains your settings, categories, site rules and subscriptions, but no passwords, site logins or downloads. Options that run programs or let others control Mac Download Manager are left out, so set those again on the new Mac.
- **Archive passwords:** only ZIP is supported. Encrypted 7z and RAR files are not.
- **Mac Download Manager is missing from the Share menu:** open Mac Download Manager once, then turn it on in System Settings → General → Login Items & Extensions → Sharing.
- **Refusing clients that only take:** Mac Download Manager recognises them by the name they report, so a client that hides its name still connects.
- **Sponsor segments:** the times come from [SponsorBlock](https://sponsor.ajay.app/) and only cover YouTube videos that someone has marked.
- **SFTP:** Mac Download Manager uses your SSH keys, or the user name and password you enter. If a server's identity changes, Mac Download Manager refuses to connect.
- **A new address starts from zero:** the download can only continue when the server supports resuming. It also starts over when you use a proxy or a site login.
- **Several addresses:** they are compared by size and by samples of the contents, not byte by byte. For full certainty, compare the finished file with a published checksum.
- **Uninstall:** remove Mac Download Manager on Chrome's extensions page, quit Mac Download Manager and delete it from Applications. To remove the downloads list and settings too, delete the Library/Application Support/FluxLocal folder.
- **Verify a download:** run `shasum -a 256` followed by the path to the dmg, and compare the result with SHA256SUMS.txt in Releases.

## Build from source

You need ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠the Command Line Tools. Homebrew isn't required.

```bash
bash build.sh
```

The first build downloads Python, yt-dlp and the FFmpeg, LAME and aria2 source, checks their SHA-256 and compiles them. Run `bash dmg.sh` to make the disk image.

## Tests

You need ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠Node 22 and an ffmpeg with libx264 (`brew install node ffmpeg`), used only to make sample videos.

```bash
bash test.sh
```

## Layout

| Location | Contents |
| --- | --- |
| Source/main.swift | App and interface |
| Source/connect.swift | Bridge registration and Chrome setup |
| Source/language.swift | Languages and the language picker |
| Source/legal.swift | Terms and privacy windows |
| Source/tools.swift, extras.swift | Checksums, archives, audio, subtitles and playlists |
| Source/sources.swift | New addresses and several addresses for one file |
| Source/theme.swift | Light and dark colours, Dock progress |
| Source/torrent.swift, bittorrent.swift | Torrent files, magnet links and the aria2 process |
| Source/daily.swift | Sleep, notifications, login item, site rules, hourly speed limit, floating window |
| Source/clips.swift, video.swift | Clips, covers, sponsor segments and live recording |
| Source/control.swift, cli.py, Remote/ | Phone, command line and MCP |
| Source/listing.swift, listing.py | Choosing files from a link, WebDAV, SFTP and plug-ins |
| Source/rules.swift, automation.swift, feeds.py, unlock.py | Automatic retries, naming, subscriptions, archive passwords, duplicates and statistics |
| Source/plus.swift | Video conversion, settings backup, shortcuts and the version check |
| Source/captions.swift | Subtitles from speech |
| Source/aria.swift | Interface for aria2 scripts |
| Source/intents.swift, share.swift | Shortcuts actions and the Share menu |
| aria2.patch | The one change made to aria2 |
| Source/transfer.py | Segmented downloads |
| Source/bridge.py | Bridge between Chrome and the app |
| Source/engine.py, grabber.py | Streaming engine and site grabber |
| Chrome/ | Browser extension |
| install.sh | Terminal installer |
| Installer/ | Background, layout and install guide for the disk image |
| Locale/ | Translations. Run `python3 Locale/build.py` to rebuild the extension's language files |

Comments in the source code are in Chinese.

## License

Copyright⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ © 2026 lts. Licensed under [PolyForm Noncommercial 1.0.0](LICENSE). You may study, use, change and share it for noncommercial purposes. **Commercial use is not allowed**, including selling it, charging for access or putting it in a paid product. Keep the Required Notice from LICENSE when you share it.

Because commercial use is restricted, this is source-available software, not open source as the OSI defines it. See [THIRD_PARTY.md](THIRD_PARTY.md) for third-party components.

## Before you use it

Read the ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠[terms of use](TERMS.md) and [privacy policy](PRIVACY.md). The author of Mac Download Manager doesn't collect any of your data.

Only download content you own or are allowed to download, and follow local law and each site's terms. The software is provided as is, without warranty. This project is not affiliated with any site or software mentioned here, or with Apple Inc. Mac is a trademark of Apple Inc.
