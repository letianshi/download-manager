# Common questions

English | [简体中文](faq.zh-CN.md) | [Back to README](../README.md)

For a message shown next to a download, see [Error messages and what to do](errors.md).

## Browser and sites

### No download button on a page

Play the video, then reload the page and try again. If it still doesn't appear, click Download Manager in the Chrome toolbar to check the connection, and make sure Developer mode is still on.

### A site doesn't work

Sites change often, so not every site will work. DRM-protected media, such as Netflix and Spotify, is not supported.

### The extension is gone from Firefox

Firefox keeps an extension only if Mozilla has signed it, and this one isn't signed. Each time you reopen Firefox, choose Downloads → Connect a Browser → Firefox and repeat the steps. Downloads that Download Manager already has aren't affected.

### Saving a web page

Right-click an empty part of the page, or click the Download Manager icon, and choose “Save this page” or “Save as PDF”. Download Manager saves the page as you see it: styles, pictures and fonts are put into one HTML file that opens without a connection.

Scripts, videos and embedded pages from other sites aren't included, so menus and buttons may not work. Pages that load more content while you scroll need to be scrolled to the end first. The file can be up to 80 MB. The page may contain things only you can see, so check it before you share it.

## Downloads

### A new address starts from zero

The download can only continue when the server supports resuming. It also starts over when you use a proxy or a site login.

### Several addresses

They are compared by size and by samples of the contents, not byte by byte. For full certainty, compare the finished file with a published checksum.

### The download list and its backups

Download Manager keeps copies of the list in `Library/Application Support/FluxLocal/Backups`: the six latest and the last one of each of the past seven days. If the list is damaged, it uses the newest good copy and tells you. Tasks → Backup and transfer → Restore download list adds back downloads that are missing. The copies can still name downloads that you have deleted; you can delete all copies in the same window.

### Full disks and unplugged drives

The download waits and continues by itself when there is space again or the drive is back. A drive is recognised by its name.

### The link has expired

Right-click the download, choose “Open the source page to get a new link”, then click the download on that page again. Download Manager uses the new address for the same download and keeps the parts it already has. If the content changed, it starts over.

### Downloads that leave no record

Check “Leave no record when finished” when you add a download. When it finishes, it disappears from the list, the statistics and the copies of the list. The file stays. A download that is unfinished or failed stays in the list. Records kept by the site, your browser or macOS aren't affected.

### Moving from another download manager

Choose Tasks → Import links from text. It opens plain text and `.ef2` lists. Links, file names and source pages come over, but not passwords or sign-ins.

### Tags

A tag can have its own folder. It applies to downloads that haven't started; what is already saved stays where it is.

### Shortcuts for every app

Set them under View → Shortcuts. They are empty at first. Download Manager must be open. It reads the clipboard only when you press one.

### Slow mode

One download runs at a time, at 1 MB/s at most. BitTorrent, video and live recording may not keep to that speed exactly.

### Slowing down for other apps

Turn this on under Options → Connection. Download Manager measures what arrives on Wi‑Fi and Ethernet and subtracts its own downloads. If other apps on this Mac use a noticeable share for a few seconds, Download Manager drops to about 15% of its speed, but not below 256 KB/s. It speeds up again when they stop. It can't see other devices in your home. Live recordings aren't slowed down.

### Groups

Right-click one or more downloads and choose Groups. A group appears in the sidebar, where you can pause or resume all of it at once.

### Moved or deleted files

When Download Manager is in front, it checks whether finished files are still in place. A missing file is marked in the list. If you put it back, the mark goes away. You can also point Download Manager to its new place or download it again. Files on a drive that isn't connected aren't marked.

### A newer version of a file

Right-click a finished download and choose “Tell me when the file changes”. Download Manager asks the site once a day while it is open and compares the size, date and version tag. Some servers send none of these, and then a change can't be noticed. Nothing is downloaded until you ask for it, and the file you have stays as it is.

### Actions by category

Under Downloads → Automation → Actions by category, choose what happens to finished files of each category: unpack, add to the Music app, open, show in Finder, or run a shortcut.

