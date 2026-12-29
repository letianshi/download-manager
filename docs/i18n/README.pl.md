<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Bezpłatny menedżer pobierania na Maca.**<br>Zapisuj filmy z sieci w wybranej jakości i wznawiaj duże pobierania tam, gdzie się zatrzymały.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Co możesz z nim zrobić](#use) · [Zainstaluj Mac Download Manager](#install) · [Funkcje](#features) · [Ograniczenia](#limits) · [Dokumentacja](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · **Polski** · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Zapisz film, który oglądasz">

<sub>Nagrano w aplikacji na przykładowym filmie. Samo pobieranie jest przyspieszone.</sub>

</div>

<a id="use"></a>

## Co możesz z nim zrobić

### Zapisz film, który oglądasz

Odtwórz go, kliknij przycisk na odtwarzaczu i wybierz jakość.

### Kończ duże pobierania bez zaczynania od nowa

Zniknęło Wi-Fi albo Mac się uśpił? Aplikacja sama kontynuuje. Możesz też wstrzymać pobieranie i wrócić później. Jeśli link wygasł, wklej nowy i kontynuuj od tego samego miejsca.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Kończ duże pobierania bez zaczynania od nowa">

</div>

### Więcej pomysłów

- **Zachowaj wszystko ze strony.** Pokazuje obrazy, filmy i pliki, a ty zaznaczasz te, które chcesz.
- **Śledź podcast, kanał lub playlistę.** Zasubskrybuj raz, a nowości będą się pobierać, gdy aplikacja jest otwarta.
- **Pobieraj w nocy.** Dodaj wszystko do kolejki i ustaw godzinę rozpoczęcia. Na koniec Mac może się wyłączyć.
- **Zachowaj sam dźwięk lub jedną scenę.** Zapisuje M4A lub MP3, wycina fragmenty i tworzy napisy z mowy.
- **Wybieraj pliki z GitHub, Hugging Face lub Google Drive.** Wklej link i zaznacz te, które chcesz.
- **Używaj telefonu lub asystenta AI.** Oba mogą dodawać pobierania.

<a id="install"></a>

## Zainstaluj Mac Download Manager

Wymaga Maca z układem Apple (M1 lub nowszym) i systemu macOS 14 lub nowszego.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Skrypt pobiera najnowszą wersję, sprawdza jej SHA-256 i ją instaluje. Aby zaktualizować, zakończ aplikację i uruchom ten sam wiersz. Ta metoda zwykle pomija kontrolę macOS dla pobranych aplikacji, więc możesz najpierw przeczytać [install.sh](../../install.sh).

### Obraz dysku

1. [Obraz dysku (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Przeciągnij Mac Download Manager do folderu „**Aplikacje**”.
3. Otwórz Mac Download Manager z folderu „**Aplikacje**”. macOS poinformuje, że nie może zweryfikować dewelopera. Kliknij „**Gotowe**”.
4. Otwórz „**Ustawienia systemowe**” → „**Prywatność i ochrona**”, przewiń w dół do Mac Download Manager i kliknij „**Otwórz mimo to**”. Wystarczy zrobić to raz.
5. Wybierz język, a potem przeczytaj i zaakceptuj warunki.

### Połącz przeglądarkę

Wykonaj kroki podane we Mac Download Manager, aby połączyć Chrome:

1. Otwórz Chrome, wklej chrome://extensions w pasku adresu i naciśnij Return.
2. Włącz „Tryb dewelopera” w prawym górnym rogu strony i pozostaw go włączonym.
3. Przeciągnij folder Mac Download Manager Extension z Findera na tę stronę.

<a id="features"></a>

## Funkcje

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-pl-dark.webp">
  <img src="images/main-pl.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Szybki.** Dzieli duże pliki na segmenty i używa do 32 połączeń na plik.
- **Pobieranie:** kilka adresów jednego pliku, kolejki i harmonogram, linki zbiorcze i numerowane, Metalink, BitTorrent i linki magnet, sumy MD5 i SHA.
- **Źródła:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, pobieranie witryn i wtyczki.
- **Wideo i dźwięk:** nagrywanie transmisji HLS, fragmenty, napisy, playlisty, M4A i MP3, kompresja HEVC, GIF oraz napisy z mowy tworzone na Macu (macOS 26 lub nowszy).
- **Porządek i automatyzacja:** kategorie, automatyczne nazwy, reguły witryn, rozpakowywanie, wyszukiwanie duplikatów, subskrypcje, limity prędkości według godzin, skróty i kopia ustawień.
- **Sterowanie:** telefon, wiersz poleceń, asystenci AI (MCP) i skrypty aria2. Domyślnie wszystko jest wyłączone.
- **Prywatny.** Bez konta, reklam i analizy użycia. Rozszerzenie nie odczytuje plików cookie.

<a id="limits"></a>

## Ograniczenia

- Treści chronione DRM, takie jak Netflix i Spotify, nie są obsługiwane. Aplikacja nie omija płatności, logowania ani weryfikacji człowieka.
- Witryny często się zmieniają, więc nie każda zadziała. Aplikację sprawdzono dotąd na jednym Macu, a tłumaczeń nie przejrzeli rodzimi użytkownicy języka.

<a id="documentation"></a>

## Dokumentacja

Szczegółowe poradniki są po angielsku i chińsku:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licencja

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Bezpłatny tylko do użytku niekomercyjnego. Nie wolno go sprzedawać, pobierać opłat za dostęp ani dołączać do płatnego produktu. Udostępniając go, zachowaj Required Notice z pliku LICENSE.

Pobieraj tylko treści, które należą do ciebie lub które wolno ci pobrać. Oprogramowanie jest dostarczane bez gwarancji. Projekt nie jest powiązany z Apple Inc. Mac i macOS są znakami towarowymi Apple Inc.

[Warunki użytkowania](../legal/TERMS.pl.md) · [Polityka prywatności](../legal/PRIVACY.pl.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
