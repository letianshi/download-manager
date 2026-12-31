# Development

English | [简体中文](development.zh-CN.md) | [Back to README](../README.md)

## Build from source

You need the Command Line Tools. Homebrew isn't required.

```bash
bash build.sh
```

The first build downloads Python, yt-dlp and the FFmpeg, LAME and aria2 source, checks their SHA-256 and compiles FFmpeg, LAME and aria2. `ARCH=x86_64 bash build.sh` makes the Intel version in `build/intel`. After both builds, `bash dmg.sh` makes the two disk images.

## Tests

You need Node 22 and an ffmpeg with libx264 (`brew install node ffmpeg`), used only to make sample videos.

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
| Source/calc.swift, calm.swift, after.swift, catch.swift | Logic without a window (tested on its own); slowing down, full screen, missing files and groups; actions after a download, renaming and new versions; Click’n’Load, PAC, numbered parts, galleries and PDF |
| Chrome/savepage.js | Saves the open page as one file |
| Source/daily.swift | Sleep, notifications, login item, site rules, hourly speed limit, floating window |
| Source/clips.swift, video.swift | Clips, covers, sponsor segments and live recording |
| Source/control.swift, cli.py, Remote/ | Phone, command line and MCP |
| Source/listing.swift, listing.py | Choosing files from a link, WebDAV, SFTP and plug-ins |
| Source/rules.swift, automation.swift, feeds.py, unlock.py | Automatic retries, naming, subscriptions, archive passwords, duplicates and statistics |
| Source/mac.swift, mactools.swift | Menu bar, drag and drop, watched folder, published checksums, developer signatures and Finder info |
| Source/plus.swift | Video conversion, settings backup, shortcuts and the version check |
| Source/captions.swift, media.swift | Subtitles from speech, subtitle translation, making torrents |
| Source/links.swift, network.swift | Thunder links and copied commands, several networks, limits per site, weekly schedules |
| Source/convert.swift, live.swift, library.swift | Bullet comments, size limit, loudness, song info, lyrics and NFO; waiting for live streams; messages and Spotlight |
| Source/nas.swift, Server/ | Controlling the server for a NAS, and the server itself |
| Source/updates.swift | Updating the app and the video engine |
| Source/gate.swift | Hotspot and VPN rules, connection check |
| Source/collect.swift | Image galleries, moving downloads to another Mac |
| Source/nearby.swift, nearby.py | Exchanging files with nearby devices (LocalSend protocol) |
| Source/dashlive.py | DASH live recording |
| Source/aria.swift | Interface for aria2 scripts |
| Source/intents.swift, share.swift | Shortcuts actions and the Share menu |
| Source/make.swift, more.swift | Pictures, CBZ, PDF, audiobooks, playlist files and upload addresses (tested on their own); their windows, presets, the small window, uploads and saving text |
| Source/formats.swift, watch.swift, shelf.swift, systems.swift | List files, IP ranges and titles (tested on their own); playing while downloading; the WebDAV server for TVs; system files |
| Source/menus.swift | Right-click menus and the General and Browser option pages |
| Chrome/readable.js | Turns a page into Markdown, also used by the app |
| aria2.patch | The one change made to aria2 |
| Source/transfer.py | Segmented downloads |
| Source/bridge.py | Bridge between Chrome and the app |
| Source/engine.py, grabber.py | Streaming engine and site grabber |
| Chrome/ | Browser extension |
| Firefox/make.py | Makes the Firefox extension from the Chrome folder |
| install.sh | Terminal installer |
| Installer/ | Background, layout and install guide for the disk image |
| Locale/ | Translations. Run `python3 Locale/build.py` to rebuild the extension's language files |
| docs/i18n/, docs/legal/ | README, terms and privacy policy in other languages |

Comments in the source code are in Chinese.

## Translations

Edit `Locale/<language>.tsv`: the first column is the Chinese source text, the second is the translation. Keep the first column unchanged.

The English terms and privacy policy are `TERMS.md` and `PRIVACY.md`. Translations are in `docs/legal/`, and the app shows the one for its interface language. When you change what they mean, update every language, the date in each file and `legalVersion` in `Source/legal.swift`. The app then asks for agreement again. `Tests/legal.py` checks that they match.
