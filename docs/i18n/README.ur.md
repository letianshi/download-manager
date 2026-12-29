<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

<span dir="rtl">macOS کے لیے ڈاؤن لوڈ مینیجر، ہر فائل کے لیے کئی کنکشن کے ساتھ۔</span>

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Mac Download Manager انسٹال کریں](#install) · [خصوصیات](#features) · [حدود](#limits) · [دستاویزات](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · **اردو** · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ur-dark.webp">
  <img src="images/main-ur.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

<div dir="rtl">

- **تیز۔** بڑی فائلوں کو حصوں میں بانٹتا ہے اور ہر فائل کے لیے 32 تک کنکشن استعمال کرتا ہے۔
- **رکاوٹ کے بعد جاری۔** نیٹ ورک ٹوٹنے یا سلیپ کے بعد خود جاری رہتا ہے۔ لنک کی مدت ختم ہو جائے تو نیا لنک دیں اور آگے بڑھیں۔ حصے جوڑنے سے پہلے دیکھتا ہے کہ فائل بدلی تو نہیں۔
- **براؤزر کے ساتھ۔** Chrome کے ڈاؤن لوڈ سنبھالتا ہے اور ویڈیو کا معیار آپ صفحے پر ہی چنتے ہیں۔
- **نجی۔** نہ اکاؤنٹ، نہ اشتہار، نہ استعمال کا تجزیہ۔ ایکسٹینشن کوکیز نہیں پڑھتی۔

<a id="install"></a>

## Mac Download Manager انسٹال کریں

Apple چپ والا Mac (‏M1 یا نیا) اور macOS 14 یا نیا درکار ہے۔

### ٹرمینل

</div>

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

<div dir="rtl">

اسکرپٹ تازہ ترین ورژن ڈاؤن لوڈ کر کے اس کا SHA-256 جانچتا اور انسٹال کرتا ہے۔ اپ ڈیٹ کے لیے ایپ بند کر کے وہی لائن دوبارہ چلائیں۔ اس طریقے میں ڈاؤن لوڈ کی گئی ایپس پر macOS کی جانچ عموماً نہیں ہوتی، اس لیے پہلے [install.sh](../../install.sh) پڑھ سکتے ہیں۔

### ڈسک امیج

1. [ڈسک امیج (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager کو “**Applications**” فولڈر میں گھسیٹیں۔
3. “**Applications**” سے Mac Download Manager کھولیں۔ macOS بتائے گا کہ ڈیولپر کی تصدیق نہیں ہو سکتی۔ “**Done**” پر کلک کریں۔
4. “**System Settings**” اور پھر “**Privacy & Security**” کھولیں، نیچے Mac Download Manager تک جائیں اور “**Open Anyway**” پر کلک کریں۔ یہ صرف ایک بار کرنا ہے۔
5. اپنی زبان منتخب کریں، پھر شرائط پڑھ کر قبول کریں۔

### براؤزر منسلک کریں

Chrome کو جوڑنے کے لیے Mac Download Manager میں دیے گئے مراحل پر عمل کریں:

1. Chrome کھولیں، ایڈریس بار میں chrome://extensions پیسٹ کریں اور Return دبائیں۔
2. صفحے کے اوپر ”ڈویلپر موڈ“ آن کریں اور آن ہی رہنے دیں۔
3. Mac Download Manager Extension فولڈر کو Finder سے اس صفحے پر گھسیٹیں۔

<a id="features"></a>

## خصوصیات

- **ڈاؤن لوڈ:** ایک فائل کے لیے کئی پتے، قطاریں اور شیڈولر، اکٹھے اور نمبر والے لنکس، Metalink، BitTorrent اور magnet لنکس، MD5 اور SHA کی جانچ۔
- **ذرائع:** GitHub، Hugging Face، Internet Archive، Dropbox، Google Drive، pixeldrain، WebDAV، SFTP، سائٹ گریبر اور پلگ اِن۔
- **ویڈیو اور آواز:** HLS لائیو ریکارڈنگ، کلپس، سب ٹائٹل، پلے لسٹس، M4A اور MP3، HEVC کمپریشن، GIF اور اپنے Mac پر گفتگو سے سب ٹائٹل (macOS 26 یا نیا)۔
- **ترتیب اور خودکاری:** زمرے، خودکار نام، سائٹ کے اصول، آرکائیو کھولنا، دہری فائلیں ڈھونڈنا، سبسکرپشن، وقت کے مطابق رفتار کی حد، شارٹ کٹ اور ترتیبات کا بیک اپ۔
- **کنٹرول:** فون، کمانڈ لائن، AI معاون (MCP) اور aria2 اسکرپٹس۔ شروع میں سب بند ہوتے ہیں۔

<a id="limits"></a>

## حدود

- DRM سے محفوظ مواد، جیسے Netflix اور Spotify، معاون نہیں۔ ایپ ادائیگی، سائن اِن یا انسانی تصدیق کو نظرانداز نہیں کرتی۔
- سائٹیں اکثر بدلتی ہیں، اس لیے ہر سائٹ کام نہیں کرے گی۔ ایپ اب تک صرف ایک Mac پر آزمائی گئی ہے اور ترجمے اہلِ زبان نے نہیں دیکھے۔

<a id="documentation"></a>

## دستاویزات

تفصیلی رہنما انگریزی اور چینی میں ہیں:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## لائسنس

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

صرف غیر تجارتی استعمال کے لیے مفت۔ اسے بیچنا، رسائی کے پیسے لینا یا قیمت والی مصنوعات میں شامل کرنا منع ہے۔ آگے دیتے وقت LICENSE کا Required Notice برقرار رکھیں۔

صرف وہی مواد ڈاؤن لوڈ کریں جو آپ کا ہو یا جس کی آپ کو اجازت ہو۔ سافٹ ویئر جوں کا توں، بغیر ضمانت دیا جاتا ہے۔ یہ منصوبہ Apple Inc. سے وابستہ نہیں۔ Mac اور macOS، Apple Inc. کے ٹریڈ مارک ہیں۔

[استعمال کی شرائط](../../TERMS.md) · [رازداری کی پالیسی](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)

</div>
