# Integritetspolicy · Download Manager

<!--nav-->

[Användarvillkor](TERMS.sv.md) · [Download Manager](../i18n/README.sv.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · **Svenska** · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Gäller från: 2027-01-15

## I korthet

- Upphovspersonen tar inte emot, samlar inte in, säljer inte och delar inte dina data.
- Det finns inga konton, ingen reklam och ingen användningsanalys, och upphovspersonen driver ingen server.
- Dina hämtningar, din historik och dina inställningar stannar på din Mac.
- Appen ansluter bara till de webbplatser du hämtar från och de tjänster du väljer att använda.

Den här policyn gäller Download Manager (”appen”) och dess webbläsartillägg.

## 1. Vem ansvarar för dina data

- Appen körs på din Mac och under din kontroll. Upphovspersonen får aldrig de data som appen hanterar och kan inte se, ändra eller lämna ut dem. Om en myndighet eller ett företag frågade efter dem skulle det inte finnas något att lämna.
- Du bestämmer vad som sparas, hur länge och vem som får det. Om du bara använder appen för dig själv eller ditt hushåll ger dataskyddslagar dig oftast inga skyldigheter. Om en organisation använder den ansvarar organisationen för de personuppgifter som den behandlar med appen.
- Webbplatser och tjänster som du når genom appen ansvarar för de data de får. Avsnitt 5 till 8 anger vilka de är.
- Den här policyn omfattar inte versioner av appen som andra har ändrat, tillägg som andra har gjort eller din webbläsare och macOS.

## 2. Det som stannar på din Mac

- Hämtningar, länkar, adresser till källsidor, inställningar, ofärdiga filer, prenumerationer, tillägg och SFTP-servrars identiteter. De ligger kvar i mappen Library/Application Support/FluxLocal tills du tar bort dem.
- Syfte: appen behöver listan för att visa dina hämtningar, fortsätta dem efter ett avbrott, undvika att hämta samma sak två gånger och köra dina regler och scheman.
- Tekniska uppgifter om varje uppgift, till exempel vilka delar som har kommit och vad servern svarade. De kan innehålla hela länken. De raderas när du raderar uppgiften.
- Konton som du sparar under Alternativ → Inloggningar. Lösenorden finns i nyckelringen i macOS och används bara för de webbplatser du har valt. Användarnamn och lösenord som anges för en enda hämtning finns bara i minnet tills du avslutar appen.
- Lösenord till arkiv som du sparar. Bara ditt Mac-konto kan läsa filen, men den är inte krypterad.
- Statistik: hur mycket som blev klart varje dag från varje webbplats, i högst 400 dagar. Du kan rensa den på dess sida.
- Om du väljer att inte lämna spår av en hämtning tar appen bort den ur listan, statistiken och kopiorna av listan när den är klar. Filen finns kvar, och webbplatsen, webbläsaren eller macOS kan fortfarande ha spår.
- Tal för undertexter. Det tolkas på din Mac och laddas aldrig upp. macOS kan hämta en talmodell från Apple.
- Undertexter översätts av macOS på din Mac, och appen laddar inte upp något. macOS kan hämta språk från Apple.
- Om du låter Spotlight hitta dina hämtningar ger appen macOS deras namn, platser, webbplatser och anteckningar för sökning på den här datorn. Stänger du av det tar appen bort dem igen.
- Säkerhetskopior av inställningarna, som bara sparas där du väljer. De innehåller dina prenumerationer, webbplatsregler och mappar, så behandla dem som privata.
- Appen sparar några nya kopior av hämtningslistan i mappen FluxLocal för att kunna reparera en skadad lista. De kan fortfarande innehålla hämtningar som du har raderat ur listan. Du kan radera alla kopior under Uppgifter → Säkerhetskopia och flytt → Återställ hämtningslistan….
- Kommentarer och beskrivningar som du sparar innehåller det andra har skrivit, ofta med deras namn. Respektera deras integritet om du delar filerna vidare.
- En sparad livechatt kommer från sändningens webbplats och innehåller det tittarna skrev, med deras namn. Respektera deras integritet om du lämnar den vidare.
- Filen för att flytta hämtningar till en annan Mac innehåller länkarna och de delar som redan hämtats. Ge den bara till personer du litar på.
- Urklipp läses bara om du slår på ”Bevaka urklipp efter hämtningslänkar”.
- Om du väljer en genväg som ska köras efter varje hämtning får den den färdiga filen.
- När du konverterar eller klipper en fil skapar appen tillfälliga filer och raderar dem efteråt. Om appen avbryts tar macOS bort dem senare.

## 3. Vad macOS och din webbläsare sparar

- macOS sparar en liten inställningsfil för appen med dess språk och fönstrens placering. Om du slår på notiser visar macOS namnen på färdiga filer i Notiscenter. Om du låter appen öppnas vid inloggning kommer macOS ihåg det.
- För att webbläsartillägget ska kunna nå appen lägger appen en liten fil som heter local.flux.bridge.json i inställningsmappen för varje webbläsare som stöds. Den innehåller bara var appen finns och vilket webbläsartillägg som får använda den.
- Din webbläsare har en egen historik och hämtningslista som appen inte rensar. Dina säkerhetskopior, till exempel med Time Machine, kan innehålla kopior av mappen FluxLocal.
- Alla som kan använda ditt konto på datorn kan se dina hämtningar. Om flera personer använder datorn bör var och en ha ett eget konto. FileVault skyddar dina data om datorn kommer bort.

## 4. Webbläsartillägget

För att hitta videor och ta över hämtningar behöver tillägget åtkomst till sidorna du öppnar i Chrome eller en annan webbläsare baserad på Chromium.

- Det läser videoadresser, kvaliteter, titlar och svarstyper för att visa hämtningsknappen.
- Det skickar länken, namnet, storleken, källsidans adress eller innehållet i det du väljer att hämta till appen på din Mac.
- Filer som kräver inloggning låter det webbläsaren hämta med din befintliga session. Det läser eller sparar inte kakor eller lösenord.
- Det sparar inställningar som knappens placering och ett slumptal som används för att återuppta hämtningar.
- Inställningarna omfattar namnen på webbplatser där du har flyttat eller dolt knappen. De finns kvar i webbläsaren och försvinner när du tar bort webbläsartillägget. Det som antecknas om öppna videor raderas när du stänger webbläsaren.
- När du sparar en video medan den spelas läser webbläsartillägget de okrypterade video- och ljuddata som sidan tar emot och skickar dem till appen. Det sker bara för videon du har valt och slutar när du stoppar det eller stänger sidan.
- Om du väljer att spara en webbsida läser tillägget det som sidan visar just då, även innehåll som bara syns efter inloggning, och skickar det till appen. Bilder och typsnitt som saknas hämtas utan din inloggning. Kontrollera filen innan du delar den.
- Om Douyin ger tillägget en adress som bara fungerar i den egna spelaren öppnar tillägget videons sida i en tystad flik i bakgrunden, läser den vanliga adressen där och stänger fliken.
- Om du öppnar tilläggets fönster medan appen är igång visar det namn och förlopp för oavslutade hämtningar. Tillägget sparar dem inte.

Vad varje behörighet används till:

- Åtkomst till alla webbplatser och webbförfrågningar: för att känna igen filer och videor på alla sidor du öppnar. Webbläsartillägget tittar på adresser och typer av svar, och läser ett svar eller sidans spelardata bara för att hitta videon och dess kvaliteter.
- Hämtningar: för att pausa en hämtning i webbläsaren, lämna över den till appen och lämna tillbaka den om appen inte kan ta den.
- Inbyggda meddelanden: för att kommunicera med appen på din Mac. Anslutningen använder inte nätverket.
- Menyer, lagring, navigering och alarm: för alternativen i högerklicksmenyn, för dina inställningar, för att märka när en sida ändras och för att en gång i minuten kontrollera om en avbruten hämtning kan fortsätta.
- Ändra huvuden i förfrågningar: för att skicka källsidans adress till webbplatser som kräver det. Det gäller bara förfrågningar som webbläsartillägget självt gör.

Tillägget skickar inget av detta till upphovspersonen, använder det inte för reklam och säljer det inte. Det följer kraven på begränsad användning i Chrome Web Stores policy för användardata. ”Kopiera diagnostik” lägger bara tilläggets version, tiden, webbplatsens namn och spelarens status i urklipp, utan fullständiga länkar. Du bestämmer om du vill dela det.

Webbläsartillägget fungerar inte i privata fönster om du inte tillåter det i webbläsarens inställningar. Även då tar det inte över hämtningar där.

## 5. Webbplatser du hämtar från

- Appen ansluter direkt till webbplatsen där filen eller videon finns och till dess innehållsservrar. De kan se din IP-adress och ibland källsidans adress, precis som när du använder en webbläsare. De kan finnas i andra länder, och deras egna integritetspolicyer gäller.
- De ser också tekniska uppgifter som tidpunkt, begärd fil, antal anslutningar och en kort text som anger appen eller en webbläsare. Om du är inloggad kan de koppla hämtningen till ditt konto.
- Om du anger flera adresser för en fil, eller om ett tillägg eller en lista anger andra servrar, ansluter appen även till dem.
- Om du låter appen använda flera nätverk för en fil ser webbplatsen IP-adressen för vart och ett av dem.
- Om du anger en proxy går vanliga filhämtningar genom den. Videor, webbhämtaren, fillistor, prenumerationer, tillägg, SFTP och BitTorrent använder den inte.
- Om du anger adressen till en automatisk proxykonfiguration (PAC) hämtar appen skriptet och kör det på din Mac för att välja proxy för varje adress.
- Vissa adresser börjar med http i stället för https. Data som skickas dit är inte krypterade, så den som driver ditt nätverk kan se dem.

## 6. BitTorrent

- **Med BitTorrent kan andra se din IP-adress och vad du hämtar.** För en torrent eller magnetlänk ansluter appen till dess trackers, till personer som delar samma innehåll och till det öppna BitTorrent-nätverket (DHT), som den går med i via dht.transmissionbt.com.
- Privata torrenter använder inte DHT. Senaste DHT-adresser finns i mappen FluxLocal. Om du väljer att fortsätta dela laddas en färdig torrent upp tills den når förhållandet du har valt, i högst 24 timmar eller tills du avslutar. Om du aldrig använder torrenter eller magnetlänkar görs ingen av dessa anslutningar.
- Om du skapar en torrent och delar den direkt kan andra se din IP-adress tills du avslutar appen eller 24 timmar har gått.
- Ingen kan ta tillbaka det som andra har sett eller fått på det här sättet. De som du utbyter data med kan finnas var som helst i världen och är inte bundna av någon integritetspolicy.

## 7. Tjänster du väljer att använda

- När du väljer filer från en länk hämtas fillistan från GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain eller servern du angav.
- När sponsrade avsnitt tas bort skickas de fyra första tecknen i ett fingeravtryck (SHA-256) av YouTube-videons ID till sponsor.ajay.app. Appen letar fram din video på din Mac.
- Titlar som användare valt är avstängda tills du slår på dem. Då skickas de fyra första tecknen i ett fingeravtryck (SHA-256) av YouTube-videons ID till sponsor.ajay.app, och YouTube tillfrågas om originaltiteln.
- Prenumerationer kontaktar varje adress du prenumererar på en gång i timmen medan appen är öppen.
- Om du vill få veta när en fil ändras frågar appen filens webbplats en gång om dagen så länge den är öppen.
- När låttext söks skickas titeln och, om den är känd, artisten till lrclib.net. Beskrivningar, kommentarer och svävande kommentarer kommer från videons webbplats.
- När appen väntar på en livesändning frågar den webbplatsen ungefär en gång i minuten om den har börjat.
- Om du anger en adress för meddelanden skickar appen filnamn, storlek, webbplatsens namn och resultat dit varje gång en hämtning blir klar eller misslyckas. Tjänsten du valt kan spara uppgifterna.
- Om du slår på automatisk uppladdning skickar appen färdiga filer till den server du har angett. Den som driver servern kan se dem. Lösenordet sparas i macOS nyckelring.
- Om du söker efter en gammal kopia av en fil skickar appen filens adress till web.archive.org. Det sker bara när du ber om det, och adresser som innehåller inloggning eller signatur skickas aldrig.
- Om du slår på den offentliga trackerlistan hämtas den från GitHub en gång om dagen. Privata torrenter använder den inte.
- Om du slår på versionskontrollen frågar appen GitHub efter det senaste versionsnumret en gång om dagen.
- När du uppdaterar appen hämtas den från GitHub. Videomotorn hämtas från PyPI när du klickar, eller en gång om dagen om du slår på det.
- Sidan för systemfiler frågar ipsw.me om modeller och versioner för iPhone och iPad, och Apple om versioner av macOS. Filerna kommer från Apple.
- ”Kontrollera anslutning” kontaktar webbplatsen för hämtningen. Om det misslyckas öppnas även en testsida på captive.apple.com för att ta reda på om problemet finns i ditt nätverk. När du hämtar ett galleri kontaktas dess webbplats och servrarna som lagrar bilderna.
- Tillägg kan kontakta de webbplatser de uppger. Appen visar dessa webbplatser innan du lägger till ett tillägg.
- Var och en av de här tjänsterna ser din IP-adress och tidpunkten för förfrågan. Appen skickar inte med namn, e-postadress eller enhetsnummer. Använder du inte en funktion kontaktas inte dess tjänst.

## 8. Telefon, kommandorad och AI-assistenter

- Allt detta är avstängt från början. Kommandoraden och aria2-gränssnittet fungerar bara på den här Macen. Din Mac visar telefonsidan i ditt lokala nätverk, inte via någon annan server.
- Förfrågningar från telefonen är signerade men inte krypterade, så andra på samma nätverk kan se filnamn och länkar. Nycklarna finns i mappen FluxLocal, och du kan återkalla alla telefoner när som helst.
- Om du tar emot Click’n’Load-knappar kan varje webbsida du öppnar skicka länkar till appen via port 9666 på den här Macen. Appen visar dem bara i en lista och inget hämtas förrän du bekräftar.
- Telefonens webbläsare sparar sin nyckel så att du slipper skanna koden igen. Ta bort den genom att rensa webbläsarens data för sidan. Använd funktionen bara på nätverk du litar på.
- Så länge fönstret för enheter i närheten är öppet, eller om du tillåter mottagning efter att det stängts, meddelar din Mac sitt namn och sin adress i det lokala nätverket. Andra i nätverket kan se dem. Filer går direkt från enhet till enhet, inte via en server på internet.
- Överföringar mellan två appar är krypterade om inte den andra enheten har stängt av det. Sidan för webbläsare är inte krypterad, så använd den bara i nätverk du litar på.
- Om du ansluter en NAS sparas länkarna du skickar och hämtningslistan där, och den kontaktar själv webbplatserna. Nyckeln ligger kvar i mappen FluxLocal tills du kopplar från din NAS. Förfrågningar är signerade men inte krypterade. Servern skickar inget till upphovspersonen.
- Om du slår på podden för mobilen erbjuder din Mac filerna du lagt till i ditt lokala nätverk. Alla där som har adressen kan spela upp och kopiera dem, och anslutningen är inte krypterad. Det upphör när du stänger av funktionen, tar bort filerna, återkallar åtkomsten eller avslutar appen.
- Om du låter en tv eller surfplatta spela upp dina hämtningar erbjuder din Mac färdiga videor och musik i ditt lokala nätverk. Användarnamn och lösenord krävs, men anslutningen är inte krypterad. Enheterna kan inte ändra eller radera något. Det upphör när du stänger av funktionen eller avslutar appen.
- En AI-assistent som du ansluter kan se din hämtningslista. Leverantörens integritetspolicy gäller för vad den gör med listan.

## 9. Vad appen inte gör

- Den visar ingen reklam, skapar inga profiler och följer dig inte mellan webbplatser eller appar. Den har inget reklam-id och använder inga egna kakor. Eftersom ingenting spåras behöver den inte reagera på ”Do Not Track” eller liknande signaler.
- Den skickar inga kraschrapporter eller användningsdata till upphovspersonen. macOS kan erbjuda dig att skicka kraschrapporter till Apple. Det är en inställning i macOS.
- Dina data används inte för att träna artificiell intelligens.
- Den använder inte din plats, dina kontakter, bilder, kameran eller mikrofonen.
- Den fattar inga beslut om dig.

## 10. Hur dina data skyddas

- Appen skickar så lite som möjligt, och de flesta anslutningar är avstängda tills du använder funktionen. Den kontrollerar certifikaten för krypterade anslutningar och avvisar en SFTP-server vars identitet har ändrats.
- Tillägg körs separat, utan åtkomst till dina filer, inställningar eller inloggningar. Telefoner och andra program behöver en nyckel och kan inte radera uppgifter eller ändra inställningar. Av dina filer kan de bara läsa dem du har lagt till i podden för mobilen.
- Ingen programvara är helt säker. Håll macOS, webbläsaren och appen uppdaterade. SECURITY.md i projektet förklarar hur du rapporterar ett säkerhetsproblem privat.
- Eftersom upphovspersonen inte har några data om dig kan ett intrång där inte avslöja dina hämtningar. Om en webbplats du har använt drabbas av en dataläcka är det den webbplatsen som ska informera dig.

## 11. Dina rättigheter

- Integritetslagar ger dig rättigheter till dina personuppgifter, till exempel att se, rätta, radera och flytta dem eller att invända mot att de används eller säljs. Exempel är GDPR i Europeiska unionen och Storbritannien, CCPA i Kalifornien, LGPD i Brasilien, PIPL i Kina, APPI i Japan, PIPA i Sydkorea och DPDP Act i Indien.
- Upphovspersonen har inga data om dig och fattar inga automatiserade beslut om dig. Du kan se, ändra, kopiera och radera allt själv på din Mac utan att fråga någon. Inga data samlas in från barn heller.
- För data hos en webbplats eller tjänst som du har använt kontaktar du den webbplatsen eller tjänsten. Du kan också klaga hos dataskyddsmyndigheten där du bor.
- Europeiska unionen, Europeiska ekonomiska samarbetsområdet, Schweiz och Storbritannien: upphovspersonen behandlar inte dina personuppgifter genom appen. Därför finns ingen rättslig grund, lagringstid eller överföring till ett annat land att ange från den sidan.
- Kalifornien och andra delstater i USA: upphovspersonen säljer inte dina personuppgifter och delar dem inte för reklam, och har inte heller gjort det tidigare. Ingen behandlas sämre för att ha använt en integritetsrättighet.
- Kinas fastland: upphovspersonen behandlar inte dina personuppgifter och skickar dem inte utomlands. När du hämtar från en webbplats i ett annat land ansluter din Mac direkt till den för att du bad om det.
- Andra länder: många fler har sådana lagar, bland annat Kanada, Australien, Sydafrika, Turkiet, Thailand, Vietnam och Indonesien. Svaret är detsamma överallt: upphovspersonen har inga data om dig.

## 12. Barn

Appen riktar sig inte till barn, och upphovspersonen samlar inte in något från någon, oavsett ålder. En förälder eller vårdnadshavare bör avgöra om ett barn får använda den. Webbplatser som ett barn når genom appen kan ha egna åldersgränser och samla in data.

## 13. Radera dina data

1. Ta bort sparade konton under Alternativ → Inloggningar. Deras lösenord i nyckelringen tas bort samtidigt.
2. Ta bort tillägget på webbläsarens sida för tillägg.
3. Avsluta och ta bort appen, och ta sedan bort mappen FluxLocal.
4. Vill du ta bort alla spår raderar du även local.flux.macdownload.plist i Library/Preferences och local.flux.bridge.json i mappen NativeMessagingHosts för varje webbläsare.

Filer som du har hämtat påverkas inte.

Du kan också när som helst radera bara en del: enskilda uppgifter i listan samt prenumerationer, webbplatsregler, statistik och tillägg på sina sidor. Att radera en uppgift tar inte bort den från dina säkerhetskopior eller från webbplatsen.

## 14. GitHub och ändringar

- Om du hämtar appen från GitHub eller skriver till projektet där gäller GitHubs integritetspolicy. Det du publicerar där är offentligt, så utelämna privata länkar och lösenord.
- GitHub visar upphovspersonen hur många gånger varje fil har hämtats, men inte av vem. Om du skriver till projektet ser upphovspersonen ditt GitHub-namn och vad du skrev, och använder det bara för att svara och förbättra appen. Du kan redigera eller radera dina inlägg på GitHub.
- Bilderna och knapparna på projektsidan läses in via GitHub:s egna servrar.
- Om den här policyn ändras på ett sätt som har betydelse ber den nya versionen av appen dig att läsa den igen. Om en översättning skiljer sig från den engelska texten gäller den engelska texten, om inte lagen där du bor säger något annat.
