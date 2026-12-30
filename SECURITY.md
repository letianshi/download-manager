# Security

English | [简体中文](docs/security.zh-CN.md) | [Back to README](README.md)

## Which versions are supported

Only the [latest release](https://github.com/letianshi/download-manager/releases/latest) gets fixes. Please check whether the problem is still there before you report it.

## Report a problem privately

Please don't describe a security problem in a public issue.

1. Open the [Security tab](https://github.com/letianshi/download-manager/security) of the project and choose **Report a vulnerability**. Only the author can read what you write there.
2. If that button isn't available, open an issue that says only that you have found a security problem and need a private way to send it. Don't add any details.

Useful information:

- The version of the app and of macOS
- What an attacker could do, and what they would need for it
- The steps to reproduce it, with made-up data
- Whether other people already know about it

Leave out passwords, cookies, signed links and other people's data.

## What happens next

One person maintains this project in their free time, so there is no guaranteed response time and no reward. Confirmed problems are fixed in a new release, and the release notes describe them once a fix is available. You will be named if you want to be.

Please give the author a reasonable time to fix the problem before you publish it. 90 days is a common period.

## What is in scope

- The app, the browser extension, the `dm` command, the phone page and the aria2 interface
- The installer and the install script
- The way the app uses FFmpeg, yt-dlp, aria2 and Python

Please report problems in those components themselves to their own projects, and problems of a website to its operator.

## Rules for testing

Test only on your own devices, with your own accounts and data. Don't attack websites or other people's computers, don't disrupt any service, and stop as soon as you see data that isn't yours. The author will not take legal action against you for research on the app that follows these rules and the law. This can't speak for anyone else, such as the operator of a website.

## How the app protects you

- Phone, command line and aria2 access are off by default and need a key.
- Those interfaces can't delete tasks, read your files or change settings.
- Plug-ins run separately, without access to your files, settings or site logins.
- Site passwords are kept in the macOS keychain.
- The app updates itself only when you click the button, and compares the download with the SHA-256 list of the release. The video engine can be updated every day if you turn that on; it is compared with the checksum on PyPI.

The [privacy policy](PRIVACY.md) describes what is stored and which connections the app makes.
