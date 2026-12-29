<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

macOS-এর জন্য ডাউনলোড ম্যানেজার, প্রতি ফাইলে একাধিক সংযোগ।

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Mac Download Manager ইনস্টল করুন](#install) · [সুবিধা](#features) · [সীমাবদ্ধতা](#limits) · [নথিপত্র](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · **বাংলা** · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-bn-dark.webp">
  <img src="images/main-bn.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **দ্রুত।** বড় ফাইল ভাগ করে নামায়, প্রতি ফাইলে সর্বোচ্চ 32টি সংযোগ।
- **বাধার পরও চলে।** নেটওয়ার্ক কেটে গেলে বা স্লিপের পর নিজে থেকেই চালিয়ে যায়। লিংকের মেয়াদ শেষ হলে নতুন লিংক দিয়ে এগিয়ে যান। অংশ জোড়ার আগে দেখে নেয় ফাইলটি বদলায়নি।
- **ব্রাউজারের সঙ্গে কাজ করে।** Chrome-এর ডাউনলোড নিজে নেয় এবং ভিডিওর মান পেজেই বেছে নেওয়া যায়।
- **ব্যক্তিগত।** অ্যাকাউন্ট, বিজ্ঞাপন বা ব্যবহার বিশ্লেষণ নেই। এক্সটেনশন কুকি পড়ে না।

<a id="install"></a>

## Mac Download Manager ইনস্টল করুন

Apple চিপযুক্ত Mac (M1 বা নতুন) এবং macOS 14 বা নতুন প্রয়োজন।

### টার্মিনাল

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

স্ক্রিপ্টটি সর্বশেষ সংস্করণ নামায়, SHA-256 যাচাই করে এবং ইনস্টল করে। আপডেট করতে অ্যাপ বন্ধ করে একই লাইন আবার চালান। এভাবে ডাউনলোড করা অ্যাপে macOS-এর যাচাই সাধারণত হয় না, তাই আগে [install.sh](../../install.sh) পড়ে নিতে পারেন।

### ডিস্ক ইমেজ

1. [ডিস্ক ইমেজ (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager কে “**Applications**” ফোল্ডারে টেনে আনুন।
3. “**Applications**” থেকে Mac Download Manager খুলুন। macOS জানাবে যে ডেভেলপারকে যাচাই করা যাচ্ছে না। “**Done**” এ ক্লিক করুন।
4. “**System Settings**” → “**Privacy & Security**” খুলুন, নিচে Mac Download Manager পর্যন্ত যান এবং “**Open Anyway**” এ ক্লিক করুন। এটি শুধু একবার করতে হয়।
5. আপনার ভাষা বেছে নিন, তারপর শর্তাবলি পড়ে সম্মতি দিন।

### একটি ব্রাউজার সংযুক্ত করুন

Chrome সংযুক্ত করতে Mac Download Manager এর ধাপগুলো অনুসরণ করুন:

1. Chrome খুলে ঠিকানা বারে chrome://extensions পেস্ট করুন এবং Return চাপুন।
2. পৃষ্ঠার উপরে ডানদিকে “ডেভেলপার মোড” চালু করুন এবং চালু রাখুন।
3. Mac Download Manager Extension ফোল্ডারটি Finder থেকে ওই পৃষ্ঠায় টেনে আনুন।

<a id="features"></a>

## সুবিধা

- **ডাউনলোড:** এক ফাইলের জন্য একাধিক ঠিকানা, সারি ও সময়সূচি, একসঙ্গে অনেক ও নম্বরযুক্ত লিংক, Metalink, BitTorrent ও magnet লিংক, MD5 ও SHA যাচাই।
- **উৎস:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, সাইট গ্র্যাবার ও প্লাগ-ইন।
- **ভিডিও ও শব্দ:** HLS লাইভ রেকর্ডিং, ক্লিপ, সাবটাইটেল, প্লেলিস্ট, M4A ও MP3, HEVC কমপ্রেশন, GIF এবং নিজের Mac-এ কথা থেকে সাবটাইটেল (macOS 26 বা নতুন)।
- **গোছানো ও স্বয়ংক্রিয়তা:** বিভাগ, স্বয়ংক্রিয় নাম, সাইটের নিয়ম, আর্কাইভ খোলা, সদৃশ ফাইল খোঁজা, সাবস্ক্রিপশন, সময় অনুযায়ী গতির সীমা, শর্টকাট ও সেটিংসের ব্যাকআপ।
- **নিয়ন্ত্রণ:** ফোন, কমান্ড লাইন, AI সহকারী (MCP) ও aria2 স্ক্রিপ্ট। শুরুতে সবই বন্ধ থাকে।

<a id="limits"></a>

## সীমাবদ্ধতা

- Netflix ও Spotify-এর মতো DRM সুরক্ষিত কনটেন্ট সমর্থিত নয়। অ্যাপটি অর্থপ্রদান, সাইন-ইন বা মানুষ যাচাই এড়িয়ে যায় না।
- সাইট প্রায়ই বদলায়, তাই সব সাইট কাজ করবে না। অ্যাপটি এখন পর্যন্ত একটি Mac-এ পরীক্ষা করা হয়েছে এবং অনুবাদ মাতৃভাষীরা দেখেননি।

<a id="documentation"></a>

## নথিপত্র

বিস্তারিত নির্দেশিকা ইংরেজি ও চীনা ভাষায়:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## লাইসেন্স

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

শুধু অবাণিজ্যিক ব্যবহারের জন্য বিনামূল্যে। বিক্রি করা, প্রবেশের জন্য টাকা নেওয়া বা পেইড পণ্যে রাখা যাবে না। শেয়ার করার সময় LICENSE-এর Required Notice রাখুন।

শুধু নিজের বা ডাউনলোডের অনুমতি আছে এমন কনটেন্ট নামান। সফটওয়্যারটি যেমন আছে তেমন, কোনো ওয়ারেন্টি ছাড়া দেওয়া হয়। প্রকল্পটি Apple Inc.-এর সঙ্গে যুক্ত নয়। Mac ও macOS হলো Apple Inc.-এর ট্রেডমার্ক।

[ব্যবহারের শর্ত](../../TERMS.md) · [গোপনীয়তা নীতি](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
