<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

En hämtningshanterare för macOS med flera anslutningar per fil.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Installera Mac Download Manager](#install) · [Funktioner](#features) · [Begränsningar](#limits) · [Dokumentation](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · **Svenska** · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-sv-dark.webp">
  <img src="images/main-sv.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Snabb.** Delar upp stora filer i segment, med upp till 32 anslutningar per fil.
- **Tål avbrott.** Fortsätter efter nätavbrott eller vila. Har en länk gått ut anger du en ny. Innan delarna sätts ihop kontrolleras att filen inte har ändrats.
- **Arbetar med webbläsaren.** Tar över hämtningar från Chrome och låter dig välja videokvalitet direkt på sidan.
- **Privat.** Inget konto, inga annonser och ingen användningsanalys. Tillägget läser inte kakor.

<a id="install"></a>

## Installera Mac Download Manager

Kräver en Mac med Apple-chip (M1 eller senare) och macOS 14 eller senare.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Skriptet hämtar den senaste versionen, kontrollerar SHA-256 och installerar den. Avsluta appen och kör samma rad igen för att uppdatera. Metoden hoppar oftast över kontrollen som macOS gör av hämtade appar, så läs gärna [install.sh](../../install.sh) först.

### Skivavbild

1. [Skivavbild (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Dra Mac Download Manager till mappen ”**Appar**”.
3. Öppna Mac Download Manager från ”**Appar**”. macOS meddelar att utvecklaren inte kan verifieras. Klicka på ”**Klar**”.
4. Öppna ”**Systeminställningar**” → ”**Integritet och säkerhet**”, rulla ned till Mac Download Manager och klicka på ”**Öppna ändå**”. Det behövs bara en gång.
5. Välj språk och läs och godkänn villkoren.

### Anslut en webbläsare

Följ stegen i Mac Download Manager för att ansluta Chrome:

1. Öppna Chrome, klistra in chrome://extensions i adressfältet och tryck på retur.
2. Slå på ”Programmerarläge” uppe till höger på sidan och låt det vara på.
3. Dra mappen Mac Download Manager Extension från Finder till sidan.

<a id="features"></a>

## Funktioner

- **Hämtning:** flera adresser till en fil, köer och schemaläggare, flera och numrerade länkar, Metalink, BitTorrent och magnetlänkar, MD5- och SHA-kontroll.
- **Källor:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, webbplatshämtare och insticksprogram.
- **Video och ljud:** inspelning av HLS-sändningar, klipp, undertexter, spellistor, M4A och MP3, HEVC-komprimering, GIF och undertexter från tal på din Mac (macOS 26 eller senare).
- **Ordning och automatisering:** kategorier, automatiska namn, webbplatsregler, uppackning, dubblettsökning, prenumerationer, hastighetsgränser efter klockslag, genvägar och säkerhetskopia av inställningar.
- **Styrning:** telefon, kommandorad, AI-assistenter (MCP) och aria2-skript. Allt är avstängt från början.

<a id="limits"></a>

## Begränsningar

- Innehåll med DRM, som Netflix och Spotify, stöds inte. Appen kringgår inte betalning, inloggning eller mänsklig verifiering.
- Webbplatser ändras ofta, så alla fungerar inte. Appen har hittills testats på en Mac, och översättningarna har inte granskats av modersmålstalare.

<a id="documentation"></a>

## Dokumentation

De utförliga guiderna finns på engelska och kinesiska:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licens

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratis endast för icke-kommersiellt bruk. Det är inte tillåtet att sälja den, ta betalt för åtkomst eller lägga den i en betald produkt. Behåll Required Notice från LICENSE när du delar den.

Hämta bara innehåll som är ditt eller som du får hämta. Programvaran ges i befintligt skick utan garanti. Projektet är inte knutet till Apple Inc. Mac och macOS är varumärken som tillhör Apple Inc.

[Användarvillkor](../../TERMS.md) · [Integritetspolicy](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
