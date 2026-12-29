<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Διαχειριστής λήψεων για macOS με πολλές συνδέσεις ανά αρχείο.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Εγκατάσταση του Mac Download Manager](#install) · [Δυνατότητες](#features) · [Περιορισμοί](#limits) · [Τεκμηρίωση](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · **Ελληνικά** · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-el-dark.webp">
  <img src="images/main-el.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Γρήγορο.** Χωρίζει τα μεγάλα αρχεία σε τμήματα, με έως 32 συνδέσεις ανά αρχείο.
- **Αντέχει στις διακοπές.** Συνεχίζει μετά από απώλεια σύνδεσης ή ύπνο. Αν ένας σύνδεσμος λήξει, δώστε νέο και συνεχίστε. Πριν ενώσει τα τμήματα ελέγχει ότι το αρχείο δεν άλλαξε.
- **Συνεργάζεται με τον browser.** Αναλαμβάνει τις λήψεις του Chrome και επιλέγετε την ποιότητα του βίντεο απευθείας στη σελίδα.
- **Ιδιωτικό.** Χωρίς λογαριασμό, διαφημίσεις ή ανάλυση χρήσης. Η επέκταση δεν διαβάζει cookies.

<a id="install"></a>

## Εγκατάσταση του Mac Download Manager

Απαιτείται Mac με chip Apple (M1 ή νεότερο) και macOS 14 ή νεότερο.

### Τερματικό

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Το script κατεβάζει την τελευταία έκδοση, ελέγχει το SHA-256 και την εγκαθιστά. Για ενημέρωση, κλείστε την εφαρμογή και εκτελέστε ξανά την ίδια γραμμή. Ο τρόπος αυτός συνήθως παρακάμπτει τον έλεγχο του macOS για εφαρμογές που κατεβάζετε, οπότε μπορείτε πρώτα να διαβάσετε το [install.sh](../../install.sh).

### Εικόνα δίσκου

1. [Εικόνα δίσκου (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Σύρετε το Mac Download Manager στον φάκελο «**Εφαρμογές**».
3. Ανοίξτε το Mac Download Manager από τον φάκελο «**Εφαρμογές**». Το macOS θα αναφέρει ότι δεν μπορεί να επαληθεύσει τον προγραμματιστή. Κάντε κλικ στο «**Τέλος**».
4. Ανοίξτε «**Ρυθμίσεις συστήματος**» → «**Απόρρητο και ασφάλεια**», κάντε κύλιση μέχρι το Mac Download Manager και κλικ στο «**Άνοιγμα οπωσδήποτε**». Χρειάζεται μόνο μία φορά.
5. Επιλέξτε γλώσσα, διαβάστε και αποδεχτείτε τους όρους.

### Σύνδεση προγράμματος περιήγησης

Ακολουθήστε τα βήματα στο Mac Download Manager για να συνδέσετε το Chrome:

1. Ανοίξτε το Chrome, επικολλήστε chrome://extensions στη γραμμή διευθύνσεων και πατήστε Return.
2. Ενεργοποιήστε τη «Λειτουργία για προγραμματιστές» πάνω δεξιά στη σελίδα και αφήστε την ενεργή.
3. Σύρετε τον φάκελο Mac Download Manager Extension από το Finder σε αυτή τη σελίδα.

<a id="features"></a>

## Δυνατότητες

- **Λήψη:** πολλές διευθύνσεις για ένα αρχείο, ουρές και πρόγραμμα, ομαδικοί και αριθμημένοι σύνδεσμοι, Metalink, BitTorrent και σύνδεσμοι magnet, έλεγχος MD5 και SHA.
- **Πηγές:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, λήψη ιστότοπων και πρόσθετα.
- **Βίντεο και ήχος:** εγγραφή ζωντανών HLS, αποσπάσματα, υπότιτλοι, λίστες αναπαραγωγής, M4A και MP3, συμπίεση HEVC, GIF και υπότιτλοι από ομιλία στο Mac σας (macOS 26 ή νεότερο).
- **Οργάνωση και αυτοματισμός:** κατηγορίες, αυτόματα ονόματα, κανόνες ιστότοπων, αποσυμπίεση, εύρεση διπλότυπων, συνδρομές, όρια ταχύτητας ανά ώρα, συντομεύσεις και αντίγραφο ρυθμίσεων.
- **Έλεγχος:** τηλέφωνο, γραμμή εντολών, βοηθοί AI (MCP) και script για aria2. Αρχικά είναι όλα απενεργοποιημένα.

<a id="limits"></a>

## Περιορισμοί

- Δεν υποστηρίζεται περιεχόμενο με DRM, όπως Netflix και Spotify. Η εφαρμογή δεν παρακάμπτει πληρωμές, συνδέσεις λογαριασμού ή επαλήθευση ανθρώπου.
- Οι ιστότοποι αλλάζουν συχνά και δεν θα λειτουργούν όλοι. Η εφαρμογή έχει δοκιμαστεί ως τώρα σε ένα Mac και οι μεταφράσεις δεν έχουν ελεγχθεί από φυσικούς ομιλητές.

<a id="documentation"></a>

## Τεκμηρίωση

Οι αναλυτικοί οδηγοί είναι στα αγγλικά και τα κινεζικά:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Άδεια

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Δωρεάν μόνο για μη εμπορική χρήση. Δεν επιτρέπεται η πώληση, η χρέωση για πρόσβαση ή η ένταξη σε προϊόν επί πληρωμή. Όταν το μοιράζεστε, διατηρήστε το Required Notice του LICENSE.

Κατεβάζετε μόνο περιεχόμενο που σας ανήκει ή που επιτρέπεται να κατεβάσετε. Το λογισμικό παρέχεται ως έχει, χωρίς εγγύηση. Το έργο δεν συνδέεται με την Apple Inc. Τα Mac και macOS είναι εμπορικά σήματα της Apple Inc.

[Όροι χρήσης](../../TERMS.md) · [Πολιτική απορρήτου](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
