# Polityka prywatności · Mac Download Manager

<!--nav-->

[Warunki użytkowania](TERMS.pl.md) · [Mac Download Manager](../i18n/README.pl.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · **Polski** · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Data wejścia w życie: 2026-12-30

## W skrócie

- Autor nie otrzymuje, nie zbiera, nie sprzedaje ani nie udostępnia twoich danych.
- Nie ma kont, reklam ani analizy użycia, a autor nie prowadzi żadnego serwera.
- Pobrane pliki, historia i ustawienia pozostają na twoim Macu.
- Aplikacja łączy się tylko z witrynami, z których pobierasz, i z usługami, których chcesz używać.

Ta polityka dotyczy programu Mac Download Manager („aplikacja”) i jego rozszerzenia do przeglądarki.

## 1. Co pozostaje na twoim Macu

- Pobrane pliki, linki, adresy stron źródłowych, ustawienia, nieukończone pliki, subskrypcje, wtyczki i tożsamości serwerów SFTP. Pozostają w folderze Library/Application Support/FluxLocal, dopóki ich nie usuniesz.
- Konta zapisane w Opcje → Loginy do witryn. Hasła są w pęku kluczy macOS i służą tylko do wybranych przez ciebie witryn. Nazwa użytkownika i hasło podane dla jednego pobierania pozostają tylko w pamięci do zamknięcia aplikacji.
- Zapisane hasła do archiwów. Ten plik może odczytać tylko twoje konto na Macu, ale nie jest on zaszyfrowany.
- Statystyki: ile ukończono każdego dnia z każdej witryny, przez maksymalnie 400 dni. Możesz je wyczyścić na ich stronie.
- Mowa do napisów. Jest rozpoznawana na twoim Macu i nigdy nie jest wysyłana. macOS może pobrać model mowy od Apple.
- Kopie zapasowe ustawień, zapisywane tylko tam, gdzie wybierzesz. Zawierają subskrypcje, reguły witryn i foldery, więc traktuj je jako prywatne.
- Schowek jest odczytywany tylko po włączeniu „Obserwuj schowek w poszukiwaniu odnośników”.
- Jeśli wybierzesz skrót uruchamiany po każdym pobraniu, otrzyma on ukończony plik.

## 2. Rozszerzenie do przeglądarki

Aby znajdować filmy i przejmować pobieranie, rozszerzenie potrzebuje dostępu do stron otwieranych w Chrome lub innej przeglądarce opartej na Chromium.

- Odczytuje adresy filmów, jakości, tytuły i typy odpowiedzi, aby pokazać przycisk pobierania.
- Przekazuje aplikacji na twoim Macu link, nazwę, rozmiar, adres strony źródłowej lub zawartość tego, co chcesz pobrać.
- Pliki wymagające logowania pobiera przeglądarka w ramach bieżącej sesji. Rozszerzenie nie odczytuje ani nie zapisuje plików cookie i haseł.
- Zapisuje ustawienia, takie jak położenie przycisku, oraz losową liczbę służącą do wznawiania pobierania.

Rozszerzenie nie wysyła niczego z tego autorowi, nie używa tego do reklam i tego nie sprzedaje. Spełnia wymagania ograniczonego użycia z zasad Chrome Web Store dotyczących danych użytkowników. „Kopiuj diagnostykę” umieszcza w schowku tylko wersję rozszerzenia, godzinę, nazwę witryny i stan odtwarzacza, bez pełnych linków. Ty decydujesz, czy je udostępnić.

## 3. Witryny, z których pobierasz

- Aplikacja łączy się bezpośrednio z witryną, na której znajduje się plik lub film, oraz z jej serwerami treści. Mogą one widzieć twój adres IP, a czasem adres strony źródłowej, tak jak przy korzystaniu z przeglądarki. Mogą znajdować się w innych krajach i obowiązują ich własne zasady prywatności.
- Jeśli ustawisz proxy, zwykłe pobieranie plików będzie przez nie przechodzić. Filmy, pobieranie witryn, listy plików, subskrypcje, wtyczki, SFTP i BitTorrent go nie używają.

## 4. BitTorrent

- **W sieci BitTorrent inne osoby mogą widzieć twój adres IP i to, co pobierasz.** W przypadku torrenta lub linku magnet aplikacja łączy się z jego trackerami, z osobami udostępniającymi te same treści i z publiczną siecią BitTorrent (DHT), do której dołącza przez dht.transmissionbt.com.
- Prywatne torrenty nie używają DHT. Ostatnie adresy DHT są w folderze FluxLocal. Jeśli włączysz dalsze udostępnianie, ukończony torrent jest wysyłany do osiągnięcia wybranego współczynnika, maksymalnie przez 24 godziny lub do zamknięcia aplikacji. Jeśli nigdy nie używasz torrentów ani linków magnet, żadne z tych połączeń nie powstaje.

## 5. Usługi, których chcesz używać

- Przy wybieraniu plików z linku lista plików jest pobierana z GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain lub z podanego przez ciebie serwera.
- Przy usuwaniu fragmentów sponsorowanych pierwsze cztery znaki odcisku (SHA-256) identyfikatora filmu z YouTube są wysyłane do sponsor.ajay.app. Aplikacja odnajduje twój film na twoim Macu.
- Subskrypcje sprawdzają każdy subskrybowany adres raz na godzinę, gdy aplikacja jest otwarta.
- Jeśli włączysz publiczną listę trackerów, jest ona pobierana z GitHub raz dziennie. Prywatne torrenty jej nie używają.
- Jeśli włączysz sprawdzanie wersji, aplikacja raz dziennie pyta GitHub o numer najnowszej wersji.
- Wtyczki mogą łączyć się z witrynami, które deklarują. Aplikacja pokazuje te witryny przed dodaniem wtyczki.

## 6. Telefon, wiersz poleceń i asystenci AI

- Wszystko to jest domyślnie wyłączone. Wiersz poleceń i interfejs aria2 działają tylko na tym Macu. Stronę dla telefonu udostępnia w sieci lokalnej twój Mac, bez żadnego innego serwera.
- Żądania z telefonu są podpisane, ale nie zaszyfrowane, więc inne osoby w tej samej sieci mogą zobaczyć nazwy plików i linki. Klucze są w folderze FluxLocal i w każdej chwili możesz unieważnić wszystkie telefony.
- Podłączony asystent AI widzi twoją listę pobierania. Do tego, co z nią zrobi, stosuje się polityka prywatności jego dostawcy.

## 7. Twoje prawa

- Przepisy o prywatności dają ci prawa do twoich danych osobowych, takie jak wgląd, poprawianie, usuwanie i przenoszenie albo sprzeciw wobec ich użycia lub sprzedaży. Przykłady to GDPR (RODO) w Unii Europejskiej i Wielkiej Brytanii, CCPA w Kalifornii, LGPD w Brazylii, PIPL w Chinach, APPI w Japonii, PIPA w Korei Południowej i DPDP Act w Indiach.
- Autor nie ma żadnych danych o tobie i nie podejmuje wobec ciebie zautomatyzowanych decyzji. Wszystko możesz samodzielnie przejrzeć, zmienić, skopiować i usunąć na swoim Macu, nie pytając nikogo. Nie są też zbierane żadne dane od dzieci.
- W sprawie danych przechowywanych przez witrynę lub usługę, z której korzystasz, skontaktuj się z tą witryną lub usługą. Możesz też złożyć skargę do organu ochrony danych w miejscu zamieszkania.

## 8. Usuwanie danych

1. Usuń zapisane konta w Opcje → Loginy do witryn. Razem z nimi zostaną usunięte ich hasła z pęku kluczy.
2. Usuń rozszerzenie na stronie rozszerzeń przeglądarki.
3. Zamknij i usuń aplikację, a następnie usuń folder FluxLocal.

Pobrane pliki pozostają bez zmian.

## 9. GitHub i zmiany

- Jeśli pobierasz aplikację z GitHub lub piszesz tam do projektu, obowiązuje polityka prywatności GitHub. To, co tam publikujesz, jest publiczne, więc nie podawaj prywatnych linków ani haseł.
- Jeśli ta polityka zmieni się w istotny sposób, nowa wersja aplikacji poprosi o ponowne jej przeczytanie. Jeśli tłumaczenie różni się od tekstu angielskiego, obowiązuje tekst angielski, chyba że prawo w miejscu zamieszkania stanowi inaczej.
