# Politica de confidențialitate · Mac Download Manager

<!--nav-->

[Termeni de utilizare](TERMS.ro.md) · [Mac Download Manager](../i18n/README.ro.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · **Română** · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

În vigoare de la: 2026-12-30

## Pe scurt

- Autorul nu primește, nu colectează, nu vinde și nu distribuie datele tale.
- Nu există conturi, reclame sau analize de utilizare, iar autorul nu operează niciun server.
- Descărcările, istoricul și setările rămân pe Mac-ul tău.
- Aplicația se conectează doar la site-urile de pe care descarci și la serviciile pe care alegi să le folosești.

Această politică se aplică pentru Mac Download Manager („aplicația”) și pentru extensia sa de browser.

## 1. Ce rămâne pe Mac-ul tău

- Descărcări, linkuri, adresele paginilor sursă, setări, fișiere neterminate, abonamente, pluginuri și identitățile serverelor SFTP. Rămân în dosarul Library/Application Support/FluxLocal până când le ștergi.
- Conturile pe care le salvezi în Opțiuni → Autentificări pe site-uri. Parolele sunt în portcheiul macOS și se folosesc doar pentru site-urile alese de tine. Numele de utilizator și parola introduse pentru o singură descărcare rămân doar în memorie, până când închizi aplicația.
- Parolele de arhive pe care le salvezi. Doar contul tău de Mac poate citi fișierul, dar acesta nu este criptat.
- Statistici: cât s-a terminat în fiecare zi de pe fiecare site, timp de cel mult 400 de zile. Le poți șterge pe pagina lor.
- Vorbirea pentru subtitrări. Este recunoscută pe Mac-ul tău și nu este încărcată niciodată. macOS poate descărca un model de vorbire de la Apple.
- Copiile de rezervă ale setărilor, salvate doar unde alegi tu. Ele conțin abonamentele, regulile pentru site-uri și dosarele tale, așa că tratează-le ca private.
- Clipboardul este citit doar dacă activezi „Urmărește linkurile de descărcare din clipboard”.
- Dacă alegi o scurtătură care să ruleze după fiecare descărcare, ea primește fișierul terminat.

## 2. Extensia pentru browser

Pentru a găsi videoclipuri și a prelua descărcări, extensia are nevoie de acces la paginile pe care le deschizi în Chrome sau în alt browser bazat pe Chromium.

- Citește adresele videoclipurilor, calitățile, titlurile și tipurile de răspuns pentru a afișa butonul de descărcare.
- Transmite aplicației de pe Mac-ul tău linkul, numele, dimensiunea, adresa paginii sursă sau conținutul a ceea ce alegi să descarci.
- Pentru fișierele care cer autentificare, lasă browserul să le obțină cu sesiunea ta existentă. Nu citește și nu stochează cookie-uri sau parole.
- Stochează setări precum poziția butonului și un număr aleatoriu folosit pentru reluarea descărcărilor.

Extensia nu trimite nimic din toate acestea autorului, nu le folosește pentru reclame și nu le vinde. Respectă cerințele de utilizare limitată din politica Chrome Web Store privind datele utilizatorilor. „Copiază diagnosticul” pune în clipboard doar versiunea extensiei, ora, numele site-ului și starea playerului, fără linkuri complete. Tu decizi dacă le distribui.

## 3. Site-urile de pe care descarci

- Aplicația se conectează direct la site-ul care găzduiește fișierul sau videoclipul și la serverele lui de conținut. Acestea îți pot vedea adresa IP și uneori adresa paginii sursă, la fel ca atunci când folosești un browser. Se pot afla în alte țări și se aplică propriile lor politici de confidențialitate.
- Dacă setezi un proxy, descărcările obișnuite de fișiere trec prin el. Videoclipurile, captura de site-uri, listele de fișiere, abonamentele, pluginurile, SFTP și BitTorrent nu îl folosesc.

## 4. BitTorrent

- **Cu BitTorrent, alte persoane îți pot vedea adresa IP și ce descarci.** Pentru un torrent sau un link magnet, aplicația se conectează la trackerele lui, la persoanele care partajează același conținut și la rețeaua publică BitTorrent (DHT), la care se alătură prin dht.transmissionbt.com.
- Torrentele private nu folosesc DHT. Adresele DHT recente sunt în dosarul FluxLocal. Dacă alegi să partajezi în continuare, un torrent terminat este încărcat până atinge raportul ales, timp de cel mult 24 de ore sau până închizi aplicația. Dacă nu folosești niciodată torrente sau linkuri magnet, nu se face niciuna dintre aceste conexiuni.

## 5. Servicii pe care alegi să le folosești

- Când alegi fișiere dintr-un link, lista de fișiere este cerută de la GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain sau de la serverul introdus de tine.
- Când elimini segmentele sponsorizate, primele patru caractere ale unei amprente (SHA-256) a ID-ului videoclipului YouTube sunt trimise la sponsor.ajay.app. Aplicația îți găsește videoclipul pe Mac-ul tău.
- Abonamentele contactează fiecare adresă la care te-ai abonat o dată pe oră, cât timp aplicația este deschisă.
- Dacă activezi lista publică de trackere, ea se descarcă de pe GitHub o dată pe zi. Torrentele private nu o folosesc.
- Dacă activezi verificarea versiunii, aplicația întreabă GitHub o dată pe zi care este cel mai nou număr de versiune.
- Pluginurile pot contacta site-urile pe care le declară. Aplicația arată aceste site-uri înainte să adaugi un plugin.

## 6. Telefon, linie de comandă și asistenți AI

- Toate acestea sunt dezactivate inițial. Linia de comandă și interfața aria2 funcționează doar pe acest Mac. Pagina pentru telefon este oferită rețelei tale locale chiar de Mac-ul tău, nu prin alt server.
- Cererile telefonului sunt semnate, dar nu criptate, așa că alte persoane din aceeași rețea pot vedea numele fișierelor și linkurile. Cheile sunt în dosarul FluxLocal și poți revoca oricând toate telefoanele.
- Un asistent AI pe care îl conectezi poate vedea lista ta de descărcări. Pentru ce face cu ea se aplică politica de confidențialitate a furnizorului său.

## 7. Drepturile tale

- Legile privind confidențialitatea îți dau drepturi asupra datelor tale personale, cum ar fi să le vezi, să le corectezi, să le ștergi și să le transferi sau să te opui folosirii ori vânzării lor. Exemple sunt GDPR în Uniunea Europeană și în Regatul Unit, CCPA în California, LGPD în Brazilia, PIPL în China, APPI în Japonia, PIPA în Coreea de Sud și DPDP Act în India.
- Autorul nu deține date despre tine și nu ia decizii automate despre tine. Poți vedea, modifica, copia și șterge totul singur, pe Mac-ul tău, fără să întrebi pe nimeni. Nici de la copii nu se colectează date.
- Pentru datele deținute de un site sau serviciu pe care l-ai folosit, contactează acel site sau serviciu. Poți depune și o plângere la autoritatea de protecție a datelor din locul în care trăiești.

## 8. Ștergerea datelor tale

1. Elimină conturile salvate din Opțiuni → Autentificări pe site-uri. Parolele lor din portchei sunt șterse odată cu ele.
2. Elimină extensia din pagina de extensii a browserului.
3. Închide și șterge aplicația, apoi șterge dosarul FluxLocal.

Fișierele descărcate nu sunt afectate.

## 9. GitHub și modificări

- Dacă descarci aplicația de pe GitHub sau scrii proiectului acolo, se aplică politica de confidențialitate GitHub. Ce publici acolo este public, așa că nu include linkuri private sau parole.
- Dacă această politică se schimbă în mod important, noua versiune a aplicației îți cere să o citești din nou. Dacă o traducere diferă de textul în engleză, se aplică textul în engleză, cu excepția cazului în care legea din locul în care trăiești prevede altfel.
