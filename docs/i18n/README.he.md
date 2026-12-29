<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

<span dir="rtl">מנהל הורדות ל-macOS עם כמה חיבורים לכל קובץ.</span>

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[התקנת Mac Download Manager](#install) · [תכונות](#features) · [מגבלות](#limits) · [תיעוד](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · **עברית** · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-he-dark.webp">
  <img src="images/main-he.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

<div dir="rtl">

- **מהיר.** מפצל קבצים גדולים למקטעים, עד 32 חיבורים לקובץ.
- **עמיד בפני ניתוקים.** ממשיך אחרי ניתוק רשת או שינה. אם פג תוקפו של קישור, הזינו קישור חדש והמשיכו. לפני חיבור החלקים נבדק שהקובץ לא השתנה.
- **עובד עם הדפדפן.** מקבל לידיו הורדות מ-Chrome, ואת איכות הווידאו בוחרים ישירות בדף.
- **פרטי.** בלי חשבון, בלי פרסומות ובלי ניתוח שימוש. התוסף אינו קורא קובצי Cookie.

<a id="install"></a>

## התקנת Mac Download Manager

נדרש Mac עם שבב Apple (‏M1 ואילך) ו-macOS 14 ואילך.

### מסוף

</div>

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

<div dir="rtl">

הסקריפט מוריד את הגרסה האחרונה, בודק את ה-SHA-256 שלה ומתקין אותה. לעדכון, צאו מהיישום והפעילו שוב את אותה שורה. שיטה זו מדלגת בדרך כלל על הבדיקה ש-macOS עורכת ליישומים שהורדו, ולכן אפשר לקרוא קודם את [install.sh](../../install.sh).

### תמונת דיסק

1. [תמונת דיסק (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. יש לגרור את Mac Download Manager לתיקייה "**יישומים**".
3. יש לפתוח את Mac Download Manager מתוך "**יישומים**". ב-macOS תופיע הודעה שלא ניתן לאמת את המפתח. יש ללחוץ על "**סיום**".
4. יש לפתוח את "**הגדרות המערכת**" ואז "**פרטיות ואבטחה**", לגלול מטה אל Mac Download Manager וללחוץ על "**פתיחה בכל זאת**". צריך לעשות זאת פעם אחת בלבד.
5. יש לבחור שפה, לקרוא את התנאים ולאשר אותם.

### חיבור דפדפן

כדי לחבר את Chrome, יש לבצע את השלבים שמוצגים ב-Mac Download Manager:

1. יש לפתוח את Chrome, להדביק chrome://extensions בשורת הכתובת וללחוץ Return.
2. יש להפעיל ”מצב מפתח“ בראש הדף ולהשאיר אותו פעיל.
3. יש לגרור את התיקייה Mac Download Manager Extension מה‑Finder אל הדף.

<a id="features"></a>

## תכונות

- **הורדה:** כמה כתובות לקובץ אחד, תורים ותזמון, קישורים מרובים וממוספרים, Metalink, BitTorrent וקישורי magnet, בדיקת MD5 ו-SHA.
- **מקורות:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, לכידת אתרים ותוספים.
- **וידאו ושמע:** הקלטת שידורי HLS חיים, קטעים, כתוביות, פלייליסטים, M4A ו-MP3, דחיסת HEVC, GIF וכתוביות מדיבור ב-Mac שלכם (macOS 26 ואילך).
- **ארגון ואוטומציה:** קטגוריות, שמות אוטומטיים, כללי אתרים, חילוץ ארכיונים, איתור כפילויות, מינויים, הגבלת מהירות לפי שעה, קיצורים וגיבוי הגדרות.
- **שליטה:** טלפון, שורת פקודה, עוזרי AI (MCP) וסקריפטים של aria2. בתחילה הכול כבוי.

<a id="limits"></a>

## מגבלות

- תוכן המוגן ב-DRM, כמו Netflix ו-Spotify, אינו נתמך. היישום אינו עוקף תשלום, כניסה לחשבון או אימות אנושי.
- אתרים משתנים לעיתים קרובות ולא כולם יעבדו. עד כה היישום נבדק ב-Mac אחד בלבד, והתרגומים לא נבדקו בידי דוברי שפת אם.

<a id="documentation"></a>

## תיעוד

המדריכים המפורטים זמינים באנגלית ובסינית:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## רישיון

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

בחינם לשימוש לא מסחרי בלבד. אסור למכור אותו, לגבות תשלום על גישה או לכלול אותו במוצר בתשלום. בעת שיתוף יש לשמור את ה-Required Notice שבקובץ LICENSE.

הורידו רק תוכן ששייך לכם או שמותר לכם להוריד. התוכנה ניתנת כמות שהיא, ללא אחריות. הפרויקט אינו קשור ל-Apple Inc. ‏Mac ו-macOS הם סימנים מסחריים של Apple Inc.

[תנאי שימוש](../../TERMS.md) · [מדיניות פרטיות](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)

</div>
