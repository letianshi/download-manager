<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Letöltéskezelő macOS-re, fájlonként több kapcsolattal.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[A Mac Download Manager telepítése](#install) · [Funkciók](#features) · [Korlátok](#limits) · [Dokumentáció](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · **Magyar** · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-hu-dark.webp">
  <img src="images/main-hu.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Gyors.** Részekre bontja a nagy fájlokat, fájlonként legfeljebb 32 kapcsolattal.
- **Bírja a megszakításokat.** Hálózatkiesés vagy alvás után folytatja. Ha egy link lejár, adjon meg újat, és haladhat tovább. Összefűzés előtt ellenőrzi, hogy a fájl nem változott-e.
- **Együttműködik a böngészővel.** Átveszi a Chrome letöltéseit, a videó minőségét pedig közvetlenül az oldalon választhatja ki.
- **Magánszféra.** Nincs fiók, reklám és használatelemzés. A bővítmény nem olvassa a sütiket.

<a id="install"></a>

## A Mac Download Manager telepítése

Apple chipes Mac (M1 vagy újabb) és macOS 14 vagy újabb szükséges.

### Terminál

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

A szkript letölti a legújabb verziót, ellenőrzi az SHA-256 értékét, majd telepíti. Frissítéshez lépjen ki az appból, és futtassa újra ugyanazt a sort. Ez a mód általában kihagyja a macOS ellenőrzését a letöltött appoknál, ezért előtte elolvashatja az [install.sh](../../install.sh) fájlt.

### Lemezkép

1. [Lemezkép (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Húzza a Mac Download Managert az „**Alkalmazások**” mappába.
3. Nyissa meg a Mac Download Managert az „**Alkalmazások**” mappából. A macOS jelzi, hogy a fejlesztő nem ellenőrizhető. Kattintson a „**Kész**” gombra.
4. Nyissa meg: „**Rendszerbeállítások**” → „**Adatvédelem és biztonság**”, görgessen le a Mac Download Managerig, és kattintson a „**Megnyitás mindenképp**” gombra. Ezt csak egyszer kell megtenni.
5. Válasszon nyelvet, majd olvassa el és fogadja el a feltételeket.

### Böngésző csatlakoztatása

Kövesse a Mac Download Manager lépéseit a Chrome csatlakoztatásához:

1. Nyissa meg a Chrome-ot, illessze be a címsorba: chrome://extensions, majd nyomja meg a Return billentyűt.
2. Az oldal jobb felső részén kapcsolja be a „Fejlesztői mód” lehetőséget, és hagyja bekapcsolva.
3. Húzza a Mac Download Manager Extension mappát a Finderből az oldalra.

<a id="features"></a>

## Funkciók

- **Letöltés:** több cím egy fájlhoz, várólisták és ütemező, kötegelt és számozott linkek, Metalink, BitTorrent és magnet linkek, MD5- és SHA-ellenőrzés.
- **Források:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, webhelyletöltő és beépülő modulok.
- **Videó és hang:** HLS élő adás rögzítése, kivágás, feliratok, lejátszási listák, M4A és MP3, HEVC-tömörítés, GIF, valamint feliratok beszédből a Macen (macOS 26 vagy újabb).
- **Rendezés és automatizálás:** kategóriák, automatikus nevek, webhelyszabályok, kicsomagolás, duplikátumok keresése, feliratkozások, időszakos sebességkorlát, parancsok és a beállítások mentése.
- **Vezérlés:** telefon, parancssor, MI-asszisztensek (MCP) és aria2-szkriptek. Alapból minden ki van kapcsolva.

<a id="limits"></a>

## Korlátok

- A DRM-mel védett tartalom, például a Netflix és a Spotify, nem támogatott. Az app nem kerül meg fizetést, bejelentkezést vagy emberi ellenőrzést.
- A webhelyek gyakran változnak, ezért nem mindegyik működik. Az appot eddig egyetlen Macen próbáltuk ki, a fordításokat pedig nem nézték át anyanyelvi beszélők.

<a id="documentation"></a>

## Dokumentáció

A részletes útmutatók angolul és kínaiul érhetők el:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licenc

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Csak nem kereskedelmi célra ingyenes. Tilos eladni, a hozzáférésért pénzt kérni vagy fizetős termékbe tenni. Megosztáskor tartsa meg a LICENSE fájl Required Notice részét.

Csak olyan tartalmat töltsön le, amely az Öné, vagy amelyet szabad letöltenie. A szoftver garancia nélkül, jelen állapotában érhető el. A projekt nem áll kapcsolatban az Apple Inc. céggel. A Mac és a macOS az Apple Inc. védjegye.

[Használati feltételek](../../TERMS.md) · [Adatvédelmi irányelvek](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
