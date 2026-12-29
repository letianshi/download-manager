# Politique de confidentialité · Mac Download Manager

<!--nav-->

[Conditions d’utilisation](TERMS.fr.md) · [Mac Download Manager](../i18n/README.fr.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · **Français** · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Date d’entrée en vigueur : 2026-12-30

## En bref

- L’auteur ne reçoit, ne collecte, ne vend et ne partage aucune de vos données.
- Il n’y a ni compte, ni publicité, ni mesure d’usage, et l’auteur n’exploite aucun serveur.
- Vos téléchargements, votre historique et vos réglages restent sur votre Mac.
- L’app ne se connecte qu’aux sites depuis lesquels vous téléchargez et aux services que vous choisissez d’utiliser.

Cette politique s’applique à Mac Download Manager (« l’app ») et à son extension de navigateur.

## 1. Ce qui reste sur votre Mac

- Téléchargements, liens, adresses des pages d’origine, réglages, fichiers inachevés, abonnements, modules et identités des serveurs SFTP. Ils restent dans le dossier Library/Application Support/FluxLocal jusqu’à ce que vous les supprimiez.
- Les comptes que vous enregistrez dans Options → Accès aux sites. Les mots de passe sont dans le trousseau de macOS et ne servent que pour les sites que vous avez choisis. L’identifiant et le mot de passe saisis pour un seul téléchargement ne restent qu’en mémoire, jusqu’à ce que vous quittiez l’app.
- Les mots de passe d’archives que vous enregistrez. Seul votre compte Mac peut lire ce fichier, mais il n’est pas chiffré.
- Statistiques : ce qui a été terminé chaque jour depuis chaque site, pendant 400 jours au plus. Vous pouvez les effacer sur leur page.
- La parole utilisée pour les sous-titres. Elle est reconnue sur votre Mac et jamais envoyée. macOS peut télécharger un modèle vocal auprès d’Apple.
- Les sauvegardes des réglages, enregistrées uniquement où vous le choisissez. Elles contiennent vos abonnements, règles de sites et dossiers : traitez-les comme privées.
- Le presse-papiers n’est lu que si vous activez « Surveiller les liens de téléchargement dans le presse-papiers ».
- Si vous choisissez un raccourci à exécuter après chaque téléchargement, le fichier terminé lui est transmis.

## 2. Extension de navigateur

Pour trouver les vidéos et prendre en charge les téléchargements, l’extension a besoin d’accéder aux pages que vous ouvrez dans Chrome ou un autre navigateur basé sur Chromium.

- Elle lit les adresses des vidéos, les qualités, les titres et les types de réponse pour afficher le bouton de téléchargement.
- Elle transmet à l’app sur votre Mac le lien, le nom, la taille, l’adresse de la page d’origine ou le contenu de ce que vous choisissez de télécharger.
- Pour les fichiers qui exigent une connexion, elle laisse le navigateur les récupérer avec votre session en cours. Elle ne lit et n’enregistre ni cookies ni mots de passe.
- Elle enregistre des réglages comme la position du bouton, ainsi qu’un nombre aléatoire servant à reprendre les téléchargements.

L’extension n’envoie rien de tout cela à l’auteur, ne l’utilise pas pour la publicité et ne le vend pas. Elle respecte les exigences d’utilisation limitée du règlement du Chrome Web Store sur les données utilisateur. « Copier le diagnostic » place seulement dans le presse-papiers la version de l’extension, l’heure, le nom du site et l’état du lecteur, sans lien complet. C’est vous qui décidez de les partager.

## 3. Sites depuis lesquels vous téléchargez

- L’app se connecte directement au site qui héberge le fichier ou la vidéo et à ses serveurs de contenu. Ils peuvent voir votre adresse IP et parfois l’adresse de la page d’origine, comme lorsque vous utilisez un navigateur. Ils peuvent se trouver dans d’autres pays, et leurs propres politiques de confidentialité s’appliquent.
- Si vous définissez un proxy, les téléchargements de fichiers ordinaires passent par lui. Les vidéos, l’aspirateur de sites, les listes de fichiers, les abonnements, les modules, SFTP et BitTorrent ne l’utilisent pas.

## 4. BitTorrent

- **Avec BitTorrent, d’autres personnes peuvent voir votre adresse IP et ce que vous téléchargez.** Pour un torrent ou un lien magnet, l’app se connecte à ses trackers, aux personnes qui partagent le même contenu et au réseau BitTorrent public (DHT), qu’elle rejoint par dht.transmissionbt.com.
- Les torrents privés n’utilisent pas DHT. Les adresses DHT récentes sont conservées dans le dossier FluxLocal. Si vous activez le partage après téléchargement, un torrent terminé est envoyé jusqu’à atteindre le ratio choisi, pendant 24 heures au plus ou jusqu’à ce que vous quittiez l’app. Si vous n’utilisez jamais de torrents ni de liens magnet, aucune de ces connexions n’a lieu.

## 5. Services que vous choisissez d’utiliser

- Quand vous choisissez des fichiers à partir d’un lien, la liste est demandée à GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain ou au serveur que vous avez saisi.
- Quand vous retirez les passages sponsorisés, les quatre premiers caractères d’une empreinte (SHA-256) de l’identifiant de la vidéo YouTube sont envoyés à sponsor.ajay.app. L’app retrouve votre vidéo sur votre Mac.
- Les abonnements consultent chaque adresse à laquelle vous êtes abonné une fois par heure tant que l’app est ouverte.
- Si vous activez la liste publique de trackers, elle est téléchargée depuis GitHub une fois par jour. Les torrents privés ne l’utilisent pas.
- Si vous activez la vérification de version, l’app demande à GitHub le numéro de la dernière version une fois par jour.
- Les modules peuvent contacter les sites qu’ils déclarent. L’app affiche ces sites avant que vous n’ajoutiez un module.

## 6. Téléphone, ligne de commande et assistants IA

- Tout cela est désactivé par défaut. La ligne de commande et l’interface aria2 ne fonctionnent que sur ce Mac. Votre Mac fournit la page pour téléphone à votre réseau local, sans passer par un autre serveur.
- Les requêtes du téléphone sont signées mais pas chiffrées : d’autres personnes sur le même réseau peuvent voir les noms de fichiers et les liens. Les clés sont dans le dossier FluxLocal, et vous pouvez révoquer tous les téléphones à tout moment.
- Un assistant IA que vous connectez peut voir votre liste de téléchargements. La politique de confidentialité de son fournisseur s’applique à ce qu’il en fait.

## 7. Vos droits

- Les lois sur la vie privée vous donnent des droits sur vos données personnelles, comme les consulter, les corriger, les supprimer et les transférer, ou vous opposer à leur utilisation ou à leur vente. Par exemple : le GDPR (RGPD) dans l’Union européenne et au Royaume-Uni, le CCPA en Californie, la LGPD au Brésil, la PIPL en Chine, l’APPI au Japon, la PIPA en Corée du Sud et la loi DPDP en Inde.
- L’auteur ne détient aucune donnée sur vous et ne prend aucune décision automatisée à votre sujet. Vous pouvez tout consulter, modifier, copier et supprimer vous-même sur votre Mac, sans rien demander à personne. Aucune donnée n’est recueillie non plus auprès des enfants.
- Pour les données détenues par un site ou un service que vous avez utilisé, adressez-vous à ce site ou à ce service. Vous pouvez aussi déposer une plainte auprès de l’autorité de protection des données de votre lieu de résidence.

## 8. Supprimer vos données

1. Supprimez les comptes enregistrés dans Options → Accès aux sites. Leurs mots de passe du trousseau sont supprimés avec eux.
2. Supprimez l’extension sur la page des extensions de votre navigateur.
3. Quittez et supprimez l’app, puis supprimez le dossier FluxLocal.

Les fichiers que vous avez téléchargés ne sont pas concernés.

## 9. GitHub et modifications

- Si vous téléchargez l’app depuis GitHub ou y écrivez au projet, la politique de confidentialité de GitHub s’applique. Ce que vous y publiez est public : n’y mettez ni liens privés ni mots de passe.
- Si cette politique change de façon importante, la nouvelle version de l’app vous demandera de la relire. Si une traduction diffère du texte anglais, le texte anglais s’applique, sauf si la loi de votre lieu de résidence en dispose autrement.
