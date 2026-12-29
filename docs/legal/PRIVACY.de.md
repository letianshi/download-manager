# Datenschutzerklärung · Mac Download Manager

<!--nav-->

[Nutzungsbedingungen](TERMS.de.md) · [Mac Download Manager](../i18n/README.de.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · **Deutsch** · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Gültig ab: 2026-12-30

## Kurz gesagt

- Der Autor erhält, sammelt, verkauft und teilt Ihre Daten nicht.
- Es gibt keine Konten, keine Werbung und keine Nutzungsanalyse, und der Autor betreibt keinen Server.
- Ihre Downloads, Ihr Verlauf und Ihre Einstellungen bleiben auf Ihrem Mac.
- Die App verbindet sich nur mit den Websites, von denen Sie herunterladen, und mit den Diensten, die Sie nutzen wollen.

Diese Erklärung gilt für Mac Download Manager („die App“) und die zugehörige Browsererweiterung.

## 1. Was auf Ihrem Mac bleibt

- Downloads, Links, Adressen der Quellseiten, Einstellungen, unfertige Dateien, Abos, Plug-ins und die Identitäten von SFTP-Servern. Sie bleiben im Ordner Library/Application Support/FluxLocal, bis Sie sie löschen.
- Konten, die Sie unter Optionen → Website-Logins speichern. Die Passwörter liegen im Schlüsselbund von macOS und werden nur für die Websites verwendet, die Sie gewählt haben. Benutzername und Passwort für einen einzelnen Download bleiben nur im Arbeitsspeicher, bis Sie die App beenden.
- Passwörter für Archive, die Sie speichern. Nur Ihr Mac-Account kann die Datei lesen, sie ist aber nicht verschlüsselt.
- Statistik: wie viel pro Tag von jeder Website fertig wurde, bis zu 400 Tage lang. Sie können sie auf ihrer Seite löschen.
- Sprache für Untertitel. Sie wird auf Ihrem Mac erkannt und nie hochgeladen. macOS lädt eventuell ein Sprachmodell von Apple.
- Sicherungen der Einstellungen, die nur dort gespeichert werden, wo Sie es wollen. Sie enthalten Ihre Abos, Website-Regeln und Ordner. Behandeln Sie sie also vertraulich.
- Die Zwischenablage wird nur gelesen, wenn Sie „Zwischenablage auf Download-Links überwachen“ einschalten.
- Wenn Sie einen Kurzbefehl wählen, der nach jedem Download läuft, erhält er die fertige Datei.

## 2. Browsererweiterung

Um Videos zu finden und Downloads zu übernehmen, braucht die Erweiterung Zugriff auf die Seiten, die Sie in Chrome oder einem anderen Browser auf Basis von Chromium öffnen.

- Sie liest Videoadressen, Qualitäten, Titel und Antworttypen, um die Download-Taste anzuzeigen.
- Sie gibt Link, Dateiname, Größe, Adresse der Quellseite oder Inhalt dessen, was Sie herunterladen wollen, an die App auf Ihrem Mac weiter.
- Dateien, die eine Anmeldung brauchen, lässt sie den Browser mit Ihrer bestehenden Sitzung laden. Sie liest und speichert weder Cookies noch Passwörter.
- Sie speichert Einstellungen wie die Position der Taste und eine Zufallszahl, mit der Downloads fortgesetzt werden.

Die Erweiterung sendet nichts davon an den Autor, nutzt es nicht für Werbung und verkauft es nicht. Sie hält die Anforderungen zur eingeschränkten Nutzung aus der Nutzerdatenrichtlinie des Chrome Web Store ein. „Diagnose kopieren“ legt nur Version der Erweiterung, Uhrzeit, Name der Website und Zustand des Players in die Zwischenablage, ohne vollständige Links. Ob Sie das weitergeben, entscheiden Sie.

## 3. Websites, von denen Sie herunterladen

- Die App verbindet sich direkt mit der Website, auf der die Datei oder das Video liegt, und mit deren Inhaltsservern. Diese können Ihre IP-Adresse und manchmal die Adresse der Quellseite sehen, wie bei der Nutzung eines Browsers. Sie können sich in anderen Ländern befinden, und es gelten ihre eigenen Datenschutzerklärungen.
- Wenn Sie einen Proxy einstellen, laufen normale Datei-Downloads darüber. Videos, der Grabber, Dateilisten, Abos, Plug-ins, SFTP und BitTorrent nutzen ihn nicht.

## 4. BitTorrent

- **Bei BitTorrent können andere Ihre IP-Adresse sehen und was Sie herunterladen.** Für einen Torrent oder Magnet-Link verbindet sich die App mit seinen Trackern, mit Personen, die denselben Inhalt teilen, und mit dem öffentlichen BitTorrent-Netz (DHT), dem sie über dht.transmissionbt.com beitritt.
- Private Torrents nutzen kein DHT. Zuletzt verwendete DHT-Adressen liegen im Ordner FluxLocal. Wenn Sie das Verteilen einschalten, wird ein fertiger Torrent hochgeladen, bis das gewählte Verhältnis erreicht ist, höchstens 24 Stunden oder bis Sie die App beenden. Wenn Sie nie Torrents oder Magnet-Links nutzen, entsteht keine dieser Verbindungen.

## 5. Dienste, die Sie nutzen wollen

- Wenn Sie Dateien aus einem Link auswählen, wird die Dateiliste bei GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain oder dem von Ihnen angegebenen Server abgefragt.
- Beim Entfernen von Sponsorenabschnitten werden die ersten vier Zeichen eines Fingerabdrucks (SHA-256) der YouTube-Video-ID an sponsor.ajay.app gesendet. Die App sucht Ihr Video auf Ihrem Mac heraus.
- Abos fragen jede abonnierte Adresse einmal pro Stunde ab, solange die App geöffnet ist.
- Wenn Sie die öffentliche Trackerliste einschalten, wird sie einmal am Tag von GitHub geladen. Private Torrents nutzen sie nicht.
- Wenn Sie die Versionsprüfung einschalten, fragt die App GitHub einmal am Tag nach der neuesten Versionsnummer.
- Plug-ins können die Websites kontaktieren, die sie angeben. Die App zeigt diese Websites, bevor Sie ein Plug-in hinzufügen.

## 6. Telefon, Befehlszeile und KI-Assistenten

- All das ist anfangs ausgeschaltet. Die Befehlszeile und die aria2-Schnittstelle funktionieren nur auf diesem Mac. Ihr Mac stellt die Telefonseite in Ihrem lokalen Netz bereit, ohne einen anderen Server.
- Anfragen vom Telefon sind signiert, aber nicht verschlüsselt. Andere im selben Netz können daher Dateinamen und Links sehen. Die Schlüssel liegen im Ordner FluxLocal, und Sie können jederzeit alle Telefone sperren.
- Ein KI-Assistent, den Sie verbinden, kann Ihre Download-Liste sehen. Für das, was er damit macht, gilt die Datenschutzerklärung seines Anbieters.

## 7. Ihre Rechte

- Datenschutzgesetze geben Ihnen Rechte an Ihren personenbezogenen Daten. Sie können sie zum Beispiel einsehen, berichtigen, löschen und übertragen oder ihrer Nutzung oder ihrem Verkauf widersprechen. Beispiele sind die GDPR (DSGVO) in der Europäischen Union und im Vereinigten Königreich, der CCPA in Kalifornien, die LGPD in Brasilien, das PIPL in China, der APPI in Japan, der PIPA in Südkorea und der DPDP Act in Indien.
- Der Autor hat keine Daten über Sie und trifft keine automatisierten Entscheidungen über Sie. Sie können alles selbst auf Ihrem Mac ansehen, ändern, kopieren und löschen, ohne jemanden zu fragen. Auch von Kindern werden keine Daten erhoben.
- Für Daten bei einer Website oder einem Dienst, den Sie genutzt haben, wenden Sie sich an diese Website oder diesen Dienst. Sie können sich auch bei der Datenschutzbehörde an Ihrem Wohnort beschweren.

## 8. Ihre Daten löschen

1. Entfernen Sie gespeicherte Konten unter Optionen → Website-Logins. Ihre Passwörter im Schlüsselbund werden mitgelöscht.
2. Entfernen Sie die Erweiterung auf der Erweiterungsseite Ihres Browsers.
3. Beenden und löschen Sie die App und löschen Sie dann den Ordner FluxLocal.

Dateien, die Sie heruntergeladen haben, bleiben erhalten.

## 9. GitHub und Änderungen

- Wenn Sie die App von GitHub laden oder dem Projekt dort schreiben, gilt die Datenschutzerklärung von GitHub. Was Sie dort veröffentlichen, ist öffentlich. Lassen Sie also private Links und Passwörter weg.
- Wenn sich diese Erklärung wesentlich ändert, bittet die neue Version der App Sie, sie erneut zu lesen. Weicht eine Übersetzung vom englischen Text ab, gilt der englische Text, sofern das Recht an Ihrem Wohnort nichts anderes bestimmt.