The Music app adds a copy to its library. Download Manager needs you to have opened Music once. It takes MP3, M4A, AIFF and WAV.

### Damaged archives

Finished ZIP files are checked. If one is damaged, Download Manager tells you to download it again. You can turn this off in Options.

### Automatic proxy configuration (PAC)

Enter its address under Options → Proxy. It is used only when no fixed proxy is set, and only for ordinary downloads. The settings from macOS can be loaded with one click. If the file can't be read, downloads connect directly.

### Click’n’Load

Some sites have a button that sends many links at once to a download manager. Turn it on under Downloads → Phone and other devices → Phone and command line. Download Manager then listens on port 9666, only on this Mac. The links are shown first and nothing downloads until you confirm. JDownloader uses the same port, so only one of them can run. Chrome may ask whether the site may reach apps on your device.

### Whole web and FTP folders

Paste the address under “Choose files from a link”. Web folders work only if the server shows a plain list of files (“Index of”). FTP isn't encrypted, and neither are the user name and password you enter for it.

### Archive passwords

Only ZIP is supported. Encrypted 7z and RAR files are not.

### SFTP

Download Manager uses your SSH keys, or the user name and password you enter. If a server's identity changes, Download Manager refuses to connect.

### Watching on a TV or tablet

Turn it on under Downloads → Phone and other devices → Watch on TV and tablet. Then add a WebDAV server in a player on your TV, tablet or phone, with the address, user name and password shown there. It offers only the finished videos and music in your list, to play and not to change or delete. Your Mac must be awake with Download Manager open. The connection isn't encrypted, so use it only on networks you trust. It hasn't been tried on a real TV or with VLC, Infuse or Kodi yet.

### macOS installers and iPhone system files

Choose Tasks → Download system files. macOS installers come from Apple's servers. Open the file afterwards and the installer goes to Applications. Models and versions for iPhone and iPad come from ipsw.me, the files come from Apple, and the checksum is verified. Versions that Apple no longer allows are marked and can't be installed.

### Checking why a site can't be reached

Right-click the download and choose Check connection. It tests your network, the site's address, the connection and the answer one after another, and says what you can do.

### Only one file from a big ZIP

Paste the address of the ZIP under “Choose files from a link”. The server must be able to send parts of a file. Download Manager checks each file against the checksum stored in the ZIP. ZIP files with a password have to be downloaded whole.

### Several networks at once

Turn it on under Options → Connection. Both networks must be connected at the same time, for example Wi-Fi and a phone on a cable. It helps when one connection is the limit, not when the site itself is slow. Some sites tie a link to one IP address and refuse the second network; Download Manager then carries on with the first.

### Phone hotspot and VPN

Both options are under Options → Connection and are off at first. “Download only through a VPN” covers Download Manager's own downloads, not the browser and not DNS lookups. Live recording and partial video downloads don't work while it is on.

### Moving downloads to another Mac

Pause them, choose Tasks → Backup and transfer → Move downloads to another Mac, copy the file over and open it there. Downloads that came from the browser can't be moved, because they depend on its sign-in.

### Image galleries

