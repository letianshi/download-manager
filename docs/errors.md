# Error messages and what to do

English | [简体中文](errors.zh-CN.md) | [Back to README](../README.md)

Look up the text that Download Manager shows next to the download. If it isn't here, right-click the download and choose **Check connection**. It tests each step to the site and tells you where it fails.

What has already arrived is kept in almost every case, so try **Resume** before you start again.

## The site refuses

| Message or code | What it means | What to do |
| --- | --- | --- |
| **403**, “Access denied. Check the authorization.” | The site knows the file but won't give it to you. Often the link has expired, or it only works in the browser where you signed in | Go back to the page and click the download there, so that the extension passes it on. If you copied the link, copy a new one |
| **401** | The site wants a user name and password | Add them under Options → Site logins, or start the download in the browser |
| “Your sign-in expired. Sign in again in Chrome, then continue from the Download Manager extension.” | The file came through your browser session, and that session has ended | Sign in on the site, then click Download Manager in the browser toolbar and continue |
| **429**, “The site is limiting requests. Resume later.” | Too many requests in a short time | Wait a few minutes, then resume with fewer connections. You can set a limit for one site under Options |
| “The site asks for sign-in or verification. No downloadable quality was found.” | The site wants to know whether you are a person, or shows the video only to members | Play the video in your browser and use the button on the player. Download Manager doesn't get around such checks |
| “The site asks for a sign-in or verification. Play the video in your browser, then download it with the extension.” | The site doesn't give the video to a program that isn't signed in | Play it in the browser, then click the download button on the video |

## The link no longer works

| Message or code | What it means | What to do |
| --- | --- | --- |
| **404** or **410**, “This link no longer works. Get a new one from the original page.” | The file was moved or deleted, or the link was only valid for a short time | Open the page again. If you had already downloaded a part, right-click the download, choose Properties and paste the new address. It continues from the same point if the file is the same |
| “The server returned a web page instead of the file. The link may have expired or need sign-in.” | Instead of the file, a sign-in or error page arrived | Open the link in your browser to see that page, and download from there |
| “The video link expired or was refused by the site. Go back to the page and click download again.” | Video addresses are often valid for only a few hours | Reload the page, play the video and choose the quality again |
| “This video has been deleted or is private” | It is gone from the site, or its author made it private | Check in the browser whether you can still watch it |
| “The site no longer offers this quality. Please choose again.” | The quality you chose has been taken down | Go back to the page and choose another |
| “The file at this address does not match what was already downloaded. Your progress was kept.” | The new address leads to a different file or version | Find the address of the same file, or start again with the new one |
| “The new address does not support resuming. Your progress was kept.” | This server can only send the whole file | Use another address, or start again |

## The connection fails

| Message or code | What it means | What to do |
| --- | --- | --- |
| **500**, **502**, **503** or **504**, “The server is busy. Resume later.” | The problem is on the site's side | Wait and resume. Download Manager also tries again by itself |
| “Transfer interrupted. Downloaded parts are kept. Try again.” | The connection broke off | Resume. If it keeps happening, use fewer connections or another network |
| “This site can’t be found. The address may be wrong or the site closed. You can also try another DNS server.” | The name in the address leads nowhere | Check the address for typing errors and open it in your browser |
| “Can’t reach the proxy server. Check its address or turn the proxy off.” | The proxy you entered doesn't answer | Check Options → Connection. If you don't know what a proxy is, leave the field empty |
| “The site’s security certificate isn’t valid.” | The encrypted connection can't be checked | Check the date and time of your Mac first. Networks at work or school and antivirus software can also cause it. If it's only this one site, better leave it |
| The download is slow | The site limits the speed, or your connection is the limit | Compare with another site. See [How fast is it?](../README.md#speed) |

## The disk

| Message | What it means | What to do |
| --- | --- | --- |
| “Not enough disk space, {} short” | The file won't fit | Free up some space. The download continues by itself |
| “Drive “{}” isn’t connected. The download continues when it’s back.” | The folder is on a drive that was unplugged | Plug it in again |
| “Can’t write here. Check the folder’s permissions.” | macOS doesn't let Download Manager save there | Choose another folder, or allow access in System Settings → Privacy & Security → Files and Folders |
| “The file doesn't match. Download it again.” | The checksum is different, so the file is damaged or a different version | Download it again. If it still differs, don't open it and ask the publisher |

## Files

| Message | What it means | What to do |
| --- | --- | --- |
| “The archive is damaged. Download it again.” | The ZIP is incomplete or was changed on the way | Right-click it and download it again. If it happens again, the file on the site is damaged |
| “The file has been moved or deleted” | The finished file isn't where Download Manager saved it | Put it back, or right-click it and show Download Manager where it is |
| “A newer version is available on the website” | You asked to be told, and the file on the site has changed | Right-click it to download the new version. The old file stays |

## Video and sound

| Message | What it means | What to do |
| --- | --- | --- |
| “This media is protected and cannot be downloaded.” | The video uses copy protection (DRM), like Netflix or Spotify | There is no way to do this with Download Manager |
| “Could not merge the video. Check the link, your access or the media format.” | Picture or sound couldn't be fetched or joined | Reload the page and try another quality. If all of them fail, update the video engine under Help → Updates |
| “No video was found on this page” | The page has no video, or its layout isn't recognized | Play it in the browser and download it with the extension |
| “This video isn't available in your region” | The site only shows it in some countries or regions | There is no way to do this in Download Manager |
| “The site only provides a preview clip. The full version has to be paid for on the site.” | For a paid song, the site only gives out some seconds | Buy it on the site and listen in the site's own app |
| “The stream hasn't started yet. Use “Record a future live stream…” to record it automatically once it starts.” | Nothing is being broadcast right now | Use “Record a future live stream…” |
| “The publisher doesn’t allow saving this video, so Download Manager won’t download it.” | On Telegram, a channel, group or person can turn off saving and forwarding | Ask the person who posted it |
| “The page was closed or reloaded. Go back to it and download again.” | Some pages, such as Telegram in the browser, put the video together themselves. Download Manager can only read it while that page is open | Open the page again, play the video, and keep the page open until the download finishes |
| “Start this download again from the original web page” | The file came through the browser, and the page or its address is no longer valid | Open the page again and use the button on the player. For Douyin see [Common questions](faq.md#videos-on-douyins-recommended-page) |
| No button appears on the player | The page hasn't loaded the video yet, or the extension is off | Play the video and reload the page. See [Common questions](faq.md#no-download-button-on-a-page) |

## BitTorrent

| Message | What it means | What to do |
| --- | --- | --- |
| “Nobody is sharing this file right now. Your progress is kept. Try again later.” | No one with the complete file is online | Leave it in the list and try at another time of day |

## Still stuck?

[Open an issue](https://github.com/letianshi/download-manager/issues/new/choose) and give the message, the name of the site and your macOS version. Issues are public, so don't include passwords, or links that contain a key or signature.
