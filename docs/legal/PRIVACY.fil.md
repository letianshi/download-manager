# Patakaran sa Privacy · Mac Download Manager

<!--nav-->

[Mga Tuntunin ng Paggamit](TERMS.fil.md) · [Mac Download Manager](../i18n/README.fil.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · **Filipino** · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Petsa ng bisa: 2026-12-30

## Sa madaling salita

- Hindi tinatanggap, kinokolekta, ibinebenta, o ibinabahagi ng may-akda ang data mo.
- Walang account, ad, o pagsusuri ng paggamit, at walang server na pinapatakbo ang may-akda.
- Nananatili sa Mac mo ang mga download, kasaysayan, at setting mo.
- Kumokonekta lang ang app sa mga site na pinagda-download-an mo at sa mga serbisyong pinili mong gamitin.

Saklaw ng patakarang ito ang Mac Download Manager (“ang app”) at ang extension nito sa browser.

## 1. Ang nananatili sa Mac mo

- Mga download, link, address ng pinagmulang pahina, setting, hindi pa tapos na file, subscription, plug-in, at pagkakakilanlan ng mga SFTP server. Nananatili ang mga ito sa folder na Library/Application Support/FluxLocal hanggang burahin mo.
- Mga account na sine-save mo sa Mga Opsyon → Mga Login sa Site. Nasa keychain ng macOS ang mga password at ginagamit lang para sa mga site na pinili mo. Nasa memory lang ang user name at password na inilagay para sa iisang download, hanggang isara mo ang app.
- Mga password ng archive na sine-save mo. Ang Mac account mo lang ang makakabasa sa file, pero hindi ito naka-encrypt.
- Estadistika: kung gaano karami ang natapos bawat araw mula sa bawat site, hanggang 400 araw. Puwede mo itong i-clear sa pahina nito.
- Pananalita para sa subtitle. Kinikilala ito sa Mac mo at hindi kailanman ina-upload. Maaaring mag-download ang macOS ng speech model mula sa Apple.
- Mga backup ng setting, na sine-save lang kung saan mo pinili. Nakalista rito ang mga subscription, patakaran sa site, at folder mo, kaya ituring itong pribado.
- Binabasa lang ang clipboard kung i-on mo ang “Bantayan ang clipboard para sa mga link ng download”.
- Kung pumili ka ng shortcut na tatakbo pagkatapos ng bawat download, ipapasa rito ang natapos na file.

## 2. Extension sa browser

Para makahanap ng mga video at hawakan ang mga download, kailangan ng extension ng access sa mga pahinang binubuksan mo sa Chrome o sa ibang browser na batay sa Chromium.

- Binabasa nito ang mga address, kalidad, at pamagat ng video at ang mga uri ng tugon para ipakita ang download button.
- Ipinapasa nito sa app sa Mac mo ang link, pangalan, laki, address ng pinagmulang pahina, o laman ng pinili mong i-download.
- Para sa mga file na nangangailangan ng pag-sign in, hinahayaan nitong kunin ng browser ang mga ito gamit ang kasalukuyan mong session. Hindi ito nagbabasa o nag-iimbak ng cookies o password.
- Iniimbak nito ang mga setting gaya ng posisyon ng button, at isang random na numerong ginagamit para ipagpatuloy ang mga download.

Hindi ipinapadala ng extension ang alinman dito sa may-akda, hindi ginagamit sa pag-aanunsiyo, at hindi ibinebenta. Sinusunod nito ang mga kinakailangan sa Limited Use ng User Data Policy ng Chrome Web Store. Inilalagay lang ng “Kopyahin ang Diagnostics” sa clipboard mo ang bersyon ng extension, oras, pangalan ng site, at estado ng player, nang walang buong link. Ikaw ang magpapasya kung ibabahagi ito.

## 3. Mga site na pinagda-download-an mo

- Direktang kumokonekta ang app sa site na nagho-host ng file o video at sa mga content server nito. Makikita nila ang IP address mo at kung minsan ang address ng pinagmulang pahina, gaya kapag gumagamit ka ng browser. Maaaring nasa ibang bansa sila, at umiiral ang sarili nilang mga patakaran sa privacy.
- Kung mag-set ka ng proxy, dadaan dito ang mga karaniwang pag-download ng file. Hindi ito ginagamit ng mga video, site grabber, listahan ng file, subscription, plug-in, SFTP, at BitTorrent.

## 4. BitTorrent

- **Sa BitTorrent, makikita ng ibang tao ang IP address mo at ang dina-download mo.** Para sa torrent o magnet link, kumokonekta ang app sa mga tracker nito, sa mga taong nagbabahagi ng parehong content, at sa pampublikong BitTorrent network (DHT), na sinasalihan nito sa pamamagitan ng dht.transmissionbt.com.
- Hindi gumagamit ng DHT ang mga pribadong torrent. Itinatago sa folder na FluxLocal ang mga kamakailang DHT address. Kung i-on mo ang patuloy na pagbabahagi, ina-upload ang natapos na torrent hanggang maabot ang ratio na pinili mo, hanggang 24 na oras o hanggang isara mo ang app. Kung hindi ka kailanman gumagamit ng torrent o magnet link, wala sa mga koneksyong ito ang nangyayari.

## 5. Mga serbisyong pinili mong gamitin

- Kapag pumipili ng mga file mula sa link, hinihingi ang listahan ng file sa GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain, o sa server na inilagay mo.
- Kapag inaalis ang mga bahaging may sponsor, ipinapadala sa sponsor.ajay.app ang unang apat na character ng fingerprint (SHA-256) ng ID ng video sa YouTube. Hinahanap ng app ang video mo sa mismong Mac mo.
- Kinokontak ng mga subscription ang bawat address na sinubscribe mo nang isang beses kada oras habang bukas ang app.
- Kung i-on mo ang pampublikong listahan ng tracker, dina-download ito mula sa GitHub nang isang beses kada araw. Hindi ito ginagamit ng mga pribadong torrent.
- Kung i-on mo ang pagsuri ng bersyon, tinatanong ng app sa GitHub ang numero ng pinakabagong bersyon nang isang beses kada araw.
- Puwedeng kumontak ang mga plug-in sa mga site na idineklara nila. Ipinapakita ng app ang mga site na ito bago ka magdagdag ng plug-in.

## 6. Telepono, command line, at mga AI assistant

- Naka-off ang lahat ng ito sa simula. Sa Mac na ito lang gumagana ang command line at ang aria2 interface. Ang Mac mo mismo ang nagbibigay ng pahina para sa telepono sa lokal mong network, hindi sa pamamagitan ng ibang server.
- May lagda pero hindi naka-encrypt ang mga request ng telepono, kaya maaaring makita ng iba sa parehong network ang mga pangalan ng file at link. Nasa folder na FluxLocal ang mga key, at puwede mong bawiin ang access ng lahat ng telepono anumang oras.
- Makikita ng AI assistant na ikinokonekta mo ang listahan ng download mo. Umiiral ang patakaran sa privacy ng nagbibigay nito sa kung ano ang gagawin nito rito.

## 7. Ang iyong mga karapatan

- Binibigyan ka ng mga batas sa privacy ng mga karapatan sa personal mong data, gaya ng pagtingin, pagtatama, pagbura, at paglilipat nito, o pagtutol sa paggamit o pagbebenta nito. Halimbawa nito ang GDPR sa European Union at United Kingdom, CCPA sa California, LGPD sa Brazil, PIPL sa China, APPI sa Japan, PIPA sa South Korea, at DPDP Act sa India.
- Walang hawak na data tungkol sa iyo ang may-akda at hindi siya gumagawa ng mga automated na desisyon tungkol sa iyo. Ikaw mismo ang makakakita, makakabago, makakakopya, at makakabura ng lahat sa Mac mo, nang hindi nagpapaalam kaninuman. Wala ring kinokolektang data mula sa mga bata.
- Para sa data na hawak ng site o serbisyong ginamit mo, makipag-ugnayan sa site o serbisyong iyon. Puwede ka ring magreklamo sa awtoridad sa proteksyon ng data sa lugar kung saan ka nakatira.

## 8. Pagbura ng data mo

1. Alisin ang mga naka-save na account sa Mga Opsyon → Mga Login sa Site. Kasamang mabubura ang mga password nila sa keychain.
2. Alisin ang extension sa pahina ng mga extension ng browser mo.
3. Isara at burahin ang app, saka burahin ang folder na FluxLocal.

Hindi maaapektuhan ang mga file na na-download mo.

## 9. GitHub at mga pagbabago

- Kung ida-download mo ang app mula sa GitHub o susulat ka sa proyekto roon, umiiral ang patakaran sa privacy ng GitHub. Pampubliko ang ipo-post mo roon, kaya huwag magsama ng mga pribadong link at password.
- Kung magbago nang mahalaga ang patakarang ito, hihilingin ng bagong bersyon ng app na basahin mo ulit ito. Kung magkaiba ang isang salin at ang tekstong Ingles, ang tekstong Ingles ang umiiral, maliban kung iba ang sinasabi ng batas sa lugar kung saan ka nakatira.
