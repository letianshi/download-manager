# Integritetspolicy · Mac Download Manager

<!--nav-->

[Användarvillkor](TERMS.sv.md) · [Mac Download Manager](../i18n/README.sv.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · **Svenska** · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Gäller från: 2026-12-30

## I korthet

- Upphovspersonen tar inte emot, samlar inte in, säljer inte och delar inte dina data.
- Det finns inga konton, ingen reklam och ingen användningsanalys, och upphovspersonen driver ingen server.
- Dina hämtningar, din historik och dina inställningar stannar på din Mac.
- Appen ansluter bara till de webbplatser du hämtar från och de tjänster du väljer att använda.

Den här policyn gäller Mac Download Manager (”appen”) och dess webbläsartillägg.

## 1. Det som stannar på din Mac

- Hämtningar, länkar, adresser till källsidor, inställningar, ofärdiga filer, prenumerationer, tillägg och SFTP-servrars identiteter. De ligger kvar i mappen Library/Application Support/FluxLocal tills du tar bort dem.
- Konton som du sparar under Alternativ → Inloggningar. Lösenorden finns i nyckelringen i macOS och används bara för de webbplatser du har valt. Användarnamn och lösenord som anges för en enda hämtning finns bara i minnet tills du avslutar appen.
- Lösenord till arkiv som du sparar. Bara ditt Mac-konto kan läsa filen, men den är inte krypterad.
- Statistik: hur mycket som blev klart varje dag från varje webbplats, i högst 400 dagar. Du kan rensa den på dess sida.
- Tal för undertexter. Det tolkas på din Mac och laddas aldrig upp. macOS kan hämta en talmodell från Apple.
- Säkerhetskopior av inställningarna, som bara sparas där du väljer. De innehåller dina prenumerationer, webbplatsregler och mappar, så behandla dem som privata.
- Urklipp läses bara om du slår på ”Bevaka urklipp efter hämtningslänkar”.
- Om du väljer en genväg som ska köras efter varje hämtning får den den färdiga filen.

## 2. Webbläsartillägg

För att hitta videor och ta över hämtningar behöver tillägget åtkomst till sidorna du öppnar i Chrome eller en annan webbläsare baserad på Chromium.

- Det läser videoadresser, kvaliteter, titlar och svarstyper för att visa hämtningsknappen.
- Det skickar länken, namnet, storleken, källsidans adress eller innehållet i det du väljer att hämta till appen på din Mac.
- Filer som kräver inloggning låter det webbläsaren hämta med din befintliga session. Det läser eller sparar inte kakor eller lösenord.
- Det sparar inställningar som knappens placering och ett slumptal som används för att återuppta hämtningar.

Tillägget skickar inget av detta till upphovspersonen, använder det inte för reklam och säljer det inte. Det följer kraven på begränsad användning i Chrome Web Stores policy för användardata. ”Kopiera diagnostik” lägger bara tilläggets version, tiden, webbplatsens namn och spelarens status i urklipp, utan fullständiga länkar. Du bestämmer om du vill dela det.

## 3. Webbplatser du hämtar från

- Appen ansluter direkt till webbplatsen där filen eller videon finns och till dess innehållsservrar. De kan se din IP-adress och ibland källsidans adress, precis som när du använder en webbläsare. De kan finnas i andra länder, och deras egna integritetspolicyer gäller.
- Om du anger en proxy går vanliga filhämtningar genom den. Videor, webbhämtaren, fillistor, prenumerationer, tillägg, SFTP och BitTorrent använder den inte.

## 4. BitTorrent

- **Med BitTorrent kan andra se din IP-adress och vad du hämtar.** För en torrent eller magnetlänk ansluter appen till dess trackers, till personer som delar samma innehåll och till det öppna BitTorrent-nätverket (DHT), som den går med i via dht.transmissionbt.com.
- Privata torrenter använder inte DHT. Senaste DHT-adresser finns i mappen FluxLocal. Om du väljer att fortsätta dela laddas en färdig torrent upp tills den når förhållandet du har valt, i högst 24 timmar eller tills du avslutar. Om du aldrig använder torrenter eller magnetlänkar görs ingen av dessa anslutningar.

## 5. Tjänster du väljer att använda

- När du väljer filer från en länk hämtas fillistan från GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain eller servern du angav.
- När sponsrade avsnitt tas bort skickas de fyra första tecknen i ett fingeravtryck (SHA-256) av YouTube-videons ID till sponsor.ajay.app. Appen letar fram din video på din Mac.
- Prenumerationer kontaktar varje adress du prenumererar på en gång i timmen medan appen är öppen.
- Om du slår på den offentliga trackerlistan hämtas den från GitHub en gång om dagen. Privata torrenter använder den inte.
- Om du slår på versionskontrollen frågar appen GitHub efter det senaste versionsnumret en gång om dagen.
- Tillägg kan kontakta de webbplatser de uppger. Appen visar dessa webbplatser innan du lägger till ett tillägg.

## 6. Telefon, kommandorad och AI-assistenter

- Allt detta är avstängt från början. Kommandoraden och aria2-gränssnittet fungerar bara på den här Macen. Din Mac visar telefonsidan i ditt lokala nätverk, inte via någon annan server.
- Förfrågningar från telefonen är signerade men inte krypterade, så andra på samma nätverk kan se filnamn och länkar. Nycklarna finns i mappen FluxLocal, och du kan återkalla alla telefoner när som helst.
- En AI-assistent som du ansluter kan se din hämtningslista. Leverantörens integritetspolicy gäller för vad den gör med listan.

## 7. Dina rättigheter

- Integritetslagar ger dig rättigheter till dina personuppgifter, till exempel att se, rätta, radera och flytta dem eller att invända mot att de används eller säljs. Exempel är GDPR i Europeiska unionen och Storbritannien, CCPA i Kalifornien, LGPD i Brasilien, PIPL i Kina, APPI i Japan, PIPA i Sydkorea och DPDP Act i Indien.
- Upphovspersonen har inga data om dig och fattar inga automatiserade beslut om dig. Du kan se, ändra, kopiera och radera allt själv på din Mac utan att fråga någon. Inga data samlas in från barn heller.
- För data hos en webbplats eller tjänst som du har använt kontaktar du den webbplatsen eller tjänsten. Du kan också klaga hos dataskyddsmyndigheten där du bor.

## 8. Radera dina data

1. Ta bort sparade konton under Alternativ → Inloggningar. Deras lösenord i nyckelringen tas bort samtidigt.
2. Ta bort tillägget på webbläsarens sida för tillägg.
3. Avsluta och ta bort appen, och ta sedan bort mappen FluxLocal.

Filer som du har hämtat påverkas inte.

## 9. GitHub och ändringar

- Om du hämtar appen från GitHub eller skriver till projektet där gäller GitHubs integritetspolicy. Det du publicerar där är offentligt, så utelämna privata länkar och lösenord.
- Om den här policyn ändras på ett sätt som har betydelse ber den nya versionen av appen dig att läsa den igen. Om en översättning skiljer sig från den engelska texten gäller den engelska texten, om inte lagen där du bor säger något annat.
