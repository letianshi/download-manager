# Dasar Privasi · Mac Download Manager

<!--nav-->

[Terma Penggunaan](TERMS.ms.md) · [Mac Download Manager](../i18n/README.ms.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · **Bahasa Melayu** · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Tarikh berkuat kuasa: 2026-12-30

## Secara ringkas

- Pembuat tidak menerima, mengumpul, menjual atau berkongsi data anda.
- Tiada akaun, iklan atau analisis penggunaan, dan pembuat tidak mengendalikan sebarang pelayan.
- Muat turun, sejarah dan tetapan anda kekal di Mac anda.
- Aplikasi hanya bersambung ke laman tempat anda memuat turun dan perkhidmatan yang anda pilih untuk digunakan.

Dasar ini meliputi Mac Download Manager (“aplikasi”) dan sambungan pelayarnya.

## 1. Perkara yang kekal di Mac anda

- Muat turun, pautan, alamat halaman sumber, tetapan, fail yang belum selesai, langganan, pemalam dan identiti pelayan SFTP. Semuanya kekal dalam folder Library/Application Support/FluxLocal sehingga anda memadamkannya.
- Akaun yang anda simpan di Pilihan → Log masuk laman. Kata laluannya ada dalam rantai kunci macOS dan hanya digunakan untuk laman yang anda pilih. Nama pengguna dan kata laluan yang dimasukkan untuk satu muat turun hanya berada dalam memori sehingga anda keluar daripada aplikasi.
- Kata laluan arkib yang anda simpan. Hanya akaun Mac anda boleh membaca fail itu, tetapi fail itu tidak disulitkan.
- Statistik: berapa banyak yang selesai setiap hari dari setiap laman, sehingga 400 hari. Anda boleh mengosongkannya di halamannya.
- Pertuturan untuk sari kata. Pertuturan dikenali di Mac anda dan tidak sekali-kali dimuat naik. macOS mungkin memuat turun model pertuturan daripada Apple.
- Sandaran tetapan, yang disimpan hanya di tempat pilihan anda. Sandaran ini mengandungi langganan, peraturan laman dan folder anda, jadi anggaplah ia peribadi.
- Papan klip hanya dibaca jika anda menghidupkan “Pantau papan klip untuk pautan muat turun”.
- Jika anda memilih pintasan untuk berjalan selepas setiap muat turun, fail yang siap dihantar kepadanya.

## 2. Sambungan pelayar

Untuk mencari video dan mengambil alih muat turun, sambungan memerlukan akses kepada halaman yang anda buka dalam Chrome atau pelayar lain berasaskan Chromium.

- Sambungan membaca alamat video, kualiti, tajuk dan jenis respons untuk memaparkan butang muat turun.
- Sambungan menghantar pautan, nama, saiz, alamat halaman sumber atau kandungan perkara yang anda pilih untuk dimuat turun kepada aplikasi di Mac anda.
- Bagi fail yang memerlukan log masuk, sambungan membiarkan pelayar mengambilnya dengan sesi sedia ada anda. Sambungan tidak membaca atau menyimpan kuki atau kata laluan.
- Sambungan menyimpan tetapan seperti kedudukan butang, dan nombor rawak yang digunakan untuk menyambung semula muat turun.

Sambungan tidak menghantar semua ini kepada pembuat, tidak menggunakannya untuk pengiklanan dan tidak menjualnya. Sambungan mematuhi keperluan Penggunaan Terhad dalam Dasar Data Pengguna Chrome Web Store. “Salin Diagnostik” hanya meletakkan versi sambungan, masa, nama laman dan keadaan pemain pada papan klip anda, tanpa pautan penuh. Anda yang menentukan sama ada mahu berkongsinya.

## 3. Laman tempat anda memuat turun

- Aplikasi bersambung terus ke laman yang menyimpan fail atau video dan ke pelayan kandungannya. Mereka boleh melihat alamat IP anda dan kadangkala alamat halaman sumber, seperti ketika anda menggunakan pelayar. Mereka mungkin berada di negara lain, dan dasar privasi mereka sendiri terpakai.
- Jika anda menetapkan proksi, muat turun fail biasa melaluinya. Video, pengambil laman, senarai fail, langganan, pemalam, SFTP dan BitTorrent tidak menggunakannya.

## 4. BitTorrent

- **Dengan BitTorrent, orang lain boleh melihat alamat IP anda dan apa yang sedang anda muat turun.** Bagi torrent atau pautan magnet, aplikasi bersambung ke tracker-nya, kepada orang yang berkongsi kandungan yang sama dan ke rangkaian BitTorrent awam (DHT), yang disertainya melalui dht.transmissionbt.com.
- Torrent peribadi tidak menggunakan DHT. Alamat DHT terkini disimpan dalam folder FluxLocal. Jika anda menghidupkan perkongsian berterusan, torrent yang siap dimuat naik sehingga mencapai nisbah pilihan anda, paling lama 24 jam atau sehingga anda keluar. Jika anda tidak pernah menggunakan torrent atau pautan magnet, tiada sambungan ini dibuat.

## 5. Perkhidmatan yang anda pilih untuk digunakan

- Apabila memilih fail daripada pautan, senarai fail diminta daripada GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain atau pelayan yang anda masukkan.
- Apabila membuang segmen tajaan, empat aksara pertama cap jari (SHA-256) ID video YouTube dihantar ke sponsor.ajay.app. Aplikasi mencari video anda di Mac anda.
- Langganan menghubungi setiap alamat yang anda langgan sekali sejam semasa aplikasi terbuka.
- Jika anda menghidupkan senarai tracker awam, senarai itu dimuat turun dari GitHub sekali sehari. Torrent peribadi tidak menggunakannya.
- Jika anda menghidupkan semakan versi, aplikasi bertanya GitHub nombor versi terkini sekali sehari.
- Pemalam boleh menghubungi laman yang diisytiharkannya. Aplikasi memaparkan laman ini sebelum anda menambah pemalam.

## 6. Telefon, baris arahan dan pembantu AI

- Semua ini dimatikan pada mulanya. Baris arahan dan antara muka aria2 hanya berfungsi di Mac ini. Mac anda sendiri menyediakan halaman telefon kepada rangkaian setempat anda, bukan melalui pelayan lain.
- Permintaan telefon ditandatangani tetapi tidak disulitkan, jadi orang lain dalam rangkaian yang sama mungkin melihat nama fail dan pautan. Kuncinya ada dalam folder FluxLocal, dan anda boleh membatalkan akses semua telefon pada bila-bila masa.
- Pembantu AI yang anda sambungkan boleh melihat senarai muat turun anda. Dasar privasi pembekalnya terpakai pada apa yang dilakukannya dengan senarai itu.

## 7. Hak anda

- Undang-undang privasi memberi anda hak ke atas data peribadi anda, seperti melihat, membetulkan, memadamkan dan memindahkannya, atau membantah penggunaan atau penjualannya. Contohnya GDPR di Kesatuan Eropah dan United Kingdom, CCPA di California, LGPD di Brazil, PIPL di China, APPI di Jepun, PIPA di Korea Selatan dan DPDP Act di India.
- Pembuat tidak memegang data tentang anda dan tidak membuat keputusan automatik tentang anda. Anda boleh melihat, mengubah, menyalin dan memadamkan semuanya sendiri di Mac anda, tanpa meminta sesiapa. Data kanak-kanak juga tidak dikumpul.
- Bagi data yang dipegang oleh laman atau perkhidmatan yang anda gunakan, hubungi laman atau perkhidmatan itu. Anda juga boleh mengadu kepada pihak berkuasa perlindungan data di tempat tinggal anda.

## 8. Memadamkan data anda

1. Alih keluar akaun yang disimpan di Pilihan → Log masuk laman. Kata laluannya dalam rantai kunci turut dipadamkan.
2. Alih keluar sambungan di halaman sambungan pelayar anda.
3. Keluar daripada aplikasi dan padamkannya, kemudian padamkan folder FluxLocal.

Fail yang telah anda muat turun tidak terjejas.

## 9. GitHub dan perubahan

- Jika anda memuat turun aplikasi dari GitHub atau menulis kepada projek di sana, dasar privasi GitHub terpakai. Apa yang anda siarkan di sana adalah umum, jadi jangan sertakan pautan peribadi dan kata laluan.
- Jika dasar ini berubah dengan ketara, versi baharu aplikasi meminta anda membacanya semula. Jika terjemahan berbeza daripada teks Inggeris, teks Inggeris terpakai, melainkan undang-undang di tempat tinggal anda menetapkan sebaliknya.
