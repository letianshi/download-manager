# Privacybeleid · Mac Download Manager

<!--nav-->

[Gebruiksvoorwaarden](TERMS.nl.md) · [Mac Download Manager](../i18n/README.nl.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · **Nederlands** · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Geldig vanaf: 2026-12-30

## In het kort

- De maker ontvangt, verzamelt, verkoopt of deelt je gegevens niet.
- Er zijn geen accounts, advertenties of gebruiksanalyses, en de maker beheert geen server.
- Je downloads, geschiedenis en instellingen blijven op je Mac.
- De app maakt alleen verbinding met de sites waarvan je downloadt en de diensten die je zelf kiest.

Dit beleid geldt voor Mac Download Manager (‘de app’) en de bijbehorende browserextensie.

## 1. Wat op je Mac blijft

- Downloads, links, adressen van bronpagina’s, instellingen, onvoltooide bestanden, abonnementen, plug-ins en de identiteit van SFTP-servers. Ze blijven in de map Library/Application Support/FluxLocal tot je ze verwijdert.
- Accounts die je bewaart via Opties → Sitelogins. De wachtwoorden staan in de sleutelhanger van macOS en worden alleen gebruikt voor de sites die je hebt gekozen. Een gebruikersnaam en wachtwoord voor één download blijven alleen in het geheugen, tot je de app afsluit.
- Wachtwoorden voor archieven die je bewaart. Alleen je Mac-account kan dat bestand lezen, maar het is niet versleuteld.
- Statistieken: hoeveel er per dag van elke site klaar was, maximaal 400 dagen lang. Je kunt ze wissen op hun pagina.
- Spraak voor ondertitels. Die wordt op je Mac herkend en nooit geüpload. macOS kan een spraakmodel van Apple downloaden.
- Reservekopieën van de instellingen, alleen op de plek die je kiest. Er staan je abonnementen, siteregels en mappen in, dus behandel ze als privé.
- Het klembord wordt alleen gelezen als je ‘Klembord controleren op downloadlinks’ aanzet.
- Als je een opdracht kiest die na elke download wordt uitgevoerd, krijgt die het voltooide bestand.

## 2. Browserextensie

Om video’s te vinden en downloads over te nemen, heeft de extensie toegang nodig tot de pagina’s die je opent in Chrome of een andere browser op basis van Chromium.

- De extensie leest videoadressen, kwaliteiten, titels en antwoordtypen om de downloadknop te tonen.
- De extensie geeft de link, de naam, de grootte, het adres van de bronpagina of de inhoud van wat je wilt downloaden door aan de app op je Mac.
- Bestanden waarvoor je moet inloggen, laat de extensie door de browser ophalen met je huidige sessie. Cookies en wachtwoorden worden niet gelezen of bewaard.
- De extensie bewaart instellingen zoals de plaats van de knop, en een willekeurig getal om downloads te hervatten.

De extensie stuurt niets hiervan naar de maker, gebruikt het niet voor advertenties en verkoopt het niet. De extensie voldoet aan de eisen voor beperkt gebruik in het beleid voor gebruikersgegevens van de Chrome Web Store. ‘Kopieer diagnose’ zet alleen de versie van de extensie, de tijd, de naam van de site en de status van de speler op je klembord, zonder volledige links. Jij bepaalt of je dat deelt.

## 3. Sites waarvan je downloadt

- De app maakt rechtstreeks verbinding met de site waar het bestand of de video staat en met de inhoudsservers daarvan. Die kunnen je IP-adres zien en soms het adres van de bronpagina, net als wanneer je een browser gebruikt. Ze kunnen in andere landen staan en hun eigen privacybeleid geldt.
- Als je een proxy instelt, lopen gewone bestandsdownloads daarlangs. Video’s, de grabber, bestandslijsten, abonnementen, plug-ins, SFTP en BitTorrent gebruiken die niet.

## 4. BitTorrent

- **Met BitTorrent kunnen anderen je IP-adres zien en wat je downloadt.** Voor een torrent of magnetlink maakt de app verbinding met de trackers, met mensen die dezelfde inhoud delen en met het openbare BitTorrent-netwerk (DHT), waaraan de app deelneemt via dht.transmissionbt.com.
- Privétorrents gebruiken geen DHT. Recente DHT-adressen staan in de map FluxLocal. Als je kiest om te blijven delen, wordt een voltooide torrent geüpload tot de gekozen verhouding is bereikt, maximaal 24 uur of tot je de app afsluit. Als je nooit torrents of magnetlinks gebruikt, wordt geen van deze verbindingen gemaakt.

## 5. Diensten die je zelf kiest

- Als je bestanden uit een link kiest, wordt de bestandslijst opgevraagd bij GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain of de server die je hebt ingevoerd.
- Als je gesponsorde stukken verwijdert, worden de eerste vier tekens van een vingerafdruk (SHA-256) van de YouTube-video-ID naar sponsor.ajay.app gestuurd. De app zoekt jouw video op je Mac op.
- Abonnementen controleren elk adres waarop je bent geabonneerd één keer per uur zolang de app open is.
- Als je de openbare trackerlijst aanzet, wordt die één keer per dag van GitHub gedownload. Privétorrents gebruiken die niet.
- Als je de versiecontrole aanzet, vraagt de app GitHub één keer per dag naar het nieuwste versienummer.
- Plug-ins kunnen verbinding maken met de sites die ze opgeven. De app toont die sites voordat je een plug-in toevoegt.

## 6. Telefoon, opdrachtregel en AI-assistenten

- Dit staat allemaal standaard uit. De opdrachtregel en de aria2-koppeling werken alleen op deze Mac. Je Mac levert de telefoonpagina zelf aan je lokale netwerk, niet via een andere server.
- Verzoeken van de telefoon zijn ondertekend maar niet versleuteld, dus anderen op hetzelfde netwerk kunnen bestandsnamen en links zien. De sleutels staan in de map FluxLocal en je kunt alle telefoons op elk moment intrekken.
- Een AI-assistent die je koppelt, kan je downloadlijst zien. Voor wat die ermee doet, geldt het privacybeleid van de aanbieder.

## 7. Je rechten

- Privacywetten geven je rechten over je persoonsgegevens, zoals inzien, verbeteren, verwijderen en overdragen, of bezwaar maken tegen het gebruik of de verkoop ervan. Voorbeelden zijn de GDPR (AVG) in de Europese Unie en het Verenigd Koninkrijk, de CCPA in Californië, de LGPD in Brazilië, de PIPL in China, de APPI in Japan, de PIPA in Zuid-Korea en de DPDP Act in India.
- De maker heeft geen gegevens over jou en neemt geen geautomatiseerde beslissingen over jou. Je kunt alles zelf op je Mac bekijken, wijzigen, kopiëren en verwijderen, zonder het iemand te vragen. Ook van kinderen worden geen gegevens verzameld.
- Voor gegevens bij een site of dienst die je hebt gebruikt, neem je contact op met die site of dienst. Je kunt ook een klacht indienen bij de gegevensbeschermingsautoriteit in jouw woonplaats.

## 8. Je gegevens verwijderen

1. Verwijder bewaarde accounts via Opties → Sitelogins. Hun wachtwoorden in de sleutelhanger worden meteen verwijderd.
2. Verwijder de extensie op de extensiepagina van je browser.
3. Sluit de app af en verwijder hem, en verwijder daarna de map FluxLocal.

Bestanden die je hebt gedownload, blijven staan.

## 9. GitHub en wijzigingen

- Als je de app van GitHub downloadt of daar een bericht aan het project schrijft, geldt het privacybeleid van GitHub. Wat je daar plaatst is openbaar, dus laat privélinks en wachtwoorden weg.
- Als dit beleid op een belangrijk punt verandert, vraagt de nieuwe versie van de app je om het opnieuw te lezen. Als een vertaling afwijkt van de Engelse tekst, geldt de Engelse tekst, tenzij de wet in jouw woonplaats iets anders bepaalt.
