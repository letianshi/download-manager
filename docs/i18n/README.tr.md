<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Mac için ücretsiz bir indirme yöneticisi.**<br>Web videolarını seçtiğiniz kalitede kaydedin, büyük indirmeleri kaldıkları yerden sürdürün.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Neler yapabilirsiniz](#use) · [Mac Download Manager’ı yükleyin](#install) · [Özellikler](#features) · [Sınırlar](#limits) · [Belgeler](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · **Türkçe** · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="İzlediğiniz videoyu kaydedin">

<sub>Uygulamada örnek bir filmle kaydedildi. İndirme bölümü hızlandırılmıştır.</sub>

</div>

<a id="use"></a>

## Neler yapabilirsiniz

### İzlediğiniz videoyu kaydedin

Videoyu oynatın, oynatıcıdaki düğmeye tıklayın ve kaliteyi seçin.

### Büyük indirmeleri baştan başlamadan bitirin

Wi-Fi koptu veya Mac uykuya mı geçti? Uygulama kendiliğinden devam eder. Duraklatıp sonra da dönebilirsiniz. Bağlantının süresi dolduysa yenisini yapıştırıp aynı noktadan sürdürün.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Büyük indirmeleri baştan başlamadan bitirin">

</div>

### Başka fikirler

- **Bir sayfadaki her şeyi saklayın.** Sayfadaki görselleri, videoları ve dosyaları listeler, siz istediklerinizi işaretlersiniz.
- **Bir podcast’i, kanalı veya oynatma listesini takip edin.** Bir kez abone olun, uygulama açıkken yeni bölümler indirilsin.
- **Gece indirin.** Hepsini kuyruğa ekleyip başlangıç saati belirleyin. Bitince Mac kapanabilir.
- **Yalnızca sesi veya tek bir sahneyi saklayın.** M4A veya MP3 olarak kaydeder, bölüm keser ve konuşmadan altyazı oluşturur.
- **GitHub, Hugging Face veya Google Drive’dan dosya seçin.** Bağlantıyı yapıştırıp istediklerinizi işaretleyin.
- **Telefonunuzu veya bir yapay zekâ asistanını kullanın.** İkisi de indirme ekleyebilir.

<a id="install"></a>

## Mac Download Manager’ı yükleyin

Apple çipli bir Mac (M1 veya sonrası) ve macOS 14 veya sonrası gerekir.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Betik en yeni sürümü indirir, SHA-256 değerini denetler ve kurar. Güncellemek için uygulamadan çıkıp aynı satırı yeniden çalıştırın. Bu yöntem genellikle macOS’in indirilen uygulamalara yaptığı denetimi atlar, bu yüzden önce [install.sh](../../install.sh) dosyasını okuyabilirsiniz.

### Disk görüntüsü

1. [Disk görüntüsü (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager’ı “**Uygulamalar**” klasörüne sürükleyin.
3. Mac Download Manager’ı “**Uygulamalar**” klasöründen açın. macOS geliştiricinin doğrulanamadığını bildirir. “**Bitti**” düğmesine tıklayın.
4. “**Sistem Ayarları**” → “**Gizlilik ve Güvenlik**” bölümünü açın, aşağı kaydırıp Mac Download Manager’ı bulun ve “**Yine de Aç**” düğmesine tıklayın. Bunu yalnızca bir kez yaparsınız.
5. Dilinizi seçin, koşulları okuyup kabul edin.

### Tarayıcı bağla

Chrome’u bağlamak için Mac Download Manager’daki adımları izleyin:

1. Chrome’u açın, adres çubuğuna chrome://extensions yapıştırın ve Return tuşuna basın.
2. Sayfanın sağ üstündeki “Geliştirici modu”nu açın ve açık bırakın.
3. Mac Download Manager Extension klasörünü Finder’dan bu sayfaya sürükleyin.

<a id="features"></a>

## Özellikler

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-tr-dark.webp">
  <img src="images/main-tr.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Hızlı.** Büyük dosyaları parçalara böler, dosya başına en fazla 32 bağlantı kullanır.
- **İndirme:** bir dosya için birden çok adres, kuyruklar ve zamanlayıcı, toplu ve numaralı bağlantılar, Metalink, BitTorrent ve magnet bağlantıları, MD5 ve SHA denetimi.
- **Kaynaklar:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, site yakalayıcı ve eklentiler.
- **Video ve ses:** HLS canlı yayın kaydı, kesitler, altyazılar, oynatma listeleri, M4A ve MP3, HEVC sıkıştırma, GIF ve Mac’inizde konuşmadan altyazı (macOS 26 veya sonrası).
- **Düzen ve otomasyon:** kategoriler, otomatik adlar, site kuralları, arşiv açma, yinelenen dosyaları bulma, abonelikler, saate göre hız sınırı, kestirmeler ve ayar yedeği.
- **Denetim:** telefon, komut satırı, yapay zekâ asistanları (MCP) ve aria2 betikleri. Başlangıçta hepsi kapalıdır.
- **Gizliliğe saygılı.** Hesap, reklam ve kullanım analizi yoktur. Uzantı çerezleri okumaz.

<a id="limits"></a>

## Sınırlar

- Netflix ve Spotify gibi DRM korumalı içerikler desteklenmez. Uygulama ödeme, oturum açma veya insan doğrulamasını aşmaz.
- Siteler sık değişir, bu yüzden hepsi çalışmaz. Uygulama şimdiye kadar tek bir Mac’te denendi ve çevirileri ana dili konuşanlar gözden geçirmedi.

<a id="documentation"></a>

## Belgeler

Ayrıntılı kılavuzlar İngilizce ve Çincedir:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Lisans

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Yalnızca ticari olmayan kullanım için ücretsizdir. Satmak, erişim için ücret almak veya ücretli bir ürüne eklemek yasaktır. Paylaşırken LICENSE içindeki Required Notice bölümünü koruyun.

Yalnızca size ait olan veya indirmenize izin verilen içerikleri indirin. Yazılım olduğu gibi, garantisiz sunulur. Bu proje Apple Inc. ile bağlantılı değildir. Mac ve macOS, Apple Inc. ticari markalarıdır.

[Kullanım koşulları](../legal/TERMS.tr.md) · [Gizlilik politikası](../legal/PRIVACY.tr.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
