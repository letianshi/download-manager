<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

macOS-க்கான பதிவிறக்க மேலாளர், ஒவ்வொரு கோப்புக்கும் பல இணைப்புகள்.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Mac Download Manager ஐ நிறுவவும்](#install) · [அம்சங்கள்](#features) · [வரம்புகள்](#limits) · [ஆவணங்கள்](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · **தமிழ்** · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ta-dark.webp">
  <img src="images/main-ta.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **வேகமானது.** பெரிய கோப்புகளைப் பகுதிகளாகப் பிரித்து, ஒரு கோப்புக்கு 32 இணைப்புகள் வரை பயன்படுத்துகிறது.
- **தடங்கலைத் தாங்கும்.** இணைப்பு துண்டித்தாலோ உறக்கத்துக்குப் பின்னோ தொடரும். இணைப்பு முகவரி காலாவதியானால் புதியதைக் கொடுத்துத் தொடரலாம். பகுதிகளைச் சேர்க்கும் முன் கோப்பு மாறவில்லை என்று சரிபார்க்கிறது.
- **உலாவியுடன் இயங்கும்.** Chrome பதிவிறக்கங்களை ஏற்கிறது; வீடியோ தரத்தைப் பக்கத்திலேயே தேர்ந்தெடுக்கலாம்.
- **தனியுரிமை.** கணக்கு, விளம்பரம், பயன்பாட்டுப் பகுப்பாய்வு எதுவும் இல்லை. நீட்டிப்பு குக்கீகளைப் படிக்காது.

<a id="install"></a>

## Mac Download Manager ஐ நிறுவவும்

Apple சிப் கொண்ட Mac (M1 அல்லது புதியது), macOS 14 அல்லது புதியது தேவை.

### டெர்மினல்

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

இந்த ஸ்கிரிப்ட் புதிய பதிப்பைப் பதிவிறக்கி, SHA-256 ஐச் சரிபார்த்து நிறுவுகிறது. புதுப்பிக்க, செயலியை விட்டு வெளியேறி அதே வரியை மீண்டும் இயக்கவும். இம்முறை பதிவிறக்கிய செயலிகளுக்கான macOS சோதனையைப் பொதுவாகத் தவிர்க்கும், எனவே முதலில் [install.sh](../../install.sh) ஐப் படிக்கலாம்.

### வட்டுப் படம்

1. [வட்டுப் படம் (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager ஐ “**Applications**” கோப்புறைக்கு இழுக்கவும்.
3. “**Applications**” இலிருந்து Mac Download Manager ஐத் திறக்கவும். உருவாக்குநரைச் சரிபார்க்க முடியவில்லை என macOS தெரிவிக்கும். “**Done**” ஐக் கிளிக் செய்யவும்.
4. “**System Settings**” → “**Privacy & Security**” ஐத் திறந்து, கீழே Mac Download Manager வரை சென்று “**Open Anyway**” ஐக் கிளிக் செய்யவும். இதை ஒரு முறை மட்டும் செய்தால் போதும்.
5. உங்கள் மொழியைத் தேர்ந்தெடுத்து, விதிமுறைகளைப் படித்து ஏற்கவும்.

### உலாவியை இணைக்கவும்

Chrome ஐ இணைக்க Mac Download Manager இல் உள்ள படிகளைப் பின்பற்றவும்:

1. Chrome ஐத் திறந்து, முகவரிப் பட்டியில் chrome://extensions ஐ ஒட்டி, Return ஐ அழுத்தவும்.
2. பக்கத்தின் மேல் வலப்பக்கத்தில் “டெவெலப்பர் பயன்முறை” ஐ இயக்கி, அப்படியே வைத்திருக்கவும்.
3. Mac Download Manager Extension கோப்புறையை Finder இலிருந்து அந்தப் பக்கத்துக்கு இழுக்கவும்.

<a id="features"></a>

## அம்சங்கள்

- **பதிவிறக்கம்:** ஒரு கோப்புக்குப் பல முகவரிகள், வரிசைகளும் அட்டவணையும், தொகுப்பு மற்றும் எண்ணிட்ட இணைப்புகள், Metalink, BitTorrent மற்றும் magnet இணைப்புகள், MD5 மற்றும் SHA சரிபார்ப்பு.
- **மூலங்கள்:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, தளப் பதிவிறக்கி மற்றும் செருகுநிரல்கள்.
- **வீடியோவும் ஒலியும்:** HLS நேரலைப் பதிவு, துணுக்குகள், வசனங்கள், பாடல் பட்டியல்கள், M4A மற்றும் MP3, HEVC சுருக்கம், GIF, உங்கள் Mac-இல் பேச்சிலிருந்து வசனங்கள் (macOS 26 அல்லது புதியது).
- **ஒழுங்கும் தானியக்கமும்:** வகைகள், தானியங்கிப் பெயர்கள், தள விதிகள், காப்பகம் திறத்தல், நகல் தேடல், சந்தாக்கள், நேரத்துக்கேற்ற வேக வரம்பு, குறுக்குவழிகள், அமைப்புகளின் காப்புப் பிரதி.
- **கட்டுப்பாடு:** தொலைபேசி, கட்டளை வரி, AI உதவியாளர்கள் (MCP), aria2 ஸ்கிரிப்டுகள். தொடக்கத்தில் அனைத்தும் அணைந்திருக்கும்.

<a id="limits"></a>

## வரம்புகள்

- Netflix, Spotify போன்ற DRM பாதுகாப்புள்ள உள்ளடக்கம் ஆதரிக்கப்படாது. கட்டணம், உள்நுழைவு, மனிதர் சரிபார்ப்பு ஆகியவற்றைச் செயலி தவிர்க்காது.
- தளங்கள் அடிக்கடி மாறுவதால் எல்லாத் தளங்களும் இயங்காது. இதுவரை ஒரே ஒரு Mac-இல் மட்டுமே சோதிக்கப்பட்டது; மொழிபெயர்ப்புகளைத் தாய்மொழியாளர்கள் சரிபார்க்கவில்லை.

<a id="documentation"></a>

## ஆவணங்கள்

விரிவான வழிகாட்டிகள் ஆங்கிலத்திலும் சீனத்திலும் உள்ளன:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## உரிமம்

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

வணிகம் சாராப் பயன்பாட்டுக்கு மட்டுமே இலவசம். விற்பது, அணுகலுக்குக் கட்டணம் வாங்குவது, கட்டணப் பொருளில் சேர்ப்பது அனுமதிக்கப்படாது. பகிரும்போது LICENSE-இல் உள்ள Required Notice ஐ வைத்திருக்கவும்.

உங்களுக்குச் சொந்தமான அல்லது பதிவிறக்க அனுமதி உள்ள உள்ளடக்கத்தை மட்டும் பதிவிறக்கவும். மென்பொருள் உள்ளபடியே, உத்தரவாதமின்றி வழங்கப்படுகிறது. இத்திட்டம் Apple Inc. உடன் தொடர்புடையதல்ல. Mac, macOS ஆகியவை Apple Inc. இன் வணிகக் குறிகள்.

[பயன்பாட்டு விதிமுறைகள்](../../TERMS.md) · [தனியுரிமைக் கொள்கை](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
