<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Bezplatný správce stahování pro Mac.**<br>Ukládejte videa z webu ve zvolené kvalitě a navazujte ve velkých stahováních tam, kde skončila.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Co s ním můžete dělat](#use) · [Instalace Mac Download Manager](#install) · [Funkce](#features) · [Omezení](#limits) · [Dokumentace](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · **Čeština** · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Uložte si video, na které se díváte">

<sub>Nahráno v aplikaci s ukázkovým filmem. Samotné stahování je zrychlené.</sub>

</div>

<a id="use"></a>

## Co s ním můžete dělat

### Uložte si video, na které se díváte

Přehrajte ho, klikněte na tlačítko na přehrávači a vyberte kvalitu.

### Dokončete velká stahování bez začínání od začátku

Vypadla Wi-Fi nebo se Mac uspal? Aplikace sama pokračuje. Můžete také stahování pozastavit a vrátit se později. Když odkaz vyprší, vložte nový a pokračujte ze stejného místa.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Dokončete velká stahování bez začínání od začátku">

</div>

### Další nápady

- **Uložte si vše ze stránky.** Vypíše obrázky, videa a soubory a vy zaškrtnete ty, které chcete.
- **Sledujte podcast, kanál nebo playlist.** Stačí jednou nastavit odběr a novinky se stahují, když je aplikace otevřená.
- **Stahujte přes noc.** Zařaďte vše do fronty a nastavte čas začátku. Mac se pak může vypnout.
- **Nechte si jen zvuk nebo jednu scénu.** Uloží M4A nebo MP3, vystřihne úseky a vytvoří titulky z řeči.
- **Vybírejte soubory z GitHubu, Hugging Face nebo Google Drive.** Vložte odkaz a zaškrtněte ty, které chcete.
- **Použijte telefon nebo asistenta AI.** Oba mohou přidávat stahování.

<a id="install"></a>

## Instalace Mac Download Manager

Vyžaduje Mac s čipem Apple (M1 nebo novějším) a macOS 14 nebo novější.

### Terminál

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Skript stáhne nejnovější verzi, ověří její SHA-256 a nainstaluje ji. Při aktualizaci aplikaci ukončete a spusťte stejný řádek znovu. Tento způsob obvykle přeskočí kontrolu, kterou macOS provádí u stažených aplikací, proto si můžete nejdřív přečíst [install.sh](../../install.sh).

### Obraz disku

1. [Obraz disku (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Přetáhněte Mac Download Manager do složky „**Aplikace**“.
3. Otevřete Mac Download Manager ze složky „**Aplikace**“. macOS oznámí, že nemůže ověřit vývojáře. Klikněte na „**Hotovo**“.
4. Otevřete „**Nastavení systému**“ → „**Soukromí a zabezpečení**“, sjeďte dolů k Mac Download Manager a klikněte na „**Přesto otevřít**“. Stačí to udělat jednou.
5. Vyberte jazyk, přečtěte si podmínky a přijměte je.

### Připojit prohlížeč

Podle kroků ve Mac Download Manager připojte Chrome:

1. Otevřete Chrome, vložte chrome://extensions do adresního řádku a stiskněte Return.
2. Vpravo nahoře na stránce zapněte „Režim pro vývojáře“ a nechte ho zapnutý.
3. Přetáhněte složku Mac Download Manager Extension z Finderu na tuto stránku.

<a id="features"></a>

## Funkce

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-cs-dark.webp">
  <img src="images/main-cs.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rychlý.** Rozděluje velké soubory na části a používá až 32 připojení na soubor.
- **Stahování:** více adres pro jeden soubor, fronty a plánovač, hromadné a číslované odkazy, Metalink, BitTorrent a odkazy magnet, součty MD5 a SHA.
- **Zdroje:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, stahování webů a zásuvné moduly.
- **Video a zvuk:** nahrávání přenosů HLS, úryvky, titulky, playlisty, M4A a MP3, komprese HEVC, GIF a titulky z řeči přímo na Macu (macOS 26 nebo novější).
- **Uspořádání a automatizace:** kategorie, automatické názvy, pravidla pro weby, rozbalování, hledání duplicit, odběry, rychlostní limity podle hodin, zkratky a záloha nastavení.
- **Ovládání:** telefon, příkazový řádek, asistenti AI (MCP) a skripty pro aria2. Ve výchozím stavu je vše vypnuté.
- **Soukromý.** Bez účtu, reklam a sledování používání. Rozšíření nečte cookies.

<a id="limits"></a>

## Omezení

- Obsah chráněný DRM, například Netflix a Spotify, není podporován. Aplikace neobchází platby, přihlášení ani ověření člověka.
- Weby se často mění, takže nebudou fungovat všechny. Aplikace byla zatím vyzkoušena na jednom Macu a překlady nezkontrolovali rodilí mluvčí.

<a id="documentation"></a>

## Dokumentace

Podrobné návody jsou v angličtině a čínštině:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licence

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Zdarma pouze pro nekomerční použití. Není dovoleno aplikaci prodávat, účtovat si za přístup ani ji vložit do placeného produktu. Při sdílení zachovejte Required Notice ze souboru LICENSE.

Stahujte jen obsah, který vám patří nebo který smíte stahovat. Software se poskytuje tak, jak je, bez záruky. Projekt není spojen s Apple Inc. Mac a macOS jsou ochranné známky společnosti Apple Inc.

[Podmínky použití](../legal/TERMS.cs.md) · [Zásady ochrany soukromí](../legal/PRIVACY.cs.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
