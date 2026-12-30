<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Download Manager <sub>for macOS</sub>

**Ein kostenloser Download-Manager für den Mac.**<br>Speichern Sie Videos aus dem Web in der gewünschten Qualität und setzen Sie große Downloads dort fort, wo sie aufgehört haben.

<a href="https://github.com/letianshi/download-manager/releases/latest"><img src="../images/buttons/download-de.webp" height="60" alt="Für den Mac laden"></a>

[![Release](https://img.shields.io/github/v/release/letianshi/download-manager?label=release&color=1f6feb)](https://github.com/letianshi/download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon, Intel](https://img.shields.io/badge/Mac-Apple%20silicon%20%7C%20Intel-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

<details>
<summary>🌐 English · 简体中文 · Español · العربية · 日本語 · +27</summary>

<br>

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch** · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

</details>

<img src="../images/demo-video-en.gif" width="900" alt="Das Video speichern, das Sie gerade ansehen">

<sub>In der App mit einem Beispielfilm aufgenommen. Der Download läuft schneller als in Wirklichkeit.</sub>

<table>
<tr>
<td align="center" valign="top" width="25%"><img src="../images/number-connections.svg" height="48" alt="32"><br>Verbindungen für eine Datei</td>
<td align="center" valign="top" width="25%"><img src="../images/number-accounts.svg" height="48" alt="0"><br>Konten, Werbung und Tracker</td>
<td align="center" valign="top" width="25%"><img src="../images/number-languages.svg" height="48" alt="32"><br>Sprachen</td>
<td align="center" valign="top" width="25%"><img src="../images/number-price.svg" height="48" alt="0"><br><b>Kostenlos</b><br>für nicht kommerzielle Nutzung</td>
</tr>
</table>

[Was Sie damit machen können](#use) · [Download Manager installieren](#install) · [Funktionen](#features) · [Grenzen](#limits) · [Häufige Fragen](#faq) · [Dokumentation](#documentation)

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
- **Ein NAS laden lassen.** Installieren Sie dort den kleinen Server. Ihr Mac oder Telefon schickt die Links, und er lädt auch bei ausgeschaltetem Mac weiter.

<a id="look"></a>

## So sieht es aus

<table>
<tr>
<td width="50%" valign="top"><img src="../images/progress-en.webp" alt=""><br><b>Alle Verbindungen im Blick</b>, mit Tempo und Restzeit</td>
<td width="50%" valign="top"><img src="../images/video-en.webp" alt=""><br><b>Qualität wählen</b>, direkt am Video</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/pick-en.webp" alt=""><br><b>Nur die Dateien laden, die Sie brauchen</b>, von GitHub, Hugging Face und anderen</td>
<td width="50%" valign="top"><img src="../images/feeds-en.webp" alt=""><br><b>Podcasts und Kanälen folgen</b> und neue Folgen automatisch erhalten</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/phone-en.webp" alt=""><br><b>Links vom Telefon senden</b>, über Ihr eigenes WLAN</td>
<td width="50%" valign="top"><img src="../images/stats-en.webp" alt=""><br><b>Sehen, was Sie geladen haben</b>, gespeichert nur auf Ihrem Mac</td>
</tr>
</table>

<a id="install"></a>

## Download Manager installieren

Erfordert macOS 14 oder neuer. Es gibt eine Version für Apple-Chips (M1 oder neuer) und eine für Intel.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/download-manager/raw/main/install.sh | bash
```

Das Skript lädt die neueste Version, prüft ihre SHA-256-Summe und installiert sie. Zum Aktualisieren beenden Sie die App und führen dieselbe Zeile erneut aus. Dabei entfällt meist die macOS-Prüfung für geladene Apps. Sie können vorher [install.sh](../../install.sh) lesen.

### Disk-Image

1. [Disk-Image (.dmg)](https://github.com/letianshi/download-manager/releases/latest)
2. Ziehen Sie Download Manager in den Ordner „**Programme**“.
3. Öffnen Sie Download Manager aus „**Programme**“. macOS meldet, dass der Entwickler nicht überprüft werden kann. Klicken Sie auf „**Fertig**“.
4. Öffnen Sie „**Systemeinstellungen**“ → „**Datenschutz & Sicherheit**“, scrollen Sie nach unten zu Download Manager und klicken Sie auf „**Dennoch öffnen**“. Das ist nur einmal nötig.
5. Wählen Sie Ihre Sprache, lesen und akzeptieren Sie die Bedingungen.

### Browser verbinden

Folgen Sie den Schritten in Download Manager, um Chrome zu verbinden:

1. Öffnen Sie Chrome, fügen Sie chrome://extensions in die Adressleiste ein und drücken Sie die Eingabetaste.
2. Schalten Sie oben rechts auf der Seite den „Entwicklermodus“ ein und lassen Sie ihn eingeschaltet.
3. Ziehen Sie den Ordner Download Manager Extension aus dem Finder auf diese Seite.

<a id="features"></a>

## Funktionen

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-de-dark.webp">
  <img src="images/main-de.webp" width="900" alt="Download Manager">
</picture>

</div>

- **Schnell.** Teilt große Dateien in Segmente auf, mit bis zu 32 Verbindungen pro Datei.
- **Laden:** mehrere Adressen für eine Datei, Warteschlangen und Zeitplaner, Stapel- und nummerierte Links, Metalink, BitTorrent und Magnet-Links, MD5- und SHA-Prüfsummen.
- **Quellen:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, Website-Grabber und Plug-ins.
- **Video und Ton:** HLS/DASH-Livestreams aufnehmen, Ausschnitte, Untertitel, Wiedergabelisten, M4A und MP3, HEVC-Komprimierung, GIF und Untertitel aus Sprache direkt auf dem Mac (macOS 26 oder neuer).
- **Ordnen und Automatisieren:** Kategorien, automatische Namen, Website-Regeln, Entpacken, Duplikatsuche, Abos, Tempolimits nach Uhrzeit, Kurzbefehle und Sicherung der Einstellungen.
- **Steuerung:** Telefon, Befehlszeile, KI-Assistenten (MCP) und aria2-Skripte. Alles ist anfangs ausgeschaltet.
- **Außerdem:** Dateien mit Geräten in der Nähe austauschen (LocalSend), Bildergalerien laden, einzelne Dateien aus einem ZIP im Internet holen, Untertitel auf dem Mac übersetzen (macOS 15 oder neuer), Videos nach Kapiteln teilen, Torrents erstellen und nur über ein VPN laden.
- Wartet auf angekündigte Livestreams, verbindet mehrere Ausschnitte, bringt Videos auf eine Größe und sichert Liedtexte, Beschreibungen und Infos für die Mediathek.
- Nutzt mehrere Netzwerke zugleich, plant Warteschlangen nach Wochentag, begrenzt Downloads pro Website und meldet, wenn etwas fertig ist.
- **Privat.** Kein Konto, keine Werbung, keine Nutzungsanalyse. Die Erweiterung liest keine Cookies.

<a id="limits"></a>

## Grenzen

- DRM-geschützte Inhalte wie Netflix und Spotify werden nicht unterstützt. Bezahlschranken, Anmeldungen und Prüfungen auf Menschen werden nicht umgangen.
- Websites ändern sich oft, daher funktioniert nicht jede. Die App wurde bisher nur auf einem Mac getestet, und die Übersetzungen wurden nicht von Muttersprachlern geprüft.
- Die Intel-Version wurde noch nicht auf einem Intel-Mac ausprobiert.

<a id="faq"></a>

## Häufige Fragen

<details>
<summary><b>Ist die App wirklich kostenlos?</b></summary>

Ja, für nicht kommerzielle Nutzung. Es gibt keine Testphase, keinen Aktivierungscode und kein Konto.

</details>

<details>
<summary><b>Warum warnt mich macOS?</b></summary>

Die App ist nicht von Apple notarisiert, denn dafür ist ein kostenpflichtiges Entwicklerkonto nötig. Der Quellcode ist öffentlich, und jede Version hat eine Prüfsumme.

</details>

<details>
<summary><b>Funktioniert sie mit jeder Website?</b></summary>

Nein. Websites ändern sich oft, und geschützte Inhalte wie die von Netflix und Spotify werden nicht unterstützt.

</details>

<details>
<summary><b>Darf ich jedes Video laden?</b></summary>

Nein. Speichern Sie nur, was Ihnen gehört, was Sie speichern dürfen oder was das Gesetz erlaubt. Auch die Bedingungen der Website gelten.

</details>

<details>
<summary><b>Wie entferne ich sie?</b></summary>

Entfernen Sie die Erweiterung, löschen Sie die App und dann den Ordner Library/Application Support/FluxLocal.

</details>

<a id="documentation"></a>

## Dokumentation

Die ausführlichen Anleitungen gibt es auf Englisch und Chinesisch:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Server for a NAS](../server.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)
- [Contributing](../../CONTRIBUTING.md)
- [Security](../../SECURITY.md)

<a id="license"></a>

## Lizenz

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Kostenlos nur für nicht kommerzielle Nutzung. Verkauf, bezahlter Zugang und die Aufnahme in ein kostenpflichtiges Produkt sind nicht erlaubt. Behalten Sie beim Weitergeben den Required Notice aus LICENSE bei.

Laden Sie nur Inhalte, die Ihnen gehören oder die Sie laden dürfen. Die Software wird ohne Gewähr bereitgestellt. Dieses Projekt steht in keiner Verbindung zu Apple Inc. Mac und macOS sind Marken von Apple Inc.

[Nutzungsbedingungen](../legal/TERMS.de.md) · [Datenschutzerklärung](../legal/PRIVACY.de.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