Only pictures that anyone can see without signing in can be downloaded, up to 3,000 at a time. The sites are recognised by [gallery-dl](https://github.com/mikf/gallery-dl).

### Files from and to nearby devices

Both devices must be on the same network. If nothing appears, check that macOS allows Download Manager under System Settings → Privacy & Security → Local Network, and that the network lets devices see each other; guest networks often don't. You can use a browser instead of an app on the other device.

### Subscriptions

Download Manager checks every hour while it is open, and only finds content that can be reached without signing in.

If you keep only the latest episodes, older finished ones move to the Trash. This affects only files that came from that subscription and are still in the list.

### Podcast for your phone

Turn it on under Downloads → Phone and other devices → Podcast for phone and scan the code. Nothing is shared until you add files. The Mac must be awake and Download Manager open. Podcast apps that fetch feeds through their own servers can't reach your Mac, and we haven't tested which apps work; the page opened by the code plays files in any browser. Anyone on your network who has the address can play the files.

### Verify a download

Run `shasum -a 256` followed by the path to the dmg, and compare the result with SHA256SUMS.txt in Releases.

### Checksums and developer signatures

Right-click a finished file. **Check against the site's checksum** looks for a checksum file next to the download, such as `SHA256SUMS`. A match means that the file arrived as the site published it, not that it is safe.

For DMG, PKG and app files, **Check developer signature** shows who signed the file and whether Apple has checked it. A signature doesn't guarantee that an app is harmless either.

### Uploading to your own server

Under Downloads → Automation → Automatic upload, enter a WebDAV address (`https://…`) or an SFTP address (`sftp://host/folder`). Click Test first: it sends one small text file. Files on your Mac are kept, and nothing on the server is overwritten. If a file with the same name exists there, the new one gets a number. If the server can't be reached, Download Manager tries again a few times. `http` addresses work only on your home network, because the connection isn't encrypted.

### Looking for an old copy

If a link is dead, right-click the download and choose Look for an old copy in the Internet Archive. Download Manager asks web.archive.org once and shows the date of the copy before downloading it. Private links with a sign-in or signature are not sent. The Archive has only part of the web, and is sometimes busy.

### Saving several tabs

Select tabs with ⌘ or Shift, open the extension's window and choose Save several tabs. Each tab becomes one HTML file, and all of them go into one group. Tabs that the browser has put to sleep need to be opened first. Private windows are left out.

### Pausing on battery

Under Options → Connection, choose whether downloads pause on battery, or only when the charge is low. They continue when you connect power.

## Video

### Telegram videos

Open [web.telegram.org](https://web.telegram.org), play the video, and click the button on the player. The video goes through that page, so keep it open until the download finishes. If you close it, the download has to start again.

If a channel, group or person has turned off saving, Download Manager doesn't download the video. Download Manager can't see videos in the Telegram app; open the same chat in your browser instead.

### Playing while downloading

Right-click a video or song that is downloading and choose “Play while downloading”, or click it in the progress window. When you jump ahead, Download Manager downloads that part first. It works with formats macOS can play, such as MP4, MOV, M4A and MP3, if the file is larger than 4 MB and the server supports partial downloads. It pauses when your connection is slower than the video.

### Pasting the address of a video page

Just paste it. Download Manager knows the common video sites and looks for a video on other pages too. The file is named after the video's title. A name you typed yourself stays.

### Recording a live stream from the beginning

Check “Record from the beginning” under Live recording when you add the stream. It works only if the site keeps the earlier part. Otherwise recording starts now. It hasn't been tried with a real YouTube stream yet.

### Reading an article aloud

Save the text of a web page first. Then right-click the file and choose “Read aloud to an audio file”. It uses the voices built into macOS and works on your Mac. TXT, Markdown and HTML files can be read.

### Joining numbered parts

Some videos are split into files such as `part001.ts`, `part002.ts`. Under File → Tools → Join numbered parts, write the number as `[001-120]`. Download Manager downloads the parts and joins them into one MP4 without re-encoding. If you don't know how many there are, use a higher number; Download Manager stops at the end. Parts with the ending `.m4s` also need the address of their opening file. Protected parts can't be joined.

### Live streams

Recording starts from the moment you add it. Choose Stop recording and save when you have enough. HLS and DASH live streams work. For DASH, some sites offer only the last few seconds, so recording may start a little later than what you see.

### Limits for a live recording

In the download window, open Live recording. You can stop after a set time, keep only the last part, or split the recording into several files. Splitting happens after recording, and the files go into one folder.

### Several languages in one video

Enter languages such as `en, zh` next to Audio languages or Subtitle languages, or `all`. This works only if the site offers separate tracks.

### Videos on Douyin's Recommended page

Douyin gives this page addresses that only its own player can use. Download Manager then opens the video's own page for a moment in a muted background tab, reads the ordinary address there and closes the tab. If Douyin asks for a verification on that page, open the video from its own page yourself, or use Save while playing.

### When a stream breaks off

If nothing new arrives for five minutes, Download Manager saves what it has recorded and marks the download as finished.

### Live chat

Right-click a finished recording, or choose under Options → When done to save the chat every time. It works for YouTube and Twitch, and is saved as text and as subtitles. It can take a while after the stream until the site offers the chat.

### Subtitle tools and editing

Right-click a finished video. Changing the timing or format of subtitles is quick. Burning them in, cropping, rotating and removing pauses encode the video again. The original is always kept. HDR videos can't be processed this way, because their colors would change.

### Streams that haven't started

Choose Tasks → Record a future live stream and paste the address of the channel or stream. Download Manager asks the site about once a minute and starts when it goes live, so keep the Mac awake and Download Manager open. Some sites, YouTube in particular, may ask for a sign-in and not say whether the stream is live.

### Fitting a video into a size

Right-click a finished video and enter the largest size. Long videos need a lower resolution, and very small sizes aren't possible. The original is kept.

### Lyrics, comments and media library info

Right-click a finished file, or choose under Options → When done what to save every time. Lyrics are looked up by title and artist, so give the song the right ones first with Edit song info. The NFO file is meant for Jellyfin, Kodi and similar programs, but hasn't been tested in them.

### Generated subtitles

They need macOS 26 or later and use the speech recognition built into macOS. The result may contain mistakes. The first time you use a language, macOS downloads its speech model from Apple.

### Converting videos

The original is always kept. If a compressed copy isn't smaller, Download Manager discards the copy. HDR may look different in a GIF.

### Translated subtitles

They need macOS 15 or later. macOS translates on your Mac and asks before it downloads a language from Apple. The translation is saved as a new file next to the video.

### Splitting by chapter

The video must contain chapters. It is cut without re-encoding, so a part may begin a moment early, at the nearest key frame.

### Sponsor segments

The times come from [SponsorBlock](https://sponsor.ajay.app/) and only cover YouTube videos that someone has marked.

### Replacing clickbait titles

Turn it on under Options → When done. YouTube videos then use titles chosen by viewers ([DeArrow](https://dearrow.ajay.app/)). A video without votes keeps its own title.

### Reducing camera shake

Check it in the Edit window. The video is encoded again and its edges are cropped slightly. The original stays.

## BitTorrent

### BitTorrent is slow or stuck

It depends on other people sharing the file. If macOS asks whether Download Manager or aria2c may accept incoming connections, allowing it usually helps. Download Manager uploads while it downloads, stops when the download finishes unless you turned on seeding, and doesn't use your proxy for BitTorrent.

### Watching a torrent while it downloads

Download Manager can fetch the beginning and end first, but it can't download strictly in order, so a preview may stop at a gap.

### Refusing clients that only take

Download Manager recognises them by the name they report, so a client that hides its name still connects.

### Blocking addresses, or adding peers yourself

Choose Options → Connection → Blocked IP addresses and enter one address or range per line, or load a common blocklist file. It applies to torrents you start afterwards. To connect to a certain address, right-click the torrent and choose Link and network → Add peers by hand.

## The app

### Updating

Choose Help → Updates. The app downloads the new version from GitHub, compares its SHA-256, replaces itself and opens again. The old version is kept until the new one is in place. A daily check is off by default and only shows a hint.

If videos stop working after a site changes, update the video engine there first. It comes from PyPI, and the engine you have stays in use if the new one doesn't pass its test.

### Download Manager is missing from the Share menu

Open Download Manager once, then turn it on in System Settings → General → Login Items & Extensions → Sharing.

### Settings backup

It contains your settings, categories, site rules and subscriptions, but no passwords, site logins or downloads. Options that run programs or let others control Download Manager are left out, so set those again on the new Mac.

### Uninstall

1. If you saved site logins, delete them first under Options → Site logins. That removes their passwords from the keychain.
2. Remove Download Manager on your browser's extensions page.
3. Quit Download Manager and delete it from Applications.
4. To remove the downloads list and settings too, delete the folder `Library/Application Support/FluxLocal` in your home folder.
5. To remove every trace, also delete `local.flux.macdownload.plist` in `Library/Preferences` and `local.flux.bridge.json` in the `NativeMessagingHosts` folder of each browser. For Chrome, that folder is in `Library/Application Support/Google/Chrome`; for Firefox, in `Library/Application Support/Mozilla`.

The files you downloaded stay where they are.
