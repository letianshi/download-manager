# Zásady ochrany soukromí · Mac Download Manager

<!--nav-->

[Podmínky použití](TERMS.cs.md) · [Mac Download Manager](../i18n/README.cs.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · **Čeština** · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Platí od: 2026-12-30

## Ve zkratce

- Autor vaše data nepřijímá, neshromažďuje, neprodává ani nesdílí.
- Nejsou tu účty, reklamy ani analýza používání a autor neprovozuje žádný server.
- Vaše stažené soubory, historie a nastavení zůstávají na vašem Macu.
- Aplikace se připojuje jen k webům, ze kterých stahujete, a ke službám, které se rozhodnete používat.

Tyto zásady se vztahují na Mac Download Manager („aplikace“) a jeho rozšíření pro prohlížeč.

## 1. Co zůstává na vašem Macu

- Stažené soubory, odkazy, adresy zdrojových stránek, nastavení, nedokončené soubory, odběry, doplňky a identity serverů SFTP. Zůstávají ve složce Library/Application Support/FluxLocal, dokud je nesmažete.
- Účty uložené v Možnosti → Přihlášení k webům. Hesla jsou v klíčence macOS a používají se jen pro weby, které jste vybrali. Uživatelské jméno a heslo zadané pro jedno stahování zůstávají jen v paměti, dokud aplikaci neukončíte.
- Uložená hesla k archivům. Tento soubor může číst jen váš účet na Macu, není však zašifrovaný.
- Statistiky: kolik se každý den dokončilo z každého webu, nejvýše za 400 dní. Můžete je vymazat na jejich stránce.
- Řeč pro titulky. Rozpoznává se na vašem Macu a nikdy se nenahrává. macOS může stáhnout jazykový model od společnosti Apple.
- Zálohy nastavení, které se ukládají jen tam, kam určíte. Obsahují vaše odběry, pravidla webů a složky, proto s nimi zacházejte jako se soukromými.
- Schránka se čte, jen když zapnete „Sledovat odkazy ke stažení ve schránce“.
- Pokud vyberete zkratku, která se má spustit po každém stažení, předá se jí dokončený soubor.

## 2. Rozšíření pro prohlížeč

Aby rozšíření našlo videa a převzalo stahování, potřebuje přístup ke stránkám, které otevíráte v Chromu nebo jiném prohlížeči založeném na Chromium.

- Čte adresy videí, kvality, názvy a typy odpovědí, aby mohlo zobrazit tlačítko pro stažení.
- Předává aplikaci na vašem Macu odkaz, název, velikost, adresu zdrojové stránky nebo obsah toho, co se rozhodnete stáhnout.
- Soubory, které vyžadují přihlášení, nechá stáhnout prohlížeč s vaší stávající relací. Nečte ani neukládá soubory cookie ani hesla.
- Ukládá nastavení, například polohu tlačítka, a náhodné číslo, které slouží k obnovení stahování.

Rozšíření nic z toho neposílá autorovi, nepoužívá k reklamě ani neprodává. Dodržuje požadavky na omezené použití ze zásad Chrome Web Store pro uživatelská data. „Kopírovat diagnostiku“ pouze vloží do schránky verzi rozšíření, čas, název webu a stav přehrávače, bez úplných odkazů. O jejich sdílení rozhodujete vy.

## 3. Weby, ze kterých stahujete

- Aplikace se připojuje přímo k webu, kde je soubor nebo video, a k jeho serverům s obsahem. Ty mohou vidět vaši adresu IP a někdy adresu zdrojové stránky, stejně jako při použití prohlížeče. Mohou být v jiných zemích a platí jejich vlastní zásady ochrany soukromí.
- Pokud nastavíte proxy, běžné stahování souborů jde přes ni. Videa, stahovač webů, seznamy souborů, odběry, doplňky, SFTP a BitTorrent ji nepoužívají.

## 4. BitTorrent

- **U BitTorrentu mohou ostatní vidět vaši adresu IP a to, co stahujete.** U torrentu nebo odkazu magnet se aplikace připojuje k jeho trackerům, k lidem, kteří sdílejí stejný obsah, a k veřejné síti BitTorrent (DHT), do které vstupuje přes dht.transmissionbt.com.
- Soukromé torrenty DHT nepoužívají. Poslední adresy DHT jsou ve složce FluxLocal. Pokud zapnete další sdílení, dokončený torrent se odesílá, dokud nedosáhne zvoleného poměru, nejdéle 24 hodin nebo do ukončení aplikace. Pokud torrenty ani odkazy magnet nikdy nepoužijete, žádné z těchto připojení nevznikne.

## 5. Služby, které se rozhodnete používat

- Při výběru souborů z odkazu se seznam souborů vyžádá od služby GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain nebo ze serveru, který jste zadali.
- Při odstranění sponzorovaných částí se první čtyři znaky otisku (SHA-256) identifikátoru videa na YouTube odešlou na sponsor.ajay.app. Vaše video aplikace dohledá na vašem Macu.
- Odběry se připojují ke každé odebírané adrese jednou za hodinu, dokud je aplikace otevřená.
- Pokud zapnete veřejný seznam trackerů, stahuje se jednou denně z GitHubu. Soukromé torrenty ho nepoužívají.
- Pokud zapnete kontrolu verze, aplikace se jednou denně zeptá GitHubu na číslo nejnovější verze.
- Doplňky se mohou připojovat k webům, které uvádějí. Aplikace tyto weby ukáže, než doplněk přidáte.

## 6. Telefon, příkazový řádek a asistenti AI

- Vše je ve výchozím stavu vypnuté. Příkazový řádek a rozhraní aria2 fungují jen na tomto Macu. Stránku pro telefon poskytuje do místní sítě váš Mac, ne jiný server.
- Požadavky z telefonu jsou podepsané, ale nešifrované, takže ostatní ve stejné síti mohou vidět názvy souborů a odkazy. Klíče jsou ve složce FluxLocal a přístup všech telefonů můžete kdykoli zrušit.
- Asistent AI, kterého připojíte, vidí váš seznam stahování. Na to, co s ním udělá, se vztahují zásady ochrany soukromí jeho poskytovatele.

## 7. Vaše práva

- Zákony o ochraně soukromí vám dávají práva k osobním údajům, například je vidět, opravit, smazat a přenést nebo vznést námitku proti jejich použití či prodeji. Příkladem jsou GDPR v Evropské unii a Spojeném království, CCPA v Kalifornii, LGPD v Brazílii, PIPL v Číně, APPI v Japonsku, PIPA v Jižní Koreji a zákon DPDP v Indii.
- Autor o vás nemá žádná data a nečiní o vás automatizovaná rozhodnutí. Vše si můžete na svém Macu sami prohlédnout, změnit, zkopírovat a smazat, aniž byste někoho žádali. Neshromažďují se ani data dětí.
- Ohledně dat, která má web nebo služba, kterou jste použili, se obraťte na tento web nebo službu. Můžete si také stěžovat u úřadu pro ochranu osobních údajů v místě, kde žijete.

## 8. Smazání vašich dat

1. Odeberte uložené účty v Možnosti → Přihlášení k webům. Jejich hesla v klíčence se smažou s nimi.
2. Odeberte rozšíření na stránce rozšíření v prohlížeči.
3. Ukončete a smažte aplikaci a potom smažte složku FluxLocal.

Stažených souborů se to netýká.

## 9. GitHub a změny

- Pokud aplikaci stahujete z GitHubu nebo tam projektu píšete, platí zásady ochrany soukromí GitHubu. Co tam zveřejníte, je veřejné, proto neuvádějte soukromé odkazy ani hesla.
- Pokud se tyto zásady podstatně změní, nová verze aplikace vás požádá, abyste si je znovu přečetli. Pokud se překlad liší od anglického znění, platí anglické znění, pokud právo v místě, kde žijete, nestanoví jinak.
