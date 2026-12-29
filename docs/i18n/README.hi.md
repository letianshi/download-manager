<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

macOS के लिए डाउनलोड मैनेजर, हर फ़ाइल के लिए कई कनेक्शन के साथ।

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Mac Download Manager इंस्टॉल करें](#install) · [सुविधाएँ](#features) · [सीमाएँ](#limits) · [दस्तावेज़](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · **हिन्दी** · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-hi-dark.webp">
  <img src="images/main-hi.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **तेज़।** बड़ी फ़ाइलों को हिस्सों में बाँटता है और हर फ़ाइल के लिए 32 तक कनेक्शन इस्तेमाल करता है।
- **रुकावट के बाद भी जारी।** नेटवर्क टूटने या स्लीप के बाद अपने आप जारी रहता है। लिंक की अवधि ख़त्म हो जाए तो नया लिंक दें और आगे बढ़ें। हिस्से जोड़ने से पहले जाँचता है कि फ़ाइल बदली तो नहीं।
- **ब्राउज़र के साथ।** Chrome के डाउनलोड सँभालता है और वीडियो की क्वालिटी आप पेज पर ही चुनते हैं।
- **निजी।** न खाता, न विज्ञापन, न उपयोग का विश्लेषण। एक्सटेंशन कुकी नहीं पढ़ता।

<a id="install"></a>

## Mac Download Manager इंस्टॉल करें

Apple चिप वाला Mac (M1 या नया) और macOS 14 या नया ज़रूरी है।

### टर्मिनल

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

स्क्रिप्ट नया संस्करण डाउनलोड करती है, उसका SHA-256 जाँचती है और इंस्टॉल करती है। अपडेट के लिए ऐप बंद करके वही लाइन फिर चलाएँ। इस तरीके में डाउनलोड किए गए ऐप पर macOS की जाँच आम तौर पर नहीं होती, इसलिए पहले [install.sh](../../install.sh) पढ़ सकते हैं।

### डिस्क इमेज

1. [डिस्क इमेज (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager को “**ऐप्लिकेशन**” फ़ोल्डर में खींचें।
3. “**ऐप्लिकेशन**” से Mac Download Manager खोलें। macOS बताएगा कि डेवलपर की पुष्टि नहीं हो सकती। “**पूर्ण**” पर क्लिक करें।
4. “**सिस्टम सेटिंग**” → “**गोपनीयता और सुरक्षा**” खोलें, नीचे Mac Download Manager तक जाएँ और “**फिर भी खोलें**” पर क्लिक करें। यह सिर्फ़ एक बार करना है।
5. अपनी भाषा चुनें, फिर शर्तें पढ़कर स्वीकार करें।

### ब्राउज़र कनेक्ट करें

Chrome को जोड़ने के लिए Mac Download Manager में दिए गए चरणों का पालन करें:

1. Chrome खोलें, एड्रेस बार में chrome://extensions पेस्ट करें और Return दबाएँ।
2. पेज के ऊपर दाईं ओर “डेवलपर मोड” चालू करें और उसे चालू रहने दें।
3. Mac Download Manager Extension फ़ोल्डर को Finder से उस पेज पर खींचें।

<a id="features"></a>

## सुविधाएँ

- **डाउनलोड:** एक फ़ाइल के लिए कई पते, कतारें और शेड्यूलर, एक साथ कई और क्रमांक वाले लिंक, Metalink, BitTorrent और magnet लिंक, MD5 और SHA जाँच।
- **स्रोत:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, साइट ग्रैबर और प्लग-इन।
- **वीडियो और आवाज़:** HLS लाइव रिकॉर्डिंग, क्लिप, सबटाइटल, प्लेलिस्ट, M4A और MP3, HEVC कंप्रेशन, GIF और अपने Mac पर बोली से सबटाइटल (macOS 26 या नया)।
- **व्यवस्था और ऑटोमेशन:** श्रेणियाँ, अपने आप नाम, साइट के नियम, आर्काइव खोलना, डुप्लिकेट खोजना, सदस्यताएँ, समय के हिसाब से गति सीमा, शॉर्टकट और सेटिंग का बैकअप।
- **नियंत्रण:** फ़ोन, कमांड लाइन, AI सहायक (MCP) और aria2 स्क्रिप्ट। शुरू में सब बंद रहता है।

<a id="limits"></a>

## सीमाएँ

- Netflix और Spotify जैसी DRM वाली सामग्री समर्थित नहीं है। ऐप भुगतान, साइन-इन या मानव सत्यापन को नहीं लाँघता।
- साइटें अक्सर बदलती हैं, इसलिए हर साइट काम नहीं करेगी। ऐप अब तक सिर्फ़ एक Mac पर जाँचा गया है और अनुवाद मूल भाषियों ने नहीं देखे हैं।

<a id="documentation"></a>

## दस्तावेज़

विस्तृत गाइड अंग्रेज़ी और चीनी में हैं:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## लाइसेंस

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

सिर्फ़ ग़ैर-व्यावसायिक उपयोग के लिए मुफ़्त। इसे बेचना, पहुँच के लिए पैसे लेना या सशुल्क उत्पाद में शामिल करना मना है। साझा करते समय LICENSE का Required Notice बनाए रखें।

सिर्फ़ वही सामग्री डाउनलोड करें जो आपकी हो या जिसकी आपको अनुमति हो। सॉफ़्टवेयर जैसा है वैसा, बिना वारंटी के दिया जाता है। यह प्रोजेक्ट Apple Inc. से जुड़ा नहीं है। Mac और macOS, Apple Inc. के ट्रेडमार्क हैं।

[उपयोग की शर्तें](../../TERMS.md) · [निजता नीति](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
