<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Un gestionnaire de téléchargement gratuit pour Mac.**<br>Enregistrez les vidéos du web dans la qualité de votre choix et reprenez les gros téléchargements là où ils se sont arrêtés.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Ce que vous pouvez faire](#use) · [Installer Mac Download Manager](#install) · [Fonctions](#features) · [Limites](#limits) · [Documentation](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · **Français** · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Enregistrez la vidéo que vous regardez">

<sub>Enregistré dans l’app avec un film de démonstration. Le téléchargement est accéléré.</sub>

</div>

<a id="use"></a>

## Ce que vous pouvez faire

### Enregistrez la vidéo que vous regardez

Lancez la lecture, cliquez sur le bouton du lecteur et choisissez la qualité.

### Terminez les gros téléchargements sans tout recommencer

Le Wi-Fi a coupé ou le Mac s’est mis en veille ? L’app continue toute seule. Vous pouvez aussi mettre en pause et revenir plus tard. Si un lien a expiré, collez-en un nouveau et reprenez au même endroit.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Terminez les gros téléchargements sans tout recommencer">

</div>

### D’autres idées

- **Gardez tout ce qu’il y a sur une page.** L’app liste les images, vidéos et fichiers : cochez ceux que vous voulez.
- **Suivez un podcast, une chaîne ou une playlist.** Abonnez-vous une fois : les nouveautés se téléchargent tant que l’app est ouverte.
- **Téléchargez pendant la nuit.** Mettez tout en file d’attente et fixez une heure de début. Le Mac peut s’éteindre à la fin.
- **Gardez seulement le son, ou une scène.** Enregistre en M4A ou MP3, découpe des extraits et crée des sous-titres à partir de la voix.
- **Choisissez des fichiers sur GitHub, Hugging Face ou Google Drive.** Collez le lien et cochez ceux que vous voulez.
- **Utilisez votre téléphone ou un assistant IA.** Les deux peuvent ajouter des téléchargements.

<a id="install"></a>

## Installer Mac Download Manager

Nécessite un Mac avec puce Apple (M1 ou ultérieure) et macOS 14 ou ultérieur.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Le script télécharge la dernière version, vérifie son SHA-256 et l’installe. Pour mettre à jour, quittez l’app et relancez la même ligne. Cette méthode évite en général le contrôle de macOS sur les apps téléchargées : vous pouvez d’abord lire [install.sh](../../install.sh).

### Image disque

1. [Image disque (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Faites glisser Mac Download Manager dans le dossier « **Applications** ».
3. Ouvrez Mac Download Manager depuis « **Applications** ». macOS indique que le développeur ne peut pas être vérifié. Cliquez sur « **Terminé** ».
4. Ouvrez « **Réglages Système** » → « **Confidentialité et sécurité** », descendez jusqu’à Mac Download Manager et cliquez sur « **Ouvrir quand même** ». À faire une seule fois.
5. Choisissez votre langue, puis lisez et acceptez les conditions.

### Connecter un navigateur

Suivez les étapes dans Mac Download Manager pour connecter Chrome :

1. Ouvrez Chrome, collez chrome://extensions dans la barre d’adresse et appuyez sur Entrée.
2. Activez le « Mode développeur » en haut à droite de la page et laissez-le activé.
3. Faites glisser le dossier Mac Download Manager Extension du Finder vers cette page.

<a id="features"></a>

## Fonctions

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-fr-dark.webp">
  <img src="images/main-fr.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rapide.** Divise les gros fichiers en segments, avec jusqu’à 32 connexions par fichier.
- **Téléchargement :** plusieurs adresses pour un fichier, files d’attente et planificateur, liens par lots ou numérotés, Metalink, BitTorrent et liens magnet, sommes MD5 et SHA.
- **Sources :** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, aspirateur de sites et modules.
- **Vidéo et son :** enregistrement des directs HLS, extraits, sous-titres, listes de lecture, M4A et MP3, compression HEVC, GIF et sous-titres créés à partir de la voix sur votre Mac (macOS 26 ou ultérieur).
- **Organisation et automatisation :** catégories, noms automatiques, règles par site, extraction d’archives, recherche de doublons, abonnements, limites de débit par horaire, raccourcis et sauvegarde des réglages.
- **Contrôle :** téléphone, ligne de commande, assistants IA (MCP) et scripts aria2. Tout est désactivé par défaut.
- **Privé.** Ni compte, ni publicité, ni mesure d’audience. L’extension ne lit pas les cookies.

<a id="limits"></a>

## Limites

- Les contenus protégés par DRM, comme Netflix et Spotify, ne sont pas pris en charge. L’app ne contourne ni paiement, ni connexion, ni vérification humaine.
- Les sites changent souvent et tous ne fonctionneront pas. L’app n’a été testée que sur un seul Mac, et les traductions n’ont pas été relues par des locuteurs natifs.

<a id="documentation"></a>

## Documentation

Les guides détaillés sont en anglais et en chinois :

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licence

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratuit pour un usage non commercial uniquement. Il est interdit de le vendre, d’en faire payer l’accès ou de l’intégrer à un produit payant. Conservez le Required Notice de LICENSE lorsque vous le partagez.

Ne téléchargez que des contenus qui vous appartiennent ou que vous avez le droit de télécharger. Le logiciel est fourni tel quel, sans garantie. Ce projet n’est pas affilié à Apple Inc. Mac et macOS sont des marques d’Apple Inc.

[Conditions d’utilisation](../legal/TERMS.fr.md) · [Politique de confidentialité](../legal/PRIVACY.fr.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
