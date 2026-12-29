<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

<span dir="rtl">مدیر بارگیری برای macOS با چند اتصال برای هر فایل.</span>

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[نصب Mac Download Manager](#install) · [ویژگی‌ها](#features) · [محدودیت‌ها](#limits) · [مستندات](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · **فارسی** · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-fa-dark.webp">
  <img src="images/main-fa.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

<div dir="rtl">

- **سریع.** فایل‌های بزرگ را به چند بخش تقسیم می‌کند و برای هر فایل تا ۳۲ اتصال به کار می‌برد.
- **مقاوم در برابر قطعی.** پس از قطع شبکه یا خواب ادامه می‌دهد. اگر پیوندی منقضی شد، پیوند تازه بدهید و ادامه دهید. پیش از پیوستن بخش‌ها بررسی می‌کند که فایل تغییر نکرده باشد.
- **هماهنگ با مرورگر.** بارگیری‌های Chrome را به دست می‌گیرد و کیفیت ویدیو را در همان صفحه انتخاب می‌کنید.
- **خصوصی.** بدون حساب، تبلیغ و تحلیل استفاده. افزونه کوکی‌ها را نمی‌خواند.

<a id="install"></a>

## نصب Mac Download Manager

به مک با تراشهٔ Apple (‏M1 یا جدیدتر) و macOS 14 یا جدیدتر نیاز دارد.

### پایانه

</div>

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

<div dir="rtl">

این اسکریپت تازه‌ترین نسخه را می‌گیرد، SHA-256 آن را بررسی و نصبش می‌کند. برای به‌روزرسانی از برنامه خارج شوید و همان خط را دوباره اجرا کنید. این روش معمولاً بررسی macOS برای برنامه‌های بارگیری‌شده را رد می‌کند، پس می‌توانید نخست [install.sh](../../install.sh) را بخوانید.

### تصویر دیسک

1. [تصویر دیسک (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager را به پوشهٔ «**Applications**» بکشید.
3. Mac Download Manager را از «**Applications**» باز کنید. macOS می‌گوید نمی‌تواند سازنده را تأیید کند. روی «**Done**» کلیک کنید.
4. «**System Settings**» و سپس «**Privacy & Security**» را باز کنید، پایین بروید تا Mac Download Manager را ببینید و روی «**Open Anyway**» کلیک کنید. فقط یک بار لازم است.
5. زبان خود را انتخاب کنید، شرایط را بخوانید و بپذیرید.

### اتصال مرورگر

برای اتصال Chrome مراحل داخل Mac Download Manager را دنبال کنید:

1. Chrome را باز کنید، chrome://extensions را در نوار نشانی بچسبانید و Return را بزنید.
2. «حالت برنامه‌نویس» را در بالای صفحه روشن کنید و روشن نگه دارید.
3. پوشهٔ Mac Download Manager Extension را از Finder به آن صفحه بکشید.

<a id="features"></a>

## ویژگی‌ها

- **بارگیری:** چند نشانی برای یک فایل، صف و زمان‌بندی، پیوندهای گروهی و شماره‌دار، Metalink، BitTorrent و پیوندهای magnet، بررسی MD5 و SHA.
- **منابع:** GitHub، Hugging Face، Internet Archive، Dropbox، Google Drive، pixeldrain، WebDAV، SFTP، گردآوری وب‌سایت و افزونه‌ها.
- **ویدیو و صدا:** ضبط پخش زندهٔ HLS، برش، زیرنویس، فهرست پخش، M4A و MP3، فشرده‌سازی HEVC، GIF و ساخت زیرنویس از گفتار روی Mac (macOS 26 یا بالاتر).
- **سامان‌دهی و خودکارسازی:** دسته‌ها، نام‌گذاری خودکار، قواعد وب‌سایت، بازکردن بایگانی، یافتن فایل‌های تکراری، اشتراک‌ها، محدودیت سرعت بر پایهٔ ساعت، میان‌برها و پشتیبان تنظیمات.
- **کنترل:** تلفن، خط فرمان، دستیارهای هوش مصنوعی (MCP) و اسکریپت‌های aria2. در آغاز همه خاموش‌اند.

<a id="limits"></a>

## محدودیت‌ها

- محتوای دارای DRM مانند Netflix و Spotify پشتیبانی نمی‌شود. برنامه پرداخت، ورود یا تأیید انسان بودن را دور نمی‌زند.
- وب‌سایت‌ها پیوسته تغییر می‌کنند و همه کار نخواهند کرد. برنامه تاکنون تنها روی یک Mac آزموده شده و ترجمه‌ها را گویشوران بومی بازبینی نکرده‌اند.

<a id="documentation"></a>

## مستندات

راهنماهای کامل به انگلیسی و چینی هستند:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## مجوز

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

تنها برای استفادهٔ غیرتجاری رایگان است. فروش، دریافت پول برای دسترسی یا گنجاندن آن در محصول پولی مجاز نیست. هنگام هم‌رسانی، Required Notice موجود در LICENSE را نگه دارید.

تنها محتوایی را بارگیری کنید که از آن شماست یا اجازهٔ بارگیری آن را دارید. نرم‌افزار همان‌گونه که هست و بدون ضمانت ارائه می‌شود. این پروژه وابسته به Apple Inc. نیست. Mac و macOS نشان‌های تجاری Apple Inc. هستند.

[شرایط استفاده](../../TERMS.md) · [سیاست حریم خصوصی](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)

</div>
