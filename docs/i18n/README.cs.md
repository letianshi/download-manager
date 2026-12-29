<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Správce stahování pro macOS s více připojeními na soubor.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Instalace Mac Download Manager](#install) · [Funkce](#features) · [Omezení](#limits) · [Dokumentace](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · **Čeština** · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-cs-dark.webp">
  <img src="images/main-cs.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rychlý.** Rozděluje velké soubory na části a používá až 32 připojení na soubor.
- **Odolný proti výpadkům.** Pokračuje po výpadku sítě i po uspání. Když odkaz vyprší, zadejte nový a pokračujte. Před spojením částí ověří, že se soubor nezměnil.
- **Spolupracuje s prohlížečem.** Přebírá stahování z Chromu a kvalitu videa vyberete přímo na stránce.
- **Soukromý.** Bez účtu, reklam a sledování používání. Rozšíření nečte cookies.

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

- **Stahování:** více adres pro jeden soubor, fronty a plánovač, hromadné a číslované odkazy, Metalink, BitTorrent a odkazy magnet, součty MD5 a SHA.
- **Zdroje:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, stahování webů a zásuvné moduly.
- **Video a zvuk:** nahrávání přenosů HLS, úryvky, titulky, playlisty, M4A a MP3, komprese HEVC, GIF a titulky z řeči přímo na Macu (macOS 26 nebo novější).
- **Uspořádání a automatizace:** kategorie, automatické názvy, pravidla pro weby, rozbalování, hledání duplicit, odběry, rychlostní limity podle hodin, zkratky a záloha nastavení.
- **Ovládání:** telefon, příkazový řádek, asistenti AI (MCP) a skripty pro aria2. Ve výchozím stavu je vše vypnuté.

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

[Podmínky použití](../../TERMS.md) · [Zásady ochrany soukromí](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
