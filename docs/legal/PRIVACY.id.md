# Kebijakan Privasi · Mac Download Manager

<!--nav-->

[Ketentuan Penggunaan](TERMS.id.md) · [Mac Download Manager](../i18n/README.id.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · **Bahasa Indonesia** · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Tanggal berlaku: 2026-12-30

## Ringkasnya

- Pembuat tidak menerima, mengumpulkan, menjual, atau membagikan data Anda.
- Tidak ada akun, iklan, atau analisis penggunaan, dan pembuat tidak menjalankan server apa pun.
- Unduhan, riwayat, dan pengaturan Anda tetap di Mac Anda.
- Aplikasi hanya terhubung ke situs tempat Anda mengunduh dan layanan yang Anda pilih untuk digunakan.

Kebijakan ini mencakup Mac Download Manager (“aplikasi”) dan ekstensi perambannya.

## 1. Yang tetap di Mac Anda

- Unduhan, tautan, alamat halaman sumber, pengaturan, file yang belum selesai, langganan, plugin, dan identitas server SFTP. Semuanya tetap di folder Library/Application Support/FluxLocal sampai Anda menghapusnya.
- Akun yang Anda simpan di Opsi → Login situs. Kata sandinya ada di rantai kunci macOS dan hanya digunakan untuk situs yang Anda pilih. Nama pengguna dan kata sandi yang dimasukkan untuk satu unduhan hanya ada di memori, sampai Anda keluar dari aplikasi.
- Kata sandi arsip yang Anda simpan. Hanya akun Mac Anda yang dapat membaca file itu, tetapi file itu tidak dienkripsi.
- Statistik: berapa banyak yang selesai setiap hari dari setiap situs, hingga 400 hari. Anda dapat menghapusnya di halamannya.
- Ucapan untuk takarir. Ucapan dikenali di Mac Anda dan tidak pernah diunggah. macOS mungkin mengunduh model ucapan dari Apple.
- Cadangan pengaturan, yang hanya disimpan di tempat pilihan Anda. Isinya langganan, aturan situs, dan folder Anda, jadi perlakukan sebagai pribadi.
- Papan klip hanya dibaca jika Anda mengaktifkan “Pantau papan klip untuk tautan unduhan”.
- Jika Anda memilih pintasan yang berjalan setelah setiap unduhan, file yang selesai diteruskan ke pintasan itu.

## 2. Ekstensi peramban

Untuk menemukan video dan mengambil alih unduhan, ekstensi memerlukan akses ke halaman yang Anda buka di Chrome atau peramban lain berbasis Chromium.

- Ekstensi membaca alamat video, kualitas, judul, dan jenis respons untuk menampilkan tombol unduh.
- Ekstensi meneruskan tautan, nama, ukuran, alamat halaman sumber, atau isi dari yang Anda pilih untuk diunduh ke aplikasi di Mac Anda.
- Untuk file yang perlu masuk, ekstensi membiarkan peramban mengambilnya dengan sesi Anda yang sudah ada. Ekstensi tidak membaca atau menyimpan cookie atau kata sandi.
- Ekstensi menyimpan pengaturan seperti posisi tombol, dan angka acak yang dipakai untuk melanjutkan unduhan.

Ekstensi tidak mengirim semua ini ke pembuat, tidak menggunakannya untuk iklan, dan tidak menjualnya. Ekstensi mematuhi persyaratan Penggunaan Terbatas dalam Kebijakan Data Pengguna Chrome Web Store. “Salin Diagnostik” hanya menaruh versi ekstensi, waktu, nama situs, dan keadaan pemutar di papan klip Anda, tanpa tautan lengkap. Anda yang memutuskan apakah akan membagikannya.

## 3. Situs tempat Anda mengunduh

- Aplikasi terhubung langsung ke situs yang menyimpan file atau video dan ke server kontennya. Mereka dapat melihat alamat IP Anda dan terkadang alamat halaman sumber, seperti saat Anda memakai peramban. Mereka mungkin berada di negara lain, dan kebijakan privasi mereka sendiri berlaku.
- Jika Anda mengatur proxy, unduhan file biasa melewatinya. Video, pengambil situs, daftar file, langganan, plugin, SFTP, dan BitTorrent tidak menggunakannya.

## 4. BitTorrent

- **Dengan BitTorrent, orang lain dapat melihat alamat IP Anda dan apa yang Anda unduh.** Untuk torrent atau tautan magnet, aplikasi terhubung ke tracker-nya, ke orang yang membagikan konten yang sama, dan ke jaringan BitTorrent publik (DHT), yang diikutinya melalui dht.transmissionbt.com.
- Torrent pribadi tidak menggunakan DHT. Alamat DHT terbaru disimpan di folder FluxLocal. Jika Anda mengaktifkan berbagi lebih lanjut, torrent yang selesai diunggah sampai mencapai rasio pilihan Anda, paling lama 24 jam atau sampai Anda keluar. Jika Anda tidak pernah menggunakan torrent atau tautan magnet, tidak ada koneksi ini yang dibuat.

## 5. Layanan yang Anda pilih untuk digunakan

- Saat memilih file dari tautan, daftar file diminta dari GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain, atau server yang Anda masukkan.
- Saat membuang segmen sponsor, empat karakter pertama dari sidik jari (SHA-256) ID video YouTube dikirim ke sponsor.ajay.app. Aplikasi mencari video Anda di Mac Anda.
- Langganan menghubungi setiap alamat yang Anda ikuti sekali per jam selama aplikasi terbuka.
- Jika Anda mengaktifkan daftar tracker publik, daftar itu diunduh dari GitHub sekali sehari. Torrent pribadi tidak menggunakannya.
- Jika Anda mengaktifkan pemeriksaan versi, aplikasi menanyakan nomor versi terbaru ke GitHub sekali sehari.
- Plugin dapat menghubungi situs yang dinyatakannya. Aplikasi menampilkan situs-situs ini sebelum Anda menambahkan plugin.

## 6. Ponsel, baris perintah, dan asisten AI

- Semua ini nonaktif pada awalnya. Baris perintah dan antarmuka aria2 hanya berfungsi di Mac ini. Mac Anda sendiri yang menyediakan halaman ponsel ke jaringan lokal Anda, bukan melalui server lain.
- Permintaan dari ponsel ditandatangani tetapi tidak dienkripsi, jadi orang lain di jaringan yang sama mungkin melihat nama file dan tautan. Kuncinya ada di folder FluxLocal, dan Anda dapat mencabut akses semua ponsel kapan saja.
- Asisten AI yang Anda hubungkan dapat melihat daftar unduhan Anda. Kebijakan privasi penyedianya berlaku untuk apa yang dilakukannya dengan daftar itu.

## 7. Hak Anda

- Undang-undang privasi memberi Anda hak atas data pribadi Anda, seperti melihat, memperbaiki, menghapus, dan memindahkannya, atau menolak penggunaan atau penjualannya. Contohnya GDPR di Uni Eropa dan Britania Raya, CCPA di California, LGPD di Brasil, PIPL di Tiongkok, APPI di Jepang, PIPA di Korea Selatan, dan DPDP Act di India.
- Pembuat tidak menyimpan data tentang Anda dan tidak membuat keputusan otomatis tentang Anda. Anda dapat melihat, mengubah, menyalin, dan menghapus semuanya sendiri di Mac Anda, tanpa meminta kepada siapa pun. Data anak-anak juga tidak dikumpulkan.
- Untuk data yang dipegang situs atau layanan yang Anda gunakan, hubungi situs atau layanan itu. Anda juga dapat mengadu ke otoritas perlindungan data di tempat tinggal Anda.

## 8. Menghapus data Anda

1. Hapus akun tersimpan di Opsi → Login situs. Kata sandinya di rantai kunci ikut terhapus.
2. Hapus ekstensi di halaman ekstensi peramban Anda.
3. Keluar dari aplikasi dan hapus aplikasinya, lalu hapus folder FluxLocal.

File yang telah Anda unduh tidak terpengaruh.

## 9. GitHub dan perubahan

- Jika Anda mengunduh aplikasi dari GitHub atau menulis ke proyek di sana, kebijakan privasi GitHub berlaku. Yang Anda kirim di sana bersifat publik, jadi jangan sertakan tautan pribadi dan kata sandi.
- Jika kebijakan ini berubah secara berarti, versi baru aplikasi meminta Anda membacanya lagi. Jika terjemahan berbeda dari teks bahasa Inggris, teks bahasa Inggris yang berlaku, kecuali hukum di tempat tinggal Anda menentukan lain.
