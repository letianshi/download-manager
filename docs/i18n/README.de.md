<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Ein kostenloser Download-Manager für den Mac.**<br>Speichern Sie Videos aus dem Web in der gewünschten Qualität und setzen Sie große Downloads dort fort, wo sie aufgehört haben.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Was Sie damit machen können](#use) · [Mac Download Manager installieren](#install) · [Funktionen](#features) · [Grenzen](#limits) · [Dokumentation](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch** · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Das Video speichern, das Sie gerade ansehen">

<sub>In der App mit einem Beispielfilm aufgenommen. Der Download läuft schneller als in Wirklichkeit.</sub>

</div>

<a id="use"></a>

## Was Sie damit machen können

### Das Video speichern, das Sie gerade ansehen

Starten Sie das Video, klicken Sie auf die Taste am Player und wählen Sie die Qualität.

### Große Downloads beenden, ohne von vorn zu beginnen

WLAN weg oder Mac im Ruhezustand? Die App macht von selbst weiter. Sie können auch pausieren und später weitermachen. Ist ein Link abgelaufen, fügen Sie einen neuen ein und setzen an derselben Stelle fort.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Große Downloads beenden, ohne von vorn zu beginnen">

</div>

### Weitere Ideen

- **Alles von einer Seite behalten.** Zeigt Bilder, Videos und Dateien der Seite an, und Sie kreuzen an, was Sie möchten.
- **Einem Podcast, Kanal oder einer Playlist folgen.** Einmal abonnieren, dann wird Neues geladen, solange die App geöffnet ist.
- **Über Nacht laden.** Alles in die Warteschlange stellen und eine Startzeit festlegen. Der Mac kann sich danach ausschalten.
- **Nur den Ton oder eine Szene behalten.** Speichert M4A oder MP3, schneidet Ausschnitte und erstellt Untertitel aus Sprache.
- **Dateien von GitHub, Hugging Face oder Google Drive auswählen.** Link einfügen und ankreuzen, was Sie möchten.
- **Telefon oder KI-Assistenten nutzen.** Beide können Downloads hinzufügen.

<a id="install"></a>

## Mac Download Manager installieren

Erfordert einen Mac mit Apple-Chip (M1 oder neuer) und macOS 14 oder neuer.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Das Skript lädt die neueste Version, prüft ihre SHA-256-Summe und installiert sie. Zum Aktualisieren beenden Sie die App und führen dieselbe Zeile erneut aus. Dabei entfällt meist die macOS-Prüfung für geladene Apps. Sie können vorher [install.sh](../../install.sh) lesen.

### Disk-Image

1. [Disk-Image (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Ziehen Sie Mac Download Manager in den Ordner „**Programme**“.
3. Öffnen Sie Mac Download Manager aus „**Programme**“. macOS meldet, dass der Entwickler nicht überprüft werden kann. Klicken Sie auf „**Fertig**“.
4. Öffnen Sie „**Systemeinstellungen**“ → „**Datenschutz & Sicherheit**“, scrollen Sie nach unten zu Mac Download Manager und klicken Sie auf „**Dennoch öffnen**“. Das ist nur einmal nötig.
5. Wählen Sie Ihre Sprache, lesen und akzeptieren Sie die Bedingungen.

### Browser verbinden

Folgen Sie den Schritten in Mac Download Manager, um Chrome zu verbinden:

1. Öffnen Sie Chrome, fügen Sie chrome://extensions in die Adressleiste ein und drücken Sie die Eingabetaste.
2. Schalten Sie oben rechts auf der Seite den „Entwicklermodus“ ein und lassen Sie ihn eingeschaltet.
3. Ziehen Sie den Ordner Mac Download Manager Extension aus dem Finder auf diese Seite.

<a id="features"></a>

## Funktionen

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-de-dark.webp">
  <img src="images/main-de.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Schnell.** Teilt große Dateien in Segmente auf, mit bis zu 32 Verbindungen pro Datei.
- **Laden:** mehrere Adressen für eine Datei, Warteschlangen und Zeitplaner, Stapel- und nummerierte Links, Metalink, BitTorrent und Magnet-Links, MD5- und SHA-Prüfsummen.
- **Quellen:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, Website-Grabber und Plug-ins.
- **Video und Ton:** HLS-Livestreams aufnehmen, Ausschnitte, Untertitel, Wiedergabelisten, M4A und MP3, HEVC-Komprimierung, GIF und Untertitel aus Sprache direkt auf dem Mac (macOS 26 oder neuer).
- **Ordnen und Automatisieren:** Kategorien, automatische Namen, Website-Regeln, Entpacken, Duplikatsuche, Abos, Tempolimits nach Uhrzeit, Kurzbefehle und Sicherung der Einstellungen.
- **Steuerung:** Telefon, Befehlszeile, KI-Assistenten (MCP) und aria2-Skripte. Alles ist anfangs ausgeschaltet.
- **Privat.** Kein Konto, keine Werbung, keine Nutzungsanalyse. Die Erweiterung liest keine Cookies.

<a id="limits"></a>

## Grenzen

- DRM-geschützte Inhalte wie Netflix und Spotify werden nicht unterstützt. Bezahlschranken, Anmeldungen und Prüfungen auf Menschen werden nicht umgangen.
- Websites ändern sich oft, daher funktioniert nicht jede. Die App wurde bisher nur auf einem Mac getestet, und die Übersetzungen wurden nicht von Muttersprachlern geprüft.

<a id="documentation"></a>

## Dokumentation

Die ausführlichen Anleitungen gibt es auf Englisch und Chinesisch:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Lizenz

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Kostenlos nur für nicht kommerzielle Nutzung. Verkauf, bezahlter Zugang und die Aufnahme in ein kostenpflichtiges Produkt sind nicht erlaubt. Behalten Sie beim Weitergeben den Required Notice aus LICENSE bei.

Laden Sie nur Inhalte, die Ihnen gehören oder die Sie laden dürfen. Die Software wird ohne Gewähr bereitgestellt. Dieses Projekt steht in keiner Verbindung zu Apple Inc. Mac und macOS sind Marken von Apple Inc.

[Nutzungsbedingungen](../legal/TERMS.de.md) · [Datenschutzerklärung](../legal/PRIVACY.de.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
