<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Download manager para sa macOS na may maraming koneksyon bawat file.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[I-install ang Mac Download Manager](#install) · [Mga feature](#features) · [Mga limitasyon](#limits) · [Dokumentasyon](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · **Filipino** · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-fil-dark.webp">
  <img src="images/main-fil.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Mabilis.** Hinahati ang malalaking file sa mga segment, hanggang 32 koneksyon bawat file.
- **Tuloy kahit maputol.** Nagpapatuloy pagkatapos mawala ang koneksyon o matulog ang Mac. Kung nag-expire ang link, magbigay ng bago at magpatuloy. Bago pagsamahin ang mga bahagi, sinusuri kung hindi nagbago ang file.
- **Gumagana kasama ng browser.** Kinukuha ang mga download ng Chrome at makakapili ka ng kalidad ng video sa mismong page.
- **Pribado.** Walang account, ad, o pagsusuri ng paggamit. Hindi nagbabasa ng cookies ang extension.

<a id="install"></a>

## I-install ang Mac Download Manager

Kailangan ng Mac na may Apple chip (M1 o mas bago) at macOS 14 o mas bago.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Dina-download ng script ang pinakabagong bersyon, sinusuri ang SHA-256, at ini-install ito. Para mag-update, isara ang app at patakbuhin muli ang parehong linya. Karaniwang nilalaktawan nito ang pagsusuri ng macOS sa mga na-download na app, kaya maaari mo munang basahin ang [install.sh](../../install.sh).

### Disk image

1. [Disk image (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. I-drag ang Mac Download Manager sa folder na “**Applications**”.
3. Buksan ang Mac Download Manager mula sa “**Applications**”. Sasabihin ng macOS na hindi ma-verify ang developer. I-click ang “**Done**”.
4. Buksan ang “**System Settings**” → “**Privacy & Security**”, mag-scroll pababa sa Mac Download Manager at i-click ang “**Open Anyway**”. Isang beses lang ito gagawin.
5. Piliin ang iyong wika, saka basahin at tanggapin ang mga tuntunin.

### Ikonekta ang browser

Sundin ang mga hakbang sa Mac Download Manager para ikonekta ang Chrome:

1. Buksan ang Chrome, i-paste ang chrome://extensions sa address bar, at pindutin ang Return.
2. I-on ang “Developer mode” sa kanang itaas ng page at hayaan itong naka-on.
3. I-drag ang folder na Mac Download Manager Extension mula sa Finder papunta sa page na iyon.

<a id="features"></a>

## Mga feature

- **Pag-download:** maraming address para sa isang file, mga queue at scheduler, maramihan at may numerong link, Metalink, BitTorrent at mga magnet link, pagsusuri ng MD5 at SHA.
- **Mga pinagmulan:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, site grabber, at mga plug-in.
- **Video at audio:** pag-record ng HLS live, mga clip, subtitle, playlist, M4A at MP3, HEVC compression, GIF, at subtitle mula sa pananalita sa iyong Mac (macOS 26 o mas bago).
- **Pag-aayos at automation:** mga kategorya, awtomatikong pangalan, mga patakaran sa site, pag-extract ng archive, paghahanap ng duplicate, mga subscription, limitasyon ng bilis ayon sa oras, mga shortcut, at backup ng mga setting.
- **Kontrol:** telepono, command line, mga AI assistant (MCP), at mga script para sa aria2. Naka-off ang lahat sa simula.

<a id="limits"></a>

## Mga limitasyon

- Hindi suportado ang nilalamang may DRM, gaya ng Netflix at Spotify. Hindi nilalampasan ng app ang bayad, pag-sign in, o pagpapatunay na tao ka.
- Madalas magbago ang mga site kaya hindi lahat ay gagana. Sa isang Mac pa lang nasubukan ang app, at hindi pa nasuri ng mga katutubong tagapagsalita ang mga salin.

<a id="documentation"></a>

## Dokumentasyon

Nasa Ingles at Tsino ang mga detalyadong gabay:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Lisensya

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Libre para sa hindi pangkomersiyong paggamit lamang. Bawal itong ibenta, singilin ang access, o isama sa binabayarang produkto. Panatilihin ang Required Notice mula sa LICENSE kapag ibinahagi.

Mag-download lamang ng nilalamang pag-aari mo o pinapayagan kang i-download. Ibinibigay ang software nang walang garantiya. Hindi kaugnay ng Apple Inc. ang proyektong ito. Mga trademark ng Apple Inc. ang Mac at macOS.

[Mga Tuntunin ng Paggamit](../../TERMS.md) · [Patakaran sa Privacy](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
