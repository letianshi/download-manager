<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Un gestore di download gratuito per Mac.**<br>Salva i video del web nella qualità che preferisci e riprendi i download grandi da dove si erano fermati.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Che cosa puoi fare](#use) · [Installa Mac Download Manager](#install) · [Funzioni](#features) · [Limiti](#limits) · [Documentazione](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Italiano** · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Salva il video che stai guardando">

<sub>Registrato nell’app con un filmato di esempio. Il download è accelerato.</sub>

</div>

<a id="use"></a>

## Che cosa puoi fare

### Salva il video che stai guardando

Avvialo, fai clic sul pulsante nel lettore e scegli la qualità.

### Completa i download grandi senza ricominciare

È caduto il Wi-Fi o il Mac è andato in stop? L’app continua da sola. Puoi anche mettere in pausa e tornare più tardi. Se un link è scaduto, incollane uno nuovo e riprendi dallo stesso punto.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Completa i download grandi senza ricominciare">

</div>

### Altre idee

- **Tieni tutto ciò che c’è in una pagina.** Elenca immagini, video e file, così spunti quelli che vuoi.
- **Segui un podcast, un canale o una playlist.** Abbonati una volta: le novità si scaricano mentre l’app è aperta.
- **Scarica di notte.** Metti tutto in coda e imposta un orario di inizio. Alla fine il Mac può spegnersi.
- **Tieni solo l’audio o una scena.** Salva in M4A o MP3, ritaglia clip e crea sottotitoli dal parlato.
- **Scegli file da GitHub, Hugging Face o Google Drive.** Incolla il link e spunta quelli che vuoi.
- **Usa il telefono o un assistente IA.** Entrambi possono aggiungere download.

<a id="install"></a>

## Installa Mac Download Manager

Richiede un Mac con chip Apple (M1 o successivo) e macOS 14 o successivo.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Lo script scarica l’ultima versione, ne verifica lo SHA-256 e la installa. Per aggiornare, esci dall’app ed esegui di nuovo la stessa riga. Di solito questo metodo salta il controllo di macOS sulle app scaricate, quindi puoi leggere prima [install.sh](../../install.sh).

### Immagine disco

1. [Immagine disco (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Trascina Mac Download Manager nella cartella “**Applicazioni**”.
3. Apri Mac Download Manager da “**Applicazioni**”. macOS avvisa che non può verificare lo sviluppatore. Fai clic su “**Fine**”.
4. Apri “**Impostazioni di Sistema**” → “**Privacy e sicurezza**”, scorri fino a Mac Download Manager e fai clic su “**Apri comunque**”. Va fatto una sola volta.
5. Scegli la lingua, poi leggi e accetta i termini.

### Collega un browser

Segui i passaggi in Mac Download Manager per collegare Chrome:

1. Apri Chrome, incolla chrome://extensions nella barra degli indirizzi e premi Invio.
2. Attiva la “Modalità sviluppatore” in alto a destra nella pagina e lasciala attiva.
3. Trascina la cartella Mac Download Manager Extension dal Finder su quella pagina.

<a id="features"></a>

## Funzioni

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-it-dark.webp">
  <img src="images/main-it.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Veloce.** Divide i file grandi in segmenti, con un massimo di 32 connessioni per file.
- **Download:** più indirizzi per un file, code e pianificazione, link in blocco e numerati, Metalink, BitTorrent e link magnet, checksum MD5 e SHA.
- **Fonti:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, cattura di siti e plug-in.
- **Video e audio:** registrazione di dirette HLS, ritagli, sottotitoli, playlist, M4A e MP3, compressione HEVC, GIF e sottotitoli dal parlato sul tuo Mac (macOS 26 o successivo).
- **Organizzazione e automazione:** categorie, nomi automatici, regole per sito, estrazione di archivi, ricerca di duplicati, abbonamenti, limiti di velocità a orario, comandi rapidi e copia delle impostazioni.
- **Controllo:** telefono, riga di comando, assistenti IA (MCP) e script aria2. All’inizio è tutto disattivato.
- **Riservato.** Nessun account, nessuna pubblicità, nessuna analisi d’uso. L’estensione non legge i cookie.

<a id="limits"></a>

## Limiti

- I contenuti protetti da DRM, come Netflix e Spotify, non sono supportati. L’app non aggira pagamenti, accessi o verifiche umane.
- I siti cambiano spesso e non tutti funzioneranno. Finora l’app è stata provata su un solo Mac e le traduzioni non sono state riviste da madrelingua.

<a id="documentation"></a>

## Documentazione

Le guide dettagliate sono in inglese e cinese:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licenza

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratis solo per uso non commerciale. Non è consentito venderla, far pagare l’accesso o inserirla in un prodotto a pagamento. Quando la condividi, conserva il Required Notice di LICENSE.

Scarica solo contenuti tuoi o che hai il permesso di scaricare. Il software è fornito così com’è, senza garanzie. Questo progetto non è affiliato ad Apple Inc. Mac e macOS sono marchi di Apple Inc.

[Termini di utilizzo](../legal/TERMS.it.md) · [Informativa sulla privacy](../legal/PRIVACY.it.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
