# Common questions

English | [简体中文](faq.zh-CN.md) | [Back to README](../README.md)

## Browser and sites

### No download button on a page

Play the video, then reload the page and try again. If it still doesn't appear, click Download Manager in the Chrome toolbar to check the connection, and make sure Developer mode is still on.

### A site doesn't work

Sites change often, so not every site will work. DRM-protected media, such as Netflix and Spotify, is not supported.

### The extension is gone from Firefox

Firefox keeps an extension only if Mozilla has signed it, and this one isn't signed. Each time you reopen Firefox, choose Download Manager → Connect a Browser → Firefox and repeat the steps. Downloads that Download Manager already has aren't affected.

## Downloads

### A new address starts from zero

The download can only continue when the server supports resuming. It also starts over when you use a proxy or a site login.

### Several addresses

They are compared by size and by samples of the contents, not byte by byte. For full certainty, compare the finished file with a published checksum.

### Archive passwords

Only ZIP is supported. Encrypted 7z and RAR files are not.

### SFTP

Download Manager uses your SSH keys, or the user name and password you enter. If a server's identity changes, Download Manager refuses to connect.

### Subscriptions

Download Manager checks every hour while it is open, and only finds content that can be reached without signing in.

### Verify a download

Run `shasum -a 256` followed by the path to the dmg, and compare the result with SHA256SUMS.txt in Releases.

### Checksums and developer signatures

Right-click a finished file. **Check against the site's checksum** looks for a checksum file next to the download, such as `SHA256SUMS`. A match means that the file arrived as the site published it, not that it is safe.

For DMG, PKG and app files, **Check developer signature** shows who signed the file and whether Apple has checked it. A signature doesn't guarantee that an app is harmless either.

## Video

### Live streams

Recording starts from the moment you add it. Choose Stop recording and save when you have enough. DASH live streams aren't supported yet.

### Generated subtitles

They need macOS 26 or later and use the speech recognition built into macOS. The result may contain mistakes. The first time you use a language, macOS downloads its speech model from Apple.

### Converting videos

The original is always kept. If a compressed copy isn't smaller, Download Manager discards the copy. HDR may look different in a GIF.

### Sponsor segments

The times come from [SponsorBlock](https://sponsor.ajay.app/) and only cover YouTube videos that someone has marked.

## BitTorrent

### BitTorrent is slow or stuck

It depends on other people sharing the file. If macOS asks whether Download Manager or aria2c may accept incoming connections, allowing it usually helps. Download Manager uploads while it downloads, stops when the download finishes unless you turned on seeding, and doesn't use your proxy for BitTorrent.

### Watching a torrent while it downloads

Download Manager can fetch the beginning and end first, but it can't download strictly in order, so a preview may stop at a gap.

### Refusing clients that only take

Download Manager recognises them by the name they report, so a client that hides its name still connects.

## The app

### Check for a new version

Choose Help → About Download Manager → Check for new versions. You can also turn on a daily check in the options. It's off by default, and only shows a hint; it never downloads or installs anything.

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
