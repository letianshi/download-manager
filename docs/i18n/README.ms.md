<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Pengurus muat turun untuk macOS dengan beberapa sambungan bagi setiap fail.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Pasang Mac Download Manager](#install) · [Ciri](#features) · [Had](#limits) · [Dokumentasi](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · **Bahasa Melayu** · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ms-dark.webp">
  <img src="images/main-ms.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Pantas.** Membahagi fail besar kepada segmen, sehingga 32 sambungan bagi setiap fail.
- **Tahan gangguan.** Menyambung semula selepas rangkaian terputus atau Mac tidur. Jika pautan tamat tempoh, berikan yang baharu dan teruskan. Sebelum mencantumkan bahagian, aplikasi memeriksa bahawa fail tidak berubah.
- **Berfungsi dengan pelayar.** Mengambil alih muat turun Chrome dan membolehkan anda memilih kualiti video terus di halaman.
- **Peribadi.** Tiada akaun, iklan atau analisis penggunaan. Sambungan pelayar tidak membaca kuki.

<a id="install"></a>

## Pasang Mac Download Manager

Memerlukan Mac dengan cip Apple (M1 atau lebih baharu) dan macOS 14 atau lebih baharu.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Skrip memuat turun versi terkini, menyemak SHA-256 dan memasangnya. Untuk mengemas kini, keluar daripada aplikasi dan jalankan baris yang sama. Cara ini biasanya melangkau semakan macOS bagi aplikasi yang dimuat turun, jadi anda boleh membaca [install.sh](../../install.sh) dahulu.

### Imej cakera

1. [Imej cakera (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Seret Mac Download Manager ke folder “**Aplikasi**”.
3. Buka Mac Download Manager daripada “**Aplikasi**”. macOS akan memaklumkan bahawa pembangun tidak dapat disahkan. Klik “**Selesai**”.
4. Buka “**Seting Sistem**” → “**Privasi & Keselamatan**”, tatal ke bawah hingga Mac Download Manager dan klik “**Buka Juga**”. Ini hanya perlu dibuat sekali.
5. Pilih bahasa anda, kemudian baca dan terima terma.

### Sambungkan pelayar

Ikut langkah dalam Mac Download Manager untuk menyambungkan Chrome:

1. Buka Chrome, tampal chrome://extensions dalam bar alamat dan tekan Return.
2. Hidupkan “Mod pembangun” di kanan atas halaman dan biarkan ia hidup.
3. Seret folder Mac Download Manager Extension dari Finder ke halaman itu.

<a id="features"></a>

## Ciri

- **Muat turun:** beberapa alamat untuk satu fail, baris gilir dan penjadual, pautan berkumpulan dan bernombor, Metalink, BitTorrent dan pautan magnet, semakan MD5 dan SHA.
- **Sumber:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, pengambil laman dan pemalam.
- **Video dan bunyi:** rakaman siaran langsung HLS, klip, sari kata, senarai main, M4A dan MP3, pemampatan HEVC, GIF dan sari kata daripada pertuturan pada Mac anda (macOS 26 atau lebih baharu).
- **Susunan dan automasi:** kategori, nama automatik, peraturan laman, pengekstrakan arkib, carian pendua, langganan, had kelajuan mengikut waktu, pintasan dan sandaran tetapan.
- **Kawalan:** telefon, baris perintah, pembantu AI (MCP) dan skrip aria2. Pada mulanya semuanya dimatikan.

<a id="limits"></a>

## Had

- Kandungan dengan DRM, seperti Netflix dan Spotify, tidak disokong. Aplikasi tidak memintas bayaran, log masuk atau pengesahan manusia.
- Laman web kerap berubah, jadi tidak semuanya akan berfungsi. Setakat ini aplikasi diuji pada satu Mac sahaja, dan terjemahan belum disemak oleh penutur asli.

<a id="documentation"></a>

## Dokumentasi

Panduan terperinci tersedia dalam bahasa Inggeris dan Cina:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Lesen

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Percuma untuk kegunaan bukan komersial sahaja. Dilarang menjualnya, mengenakan bayaran akses atau memasukkannya ke dalam produk berbayar. Kekalkan Required Notice daripada LICENSE apabila berkongsi.

Muat turun hanya kandungan milik anda atau yang anda dibenarkan memuat turun. Perisian diberikan seadanya, tanpa jaminan. Projek ini tiada kaitan dengan Apple Inc. Mac dan macOS ialah tanda dagangan Apple Inc.

[Terma Penggunaan](../../TERMS.md) · [Dasar Privasi](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
