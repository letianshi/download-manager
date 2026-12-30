<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Download Manager <sub>for macOS</sub>

**En gratis hämtningshanterare för Mac.**<br>Spara webbvideor i den kvalitet du väljer och fortsätt stora hämtningar där de stannade.

<a href="https://github.com/letianshi/download-manager/releases/latest"><img src="../images/buttons/download-sv.webp" height="60" alt="Hämta för Mac"></a>

[![Release](https://img.shields.io/github/v/release/letianshi/download-manager?label=release&color=1f6feb)](https://github.com/letianshi/download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon, Intel](https://img.shields.io/badge/Mac-Apple%20silicon%20%7C%20Intel-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

<details>
<summary>🌐 English · 简体中文 · Español · العربية · 日本語 · +27</summary>

<br>

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · **Svenska** · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

</details>

<img src="../images/demo-video-en.gif" width="900" alt="Spara videon du tittar på">

<sub>Inspelat i appen med en exempelfilm. Själva hämtningen är uppsnabbad.</sub>

<table>
<tr>
<td align="center" valign="top" width="25%"><img src="../images/number-connections.svg" height="48" alt="32"><br>anslutningar för en enda fil</td>
<td align="center" valign="top" width="25%"><img src="../images/number-accounts.svg" height="48" alt="0"><br>konton, annonser och spårare</td>
<td align="center" valign="top" width="25%"><img src="../images/number-languages.svg" height="48" alt="32"><br>språk</td>
<td align="center" valign="top" width="25%"><img src="../images/number-price.svg" height="48" alt="0"><br><b>Gratis</b><br>för icke-kommersiell användning</td>
</tr>
</table>

[Det här kan du göra](#use) · [Installera Download Manager](#install) · [Funktioner](#features) · [Begränsningar](#limits) · [Vanliga frågor](#faq) · [Dokumentation](#documentation)

</div>

<a id="use"></a>

## Det här kan du göra

### Spara videon du tittar på

Spela upp den, klicka på knappen på spelaren och välj kvalitet.

### Bli klar med stora hämtningar utan att börja om

Försvann Wi-Fi eller gick Mac-datorn i vila? Appen fortsätter av sig själv. Du kan också pausa och komma tillbaka senare. Om en länk har gått ut klistrar du in en ny och fortsätter från samma ställe.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Bli klar med stora hämtningar utan att börja om">

</div>

### Fler idéer

- **Behåll allt på en sida.** Visar sidans bilder, videor och filer så att du kan bocka för dem du vill ha.
- **Följ en podd, kanal eller spellista.** Prenumerera en gång, så hämtas nya avsnitt medan appen är öppen.
- **Hämta under natten.** Lägg allt i kö och ange en starttid. Mac-datorn kan stängas av när det är klart.
- **Behåll bara ljudet eller en scen.** Sparar M4A eller MP3, klipper ut avsnitt och gör undertexter av tal.
- **Välj filer från GitHub, Hugging Face eller Google Drive.** Klistra in länken och bocka för dem du vill ha.
- **Använd telefonen eller en AI-assistent.** Båda kan lägga till hämtningar.
- **Låt en NAS göra jobbet.** Installera den lilla servern där. Din Mac eller telefon skickar länkarna, och den fortsätter även när datorn är avstängd.

<a id="look"></a>

## Så ser den ut

<table>
<tr>
<td width="50%" valign="top"><img src="../images/progress-en.webp" alt=""><br><b>Se alla anslutningar</b>, med hastighet och återstående tid</td>
<td width="50%" valign="top"><img src="../images/video-en.webp" alt=""><br><b>Välj kvalitet</b> direkt på videon</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/pick-en.webp" alt=""><br><b>Hämta bara filerna du behöver</b> från GitHub, Hugging Face med flera</td>
<td width="50%" valign="top"><img src="../images/feeds-en.webp" alt=""><br><b>Följ poddar och kanaler</b> och få nya avsnitt automatiskt</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/phone-en.webp" alt=""><br><b>Skicka länkar från telefonen</b> över ditt eget wifi</td>
<td width="50%" valign="top"><img src="../images/stats-en.webp" alt=""><br><b>Se vad du har hämtat</b>, med uppgifter som bara finns på din Mac</td>
</tr>
</table>

<a id="install"></a>

## Installera Download Manager

Kräver macOS 14 eller senare. Det finns en version för Apple-chip (M1 eller senare) och en för Intel.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/download-manager/raw/main/install.sh | bash
```

Skriptet hämtar den senaste versionen, kontrollerar SHA-256 och installerar den. Avsluta appen och kör samma rad igen för att uppdatera. Metoden hoppar oftast över kontrollen som macOS gör av hämtade appar, så läs gärna [install.sh](../../install.sh) först.

### Skivavbild

1. [Skivavbild (.dmg)](https://github.com/letianshi/download-manager/releases/latest)
2. Dra Download Manager till mappen ”**Appar**”.
3. Öppna Download Manager från ”**Appar**”. macOS meddelar att utvecklaren inte kan verifieras. Klicka på ”**Klar**”.
4. Öppna ”**Systeminställningar**” → ”**Integritet och säkerhet**”, rulla ned till Download Manager och klicka på ”**Öppna ändå**”. Det behövs bara en gång.
5. Välj språk och läs och godkänn villkoren.

### Anslut en webbläsare

Följ stegen i Download Manager för att ansluta Chrome:

1. Öppna Chrome, klistra in chrome://extensions i adressfältet och tryck på retur.
2. Slå på ”Programmerarläge” uppe till höger på sidan och låt det vara på.
3. Dra mappen Download Manager Extension från Finder till sidan.

<a id="features"></a>

## Funktioner

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-sv-dark.webp">
  <img src="images/main-sv.webp" width="900" alt="Download Manager">
</picture>

</div>

- **Snabb.** Delar upp stora filer i segment, med upp till 32 anslutningar per fil.
- **Hämtning:** flera adresser till en fil, köer och schemaläggare, flera och numrerade länkar, Metalink, BitTorrent och magnetlänkar, MD5- och SHA-kontroll.
- **Källor:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, webbplatshämtare och insticksprogram.
- **Video och ljud:** inspelning av HLS/DASH-sändningar, klipp, undertexter, spellistor, M4A och MP3, HEVC-komprimering, GIF och undertexter från tal på din Mac (macOS 26 eller senare).
- **Ordning och automatisering:** kategorier, automatiska namn, webbplatsregler, uppackning, dubblettsökning, prenumerationer, hastighetsgränser efter klockslag, genvägar och säkerhetskopia av inställningar.
- **Styrning:** telefon, kommandorad, AI-assistenter (MCP) och aria2-skript. Allt är avstängt från början.
- **Dessutom:** utbyta filer med enheter i närheten (LocalSend), hämta bildgallerier, plocka enstaka filer ur en ZIP på nätet, översätta undertexter på din Mac (macOS 15 eller senare), dela upp videor efter kapitel, skapa torrenter och hämta enbart via VPN.
- Väntar på kommande livesändningar, slår ihop flera klipp, anpassar en video till en storlek och sparar låttexter, beskrivningar och info för mediebibliotek.
- Använder flera nätverk samtidigt, schemalägger köer efter veckodag, begränsar hämtningar per webbplats och skickar ett meddelande när det är klart.
- **Privat.** Inget konto, inga annonser och ingen användningsanalys. Tillägget läser inte kakor.

<a id="limits"></a>

## Begränsningar

- Innehåll med DRM, som Netflix och Spotify, stöds inte. Appen kringgår inte betalning, inloggning eller mänsklig verifiering.
- Webbplatser ändras ofta, så alla fungerar inte. Appen har hittills testats på en Mac, och översättningarna har inte granskats av modersmålstalare.
- Intel-versionen har ännu inte provats på en Intel-Mac.

<a id="faq"></a>

## Vanliga frågor

<details>
<summary><b>Är den verkligen gratis?</b></summary>

Ja, för icke-kommersiell användning. Det finns ingen provperiod, aktiveringskod eller något konto.

</details>

<details>
<summary><b>Varför varnar macOS mig?</b></summary>

Appen är inte notariserad av Apple, eftersom det kräver ett betalt utvecklarkonto. Källkoden är offentlig och varje version har en kontrollsumma.

</details>

<details>
<summary><b>Fungerar den med alla webbplatser?</b></summary>

Nej. Webbplatser ändras ofta, och skyddat innehåll som det från Netflix och Spotify stöds inte.

</details>

<details>
<summary><b>Får jag hämta vilken video som helst?</b></summary>

Nej. Spara bara det som är ditt, det du har tillstånd att spara eller det lagen tillåter. Webbplatsens villkor gäller också.

</details>

<details>
<summary><b>Hur tar jag bort den?</b></summary>

Ta bort webbläsartillägget, radera appen och därefter mappen Library/Application Support/FluxLocal.

</details>

<a id="documentation"></a>

## Dokumentation

De utförliga guiderna finns på engelska och kinesiska:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Server for a NAS](../server.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)
- [Contributing](../../CONTRIBUTING.md)
- [Security](../../SECURITY.md)

<a id="license"></a>

## Licens

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratis endast för icke-kommersiellt bruk. Det är inte tillåtet att sälja den, ta betalt för åtkomst eller lägga den i en betald produkt. Behåll Required Notice från LICENSE när du delar den.

Hämta bara innehåll som är ditt eller som du får hämta. Programvaran ges i befintligt skick utan garanti. Projektet är inte knutet till Apple Inc. Mac och macOS är varumärken som tillhör Apple Inc.

[Användarvillkor](../legal/TERMS.sv.md) · [Integritetspolicy](../legal/PRIVACY.sv.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
