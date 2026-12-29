<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Un manager de descărcări pentru macOS, cu mai multe conexiuni pe fișier.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Instalați Mac Download Manager](#install) · [Funcții](#features) · [Limite](#limits) · [Documentație](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · **Română** · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ro-dark.webp">
  <img src="images/main-ro.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rapid.** Împarte fișierele mari în segmente, cu până la 32 de conexiuni pe fișier.
- **Rezistent la întreruperi.** Continuă după pierderea conexiunii sau după repaus. Dacă un link expiră, dă unul nou și mergi mai departe. Înainte de a uni părțile verifică dacă fișierul nu s-a schimbat.
- **Lucrează cu browserul.** Preia descărcările din Chrome și te lasă să alegi calitatea videoclipului direct în pagină.
- **Privat.** Fără cont, fără reclame și fără analiza utilizării. Extensia nu citește cookie-urile.

<a id="install"></a>

## Instalați Mac Download Manager

Necesită un Mac cu cip Apple (M1 sau mai nou) și macOS 14 sau mai nou.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Scriptul descarcă ultima versiune, îi verifică SHA-256 și o instalează. Pentru actualizare, închide aplicația și rulează din nou aceeași linie. Metoda omite de obicei verificarea macOS pentru aplicațiile descărcate, așa că poți citi mai întâi [install.sh](../../install.sh).

### Imagine de disc

1. [Imagine de disc (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Trageți Mac Download Manager în dosarul „**Aplicații**”.
3. Deschideți Mac Download Manager din „**Aplicații**”. macOS anunță că nu poate verifica dezvoltatorul. Faceți clic pe „**OK**”.
4. Deschideți „**Configurări sistem**” → „**Intimitate și securitate**”, derulați până la Mac Download Manager și faceți clic pe „**Deschideți oricum**”. Se face o singură dată.
5. Alegeți limba, apoi citiți și acceptați termenii.

### Conectează un browser

Urmați pașii din Mac Download Manager pentru a conecta Chrome:

1. Deschideți Chrome, lipiți chrome://extensions în bara de adrese și apăsați Return.
2. Activați „Modul pentru dezvoltatori” din dreapta sus a paginii și lăsați-l activat.
3. Trageți dosarul Mac Download Manager Extension din Finder pe acea pagină.

<a id="features"></a>

## Funcții

- **Descărcare:** mai multe adrese pentru un fișier, cozi și planificator, linkuri multiple și numerotate, Metalink, BitTorrent și linkuri magnet, sume MD5 și SHA.
- **Surse:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, captură de site-uri și pluginuri.
- **Video și sunet:** înregistrare HLS în direct, fragmente, subtitrări, liste de redare, M4A și MP3, compresie HEVC, GIF și subtitrări din vorbire pe Mac (macOS 26 sau mai nou).
- **Organizare și automatizare:** categorii, nume automate, reguli pe site, extragerea arhivelor, căutarea duplicatelor, abonamente, limite de viteză pe ore, scurtături și copie a setărilor.
- **Control:** telefon, linie de comandă, asistenți AI (MCP) și scripturi aria2. La început totul este dezactivat.

<a id="limits"></a>

## Limite

- Conținutul protejat cu DRM, precum Netflix și Spotify, nu este acceptat. Aplicația nu ocolește plata, autentificarea sau verificarea umană.
- Site-urile se schimbă des și nu toate vor funcționa. Aplicația a fost testată până acum pe un singur Mac, iar traducerile nu au fost revizuite de vorbitori nativi.

<a id="documentation"></a>

## Documentație

Ghidurile detaliate sunt în engleză și chineză:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licență

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratuit doar pentru uz necomercial. Nu este permis să o vinzi, să ceri bani pentru acces sau să o incluzi într-un produs plătit. Păstrează Required Notice din LICENSE când o distribui.

Descarcă doar conținut care îți aparține sau pe care ai voie să îl descarci. Software-ul este oferit ca atare, fără garanție. Proiectul nu este afiliat cu Apple Inc. Mac și macOS sunt mărci comerciale ale Apple Inc.

[Termeni de utilizare](../../TERMS.md) · [Politica de confidențialitate](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
