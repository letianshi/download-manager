<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Pengelola unduhan gratis untuk Mac.**<br>Simpan video web dengan kualitas pilihan Anda, dan lanjutkan unduhan besar dari tempat terhentinya.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Yang dapat Anda lakukan](#use) · [Instal Mac Download Manager](#install) · [Fitur](#features) · [Batasan](#limits) · [Dokumentasi](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · **Bahasa Indonesia** · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Simpan video yang sedang Anda tonton">

<sub>Direkam di aplikasi dengan film contoh. Bagian unduhannya dipercepat.</sub>

</div>

<a id="use"></a>

## Yang dapat Anda lakukan

### Simpan video yang sedang Anda tonton

Putar videonya, klik tombol di pemutar, lalu pilih kualitasnya.

### Selesaikan unduhan besar tanpa mengulang dari awal

Wi-Fi terputus atau Mac tidur? Aplikasi melanjutkannya sendiri. Anda juga bisa menjeda dan kembali nanti. Jika tautan kedaluwarsa, tempelkan yang baru dan lanjutkan dari titik yang sama.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Selesaikan unduhan besar tanpa mengulang dari awal">

</div>

### Ide lainnya

- **Simpan semua yang ada di halaman.** Menampilkan gambar, video, dan file di halaman agar Anda bisa mencentang yang diinginkan.
- **Ikuti podcast, saluran, atau playlist.** Berlangganan sekali, dan episode baru diunduh selama aplikasi terbuka.
- **Unduh pada malam hari.** Masukkan semuanya ke antrean dan atur waktu mulai. Setelah selesai, Mac bisa mati sendiri.
- **Simpan suaranya saja, atau satu adegan.** Menyimpan M4A atau MP3, memotong klip, dan membuat takarir dari ucapan.
- **Pilih file dari GitHub, Hugging Face, atau Google Drive.** Tempelkan tautan dan centang yang Anda inginkan.
- **Gunakan ponsel atau asisten AI.** Keduanya bisa menambahkan unduhan.

<a id="install"></a>

## Instal Mac Download Manager

Memerlukan Mac dengan chip Apple (M1 atau lebih baru) dan macOS 14 atau lebih baru.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Skrip mengunduh versi terbaru, memeriksa SHA-256, lalu memasangnya. Untuk memperbarui, keluar dari aplikasi dan jalankan baris yang sama. Cara ini biasanya melewati pemeriksaan macOS untuk aplikasi unduhan, jadi Anda dapat membaca [install.sh](../../install.sh) dahulu.

### Image disk

1. [Image disk (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Seret Mac Download Manager ke folder “**Aplikasi**”.
3. Buka Mac Download Manager dari “**Aplikasi**”. macOS akan memberi tahu bahwa pengembang tidak dapat diverifikasi. Klik “**Selesai**”.
4. Buka “**Pengaturan Sistem**” → “**Privasi & Keamanan**”, gulir ke bawah ke Mac Download Manager, lalu klik “**Tetap Buka**”. Ini hanya perlu dilakukan sekali.
5. Pilih bahasa, lalu baca dan setujui ketentuannya.

### Hubungkan browser

Ikuti langkah di Mac Download Manager untuk menghubungkan Chrome:

1. Buka Chrome, tempel chrome://extensions di bilah alamat, lalu tekan Return.
2. Aktifkan “Mode developer” di kanan atas halaman dan biarkan tetap aktif.
3. Seret folder Mac Download Manager Extension dari Finder ke halaman itu.

<a id="features"></a>

## Fitur

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-id-dark.webp">
  <img src="images/main-id.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Cepat.** Membagi file besar menjadi segmen, hingga 32 koneksi per file.
- **Pengunduhan:** beberapa alamat untuk satu file, antrean dan penjadwal, tautan massal dan bernomor, Metalink, BitTorrent dan tautan magnet, pemeriksaan MD5 dan SHA.
- **Sumber:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, pengambil situs, dan plug-in.
- **Video dan audio:** perekaman siaran HLS, potongan klip, subtitle, playlist, M4A dan MP3, kompresi HEVC, GIF, dan subtitle dari ucapan di Mac Anda (macOS 26 atau lebih baru).
- **Pengaturan dan otomatisasi:** kategori, nama otomatis, aturan situs, ekstraksi arsip, pencarian duplikat, langganan, batas kecepatan per jam, pintasan, dan cadangan pengaturan.
- **Kontrol:** ponsel, baris perintah, asisten AI (MCP), dan skrip aria2. Awalnya semua nonaktif.
- **Privat.** Tanpa akun, iklan, atau analisis penggunaan. Ekstensi tidak membaca cookie.

<a id="limits"></a>

## Batasan

- Konten berpelindung DRM, seperti Netflix dan Spotify, tidak didukung. Aplikasi tidak menembus pembayaran, proses masuk, atau verifikasi manusia.
- Situs sering berubah, jadi tidak semuanya berfungsi. Sejauh ini aplikasi baru diuji di satu Mac, dan terjemahan belum diperiksa penutur asli.

<a id="documentation"></a>

## Dokumentasi

Panduan lengkap tersedia dalam bahasa Inggris dan Tionghoa:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Lisensi

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratis hanya untuk penggunaan nonkomersial. Dilarang menjualnya, memungut biaya akses, atau memasukkannya ke produk berbayar. Pertahankan Required Notice dari LICENSE saat membagikannya.

Unduh hanya konten milik Anda atau yang boleh Anda unduh. Perangkat lunak diberikan apa adanya, tanpa jaminan. Proyek ini tidak terafiliasi dengan Apple Inc. Mac dan macOS adalah merek dagang Apple Inc.

[Ketentuan Penggunaan](../legal/TERMS.id.md) · [Kebijakan Privasi](../legal/PRIVACY.id.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
