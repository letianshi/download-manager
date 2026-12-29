# Adatvédelmi irányelvek · Mac Download Manager

<!--nav-->

[Használati feltételek](TERMS.hu.md) · [Mac Download Manager](../i18n/README.hu.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · **Magyar** · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Hatályos: 2026-12-30

## Röviden

- A szerző nem kapja meg, nem gyűjti, nem adja el és nem osztja meg az Ön adatait.
- Nincsenek fiókok, hirdetések vagy használati elemzések, és a szerző nem üzemeltet szervert.
- A letöltések, az előzmények és a beállítások az Ön Macjén maradnak.
- Az app csak azokhoz a webhelyekhez csatlakozik, ahonnan letölt, és azokhoz a szolgáltatásokhoz, amelyeket használni szeretne.

Ez a tájékoztató a Mac Download Manager appra („az app”) és annak böngészőbővítményére vonatkozik.

## 1. Ami az Ön Macjén marad

- Letöltések, linkek, a forrásoldalak címei, beállítások, befejezetlen fájlok, feliratkozások, bővítmények és az SFTP-kiszolgálók azonosítói. A Library/Application Support/FluxLocal mappában maradnak, amíg nem törli őket.
- Az itt mentett fiókok: Beállítások → Webhely-bejelentkezések. A jelszavak a macOS kulcskarikáján vannak, és csak az Ön által választott webhelyekhez használja őket az app. Az egyetlen letöltéshez megadott felhasználónév és jelszó csak a memóriában marad, amíg ki nem lép az appból.
- A mentett archívumjelszavak. Ezt a fájlt csak az Ön Mac-fiókja olvashatja, de nincs titkosítva.
- Statisztikák: naponta mennyi letöltés fejeződött be az egyes webhelyekről, legfeljebb 400 napig. A saját oldalukon törölheti őket.
- A feliratokhoz használt beszéd. A felismerés az Ön Macjén történik, a hang soha nem kerül feltöltésre. A macOS letölthet egy beszédmodellt az Apple kiszolgálóiról.
- A beállítások biztonsági másolatai, amelyek csak oda kerülnek, ahová Ön választja. Tartalmazzák a feliratkozásokat, a webhelyszabályokat és a mappákat, ezért kezelje őket bizalmasan.
- Az app csak akkor olvassa a vágólapot, ha bekapcsolja ezt: „Letöltési linkek figyelése a vágólapon”.
- Ha olyan parancsot választ, amely minden letöltés után lefut, az megkapja a kész fájlt.

## 2. Böngészőbővítmény

A videók megtalálásához és a letöltések átvételéhez a bővítménynek hozzá kell férnie a Chrome-ban vagy más, Chromium alapú böngészőben megnyitott oldalakhoz.

- A letöltés gomb megjelenítéséhez olvassa a videók címét, minőségét, nevét és a válaszok típusát.
- Átadja az Ön Macjén lévő appnak annak linkjét, nevét, méretét, forrásoldalának címét vagy tartalmát, amit le szeretne tölteni.
- A bejelentkezést igénylő fájlokat a böngészővel tölteti le a meglévő munkamenetben. Nem olvas és nem tárol sütiket vagy jelszavakat.
- Olyan beállításokat tárol, mint a gomb helye, valamint egy véletlen számot, amely a letöltések folytatásához kell.

A bővítmény ezekből semmit sem küld a szerzőnek, nem használja hirdetéshez és nem adja el. Megfelel a Chrome Web Store felhasználói adatokra vonatkozó szabályzata korlátozott felhasználási követelményeinek. A(z) „Diagnosztika másolása” csak a bővítmény verzióját, az időt, a webhely nevét és a lejátszó állapotát teszi a vágólapra, teljes linkek nélkül. Ön dönti el, hogy megosztja-e.

## 3. Webhelyek, ahonnan letölt

- Az app közvetlenül csatlakozik a fájlt vagy videót tároló webhelyhez és annak tartalomkiszolgálóihoz. Ezek láthatják az IP-címét és néha a forrásoldal címét, ugyanúgy, mint amikor böngészőt használ. Más országokban is lehetnek, és a saját adatvédelmi szabályzatuk érvényes.
- Ha proxyt állít be, a szokásos fájlletöltések azon keresztül mennek. A videók, a letöltő, a fájllisták, a feliratkozások, a bővítmények, az SFTP és a BitTorrent nem használják.

## 4. BitTorrent

- **BitTorrent esetén mások láthatják az IP-címét és azt, hogy mit tölt le.** Torrent vagy magnet link esetén az app csatlakozik annak trackereihez, az ugyanazt a tartalmat megosztókhoz és a nyilvános BitTorrent-hálózathoz (DHT), amelyhez a dht.transmissionbt.com címen keresztül kapcsolódik.
- A privát torrentek nem használnak DHT-t. A legutóbbi DHT címek a FluxLocal mappában vannak. Ha bekapcsolja a további megosztást, a kész torrent feltöltése a választott arány eléréséig tart, legfeljebb 24 órán át vagy a kilépésig. Ha soha nem használ torrentet vagy magnet linket, ezek a kapcsolatok nem jönnek létre.

## 5. Szolgáltatások, amelyeket használni szeretne

- Amikor egy linkből választ fájlokat, az app a GitHub, a Hugging Face, az Internet Archive, a Google Drive, a pixeldrain vagy a megadott kiszolgáló fájllistáját kéri le.
- A szponzorált részek eltávolításakor a YouTube-videó azonosítójából képzett ujjlenyomat (SHA-256) első négy karaktere kerül a sponsor.ajay.app címre. Az app az Ön Macjén keresi ki a megfelelő videót.
- A feliratkozások óránként egyszer ellenőrzik az összes címet, amíg az app nyitva van.
- Ha bekapcsolja a nyilvános trackerlistát, az naponta egyszer letöltődik a GitHub webhelyéről. A privát torrentek nem használják.
- Ha bekapcsolja a verzióellenőrzést, az app naponta egyszer lekérdezi a legújabb verziószámot a GitHub webhelyéről.
- A bővítmények az általuk megadott webhelyekhez csatlakozhatnak. Az app a bővítmény hozzáadása előtt megmutatja ezeket.

## 6. Telefon, parancssor és MI-asszisztensek

- Ezek alapértelmezés szerint ki vannak kapcsolva. A parancssor és az aria2 felület csak ezen a Macen működik. A telefonos oldalt az Ön Macje szolgáltatja a helyi hálózaton, más kiszolgáló nélkül.
- A telefon kérései alá vannak írva, de nincsenek titkosítva, ezért az azonos hálózaton lévők láthatják a fájlneveket és a linkeket. A kulcsok a FluxLocal mappában vannak, és bármikor visszavonhatja az összes telefon hozzáférését.
- A csatlakoztatott MI-asszisztens láthatja a letöltési listát. Arra, hogy mit tesz vele, a szolgáltatója adatvédelmi szabályzata vonatkozik.

## 7. Az Ön jogai

- Az adatvédelmi törvények jogokat adnak a személyes adataival kapcsolatban, például megtekintheti, helyesbítheti, törölheti és áthelyezheti őket, vagy tiltakozhat a felhasználásuk vagy eladásuk ellen. Ilyen a GDPR az Európai Unióban és az Egyesült Királyságban, a CCPA Kaliforniában, az LGPD Brazíliában, a PIPL Kínában, az APPI Japánban, a PIPA Dél-Koreában és a DPDP törvény Indiában.
- A szerzőnek nincs adata Önről, és nem hoz Önről automatizált döntéseket. Mindent saját maga megnézhet, módosíthat, másolhat és törölhet a saját Macjén, anélkül hogy bárkit megkérdezne. Gyermekektől sem gyűjt adatot.
- Az Ön által használt webhely vagy szolgáltatás által tárolt adatokkal kapcsolatban forduljon az adott webhelyhez vagy szolgáltatáshoz. A lakóhelye szerinti adatvédelmi hatóságnál is panaszt tehet.

## 8. Adatainak törlése

1. Távolítsa el a mentett fiókokat itt: Beállítások → Webhely-bejelentkezések. A kulcskarikán lévő jelszavaik is törlődnek.
2. Távolítsa el a bővítményt a böngésző bővítményoldalán.
3. Lépjen ki az appból és törölje, majd törölje a FluxLocal mappát.

A letöltött fájlokat ez nem érinti.

## 9. GitHub és változások

- Ha az appot a GitHub webhelyéről tölti le, vagy ott ír a projektnek, a GitHub adatvédelmi szabályzata érvényes. Amit ott közzétesz, nyilvános, ezért ne adjon meg privát linkeket és jelszavakat.
- Ha ez a tájékoztató lényegesen megváltozik, az app új verziója kéri, hogy olvassa el újra. Ha egy fordítás eltér az angol szövegtől, az angol szöveg érvényes, kivéve, ha a lakóhelyén érvényes jog másként rendelkezik.
