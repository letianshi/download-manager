<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Download Manager <sub>for macOS</sub>

**Un manager de descărcări gratuit pentru Mac.**<br>Salvează videoclipuri de pe web la calitatea dorită și reia descărcările mari de unde au rămas.

<a href="https://github.com/letianshi/download-manager/releases/latest"><img src="../images/buttons/download-ro.webp" height="60" alt="Descarcă pentru Mac"></a>

[![Release](https://img.shields.io/github/v/release/letianshi/download-manager?label=release&color=1f6feb)](https://github.com/letianshi/download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon, Intel](https://img.shields.io/badge/Mac-Apple%20silicon%20%7C%20Intel-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

<details>
<summary>🌐 English · 简体中文 · Español · العربية · 日本語 · +27</summary>

<br>

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · **Română** · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

</details>

<img src="../images/demo-video-en.gif" width="900" alt="Salvează videoclipul la care te uiți">

<sub>Înregistrat în aplicație cu un film de exemplu. Descărcarea este accelerată.</sub>

<table>
<tr>
<td align="center" valign="top" width="25%"><img src="../images/number-connections.svg" height="48" alt="32"><br>conexiuni pentru un singur fișier</td>
<td align="center" valign="top" width="25%"><img src="../images/number-accounts.svg" height="48" alt="0"><br>conturi, reclame și urmărire</td>
<td align="center" valign="top" width="25%"><img src="../images/number-languages.svg" height="48" alt="32"><br>limbi</td>
<td align="center" valign="top" width="25%"><img src="../images/number-price.svg" height="48" alt="0"><br><b>Gratuit</b><br>pentru uz necomercial</td>
</tr>
</table>

[Ce poți face cu el](#use) · [Instalați Download Manager](#install) · [Funcții](#features) · [Limite](#limits) · [Întrebări frecvente](#faq) · [Documentație](#documentation)

</div>

<a id="use"></a>

## Ce poți face cu el

### Salvează videoclipul la care te uiți

Pornește-l, fă clic pe butonul de pe player și alege calitatea.

### Termină descărcările mari fără să o iei de la capăt

A căzut Wi-Fi-ul sau Mac-ul a intrat în repaus? Aplicația continuă singură. Poți și să pui pauză și să revii mai târziu. Dacă un link a expirat, lipește unul nou și continuă din același punct.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Termină descărcările mari fără să o iei de la capăt">

</div>

### Alte idei

- **Păstrează tot ce este pe o pagină.** Îi listează imaginile, videoclipurile și fișierele, iar tu bifezi ce vrei.
- **Urmărește un podcast, un canal sau o listă de redare.** Abonează-te o dată, iar noutățile se descarcă cât timp aplicația este deschisă.
- **Descarcă peste noapte.** Pune totul în coadă și alege o oră de început. La final, Mac-ul se poate închide.
- **Păstrează doar sunetul sau o scenă.** Salvează M4A sau MP3, decupează fragmente și face subtitrări din vorbire.
- **Alege fișiere de pe GitHub, Hugging Face sau Google Drive.** Lipește linkul și bifează ce vrei.
- **Folosește telefonul sau un asistent AI.** Amândoi pot adăuga descărcări.
- **Lăsați treaba unui NAS.** Instalați acolo micul server. Mac-ul sau telefonul trimite linkurile, iar el descarcă și cu Mac-ul oprit.

<a id="look"></a>

## Vezi cum arată

<table>
<tr>
<td width="50%" valign="top"><img src="../images/progress-en.webp" alt=""><br><b>Toate conexiunile la vedere</b>, cu viteza și timpul rămas</td>
<td width="50%" valign="top"><img src="../images/video-en.webp" alt=""><br><b>Alege calitatea</b> direct pe videoclip</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/pick-en.webp" alt=""><br><b>Ia doar fișierele de care ai nevoie</b> de pe GitHub, Hugging Face și altele</td>
<td width="50%" valign="top"><img src="../images/feeds-en.webp" alt=""><br><b>Urmărește podcasturi și canale</b> și primește automat episoadele noi</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="../images/phone-en.webp" alt=""><br><b>Trimite linkuri de pe telefon</b> prin propria rețea Wi-Fi</td>
<td width="50%" valign="top"><img src="../images/stats-en.webp" alt=""><br><b>Vezi ce ai descărcat</b>, cu date păstrate doar pe Mac-ul tău</td>
</tr>
</table>

<a id="install"></a>

## Instalați Download Manager

Necesită macOS 14 sau mai nou. Există o versiune pentru cip Apple (M1 sau mai nou) și una pentru Intel.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/download-manager/raw/main/install.sh | bash
```

Scriptul descarcă ultima versiune, îi verifică SHA-256 și o instalează. Pentru actualizare, închide aplicația și rulează din nou aceeași linie. Metoda omite de obicei verificarea macOS pentru aplicațiile descărcate, așa că poți citi mai întâi [install.sh](../../install.sh).

### Imagine de disc

1. [Imagine de disc (.dmg)](https://github.com/letianshi/download-manager/releases/latest)
2. Trageți Download Manager în dosarul „**Aplicații**”.
3. Deschideți Download Manager din „**Aplicații**”. macOS anunță că nu poate verifica dezvoltatorul. Faceți clic pe „**OK**”.
4. Deschideți „**Configurări sistem**” → „**Intimitate și securitate**”, derulați până la Download Manager și faceți clic pe „**Deschideți oricum**”. Se face o singură dată.
5. Alegeți limba, apoi citiți și acceptați termenii.

### Conectează un browser

Urmați pașii din Download Manager pentru a conecta Chrome:

1. Deschideți Chrome, lipiți chrome://extensions în bara de adrese și apăsați Return.
2. Activați „Modul pentru dezvoltatori” din dreapta sus a paginii și lăsați-l activat.
3. Trageți dosarul Download Manager Extension din Finder pe acea pagină.

<a id="features"></a>

## Funcții

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ro-dark.webp">
  <img src="images/main-ro.webp" width="900" alt="Download Manager">
</picture>

</div>

- **Rapid.** Împarte fișierele mari în segmente, cu până la 32 de conexiuni pe fișier.
- **Descărcare:** mai multe adrese pentru un fișier, cozi și planificator, linkuri multiple și numerotate, Metalink, BitTorrent și linkuri magnet, sume MD5 și SHA.
- **Surse:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, captură de site-uri și pluginuri.
- **Video și sunet:** înregistrare HLS/DASH în direct, fragmente, subtitrări, liste de redare, M4A și MP3, compresie HEVC, GIF și subtitrări din vorbire pe Mac (macOS 26 sau mai nou).
- **Organizare și automatizare:** categorii, nume automate, reguli pe site, extragerea arhivelor, căutarea duplicatelor, abonamente, limite de viteză pe ore, scurtături și copie a setărilor.
- **Control:** telefon, linie de comandă, asistenți AI (MCP) și scripturi aria2. La început totul este dezactivat.
- **În plus:** schimb de fișiere cu dispozitive din apropiere (LocalSend), descărcarea galeriilor de imagini, extragerea câtorva fișiere dintr-un ZIP online, traducerea subtitrărilor pe Mac (macOS 15 sau mai nou), împărțirea videoclipurilor pe capitole, crearea de torrente și descărcarea numai prin VPN.
- Așteaptă începerea transmisiunilor anunțate, unește mai multe fragmente, încadrează un videoclip într-o dimensiune și salvează versuri, descrieri și date pentru biblioteca media.
- Folosește mai multe rețele deodată, programează cozile pe zile ale săptămânii, limitează descărcările per site și trimite un mesaj la final.
- **Privat.** Fără cont, fără reclame și fără analiza utilizării. Extensia nu citește cookie-urile.

<a id="limits"></a>

## Limite

- Conținutul protejat cu DRM, precum Netflix și Spotify, nu este acceptat. Aplicația nu ocolește plata, autentificarea sau verificarea umană.
- Site-urile se schimbă des și nu toate vor funcționa. Aplicația a fost testată până acum pe un singur Mac, iar traducerile nu au fost revizuite de vorbitori nativi.
- Versiunea pentru Intel nu a fost încă încercată pe un Mac cu Intel.

<a id="faq"></a>

## Întrebări frecvente

<details>
<summary><b>Chiar este gratuită?</b></summary>

Da, pentru uz necomercial. Nu există perioadă de probă, cod de activare sau cont.

</details>

<details>
<summary><b>De ce mă avertizează macOS?</b></summary>

Aplicația nu este notarizată de Apple, pentru că asta cere un cont de dezvoltator plătit. Codul sursă este public, iar fiecare versiune are o sumă de control.

</details>

<details>
<summary><b>Funcționează cu orice site?</b></summary>

Nu. Site-urile se schimbă des, iar conținutul protejat, ca cel de la Netflix și Spotify, nu este acceptat.

</details>

<details>
<summary><b>Pot descărca orice videoclip?</b></summary>

Nu. Salvează doar ce este al tău, ce ai permisiunea să salvezi sau ce permite legea. Se aplică și termenii site-ului.

</details>

<details>
<summary><b>Cum o elimin?</b></summary>

Elimină extensia, șterge aplicația, apoi dosarul Library/Application Support/FluxLocal.

</details>

<a id="documentation"></a>

## Documentație

Ghidurile detaliate sunt în engleză și chineză:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Server for a NAS](../server.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)
- [Contributing](../../CONTRIBUTING.md)
- [Security](../../SECURITY.md)

<a id="license"></a>

## Licență

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratuit doar pentru uz necomercial. Nu este permis să o vinzi, să ceri bani pentru acces sau să o incluzi într-un produs plătit. Păstrează Required Notice din LICENSE când o distribui.

Descarcă doar conținut care îți aparține sau pe care ai voie să îl descarci. Software-ul este oferit ca atare, fără garanție. Proiectul nu este afiliat cu Apple Inc. Mac și macOS sunt mărci comerciale ale Apple Inc.

[Termeni de utilizare](../legal/TERMS.ro.md) · [Politica de confidențialitate](../legal/PRIVACY.ro.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
