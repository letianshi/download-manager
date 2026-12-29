<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Бесплатный менеджер загрузок для Mac.**<br>Сохраняйте видео с сайтов в нужном качестве и продолжайте большие загрузки с того места, где они прервались.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Что можно делать](#use) · [Установка Mac Download Manager](#install) · [Возможности](#features) · [Ограничения](#limits) · [Документация](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · **Русский** · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Сохраните видео, которое смотрите">

<sub>Записано в приложении на примере тестового фильма. Сама загрузка ускорена.</sub>

</div>

<a id="use"></a>

## Что можно делать

### Сохраните видео, которое смотрите

Включите его, нажмите кнопку на плеере и выберите качество.

### Завершайте большие загрузки, не начиная заново

Пропал Wi-Fi или Mac заснул? Приложение продолжит само. Можно и приостановить загрузку, чтобы вернуться к ней позже. Если ссылка устарела, вставьте новую и продолжайте с того же места.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Завершайте большие загрузки, не начиная заново">

</div>

### Ещё идеи

- **Сохраните всё со страницы.** Приложение покажет её изображения, видео и файлы, а вы отметите нужные.
- **Следите за подкастом, каналом или плейлистом.** Подпишитесь один раз, и новое будет загружаться, пока приложение открыто.
- **Загружайте ночью.** Поставьте всё в очередь и задайте время начала. В конце Mac может выключиться.
- **Оставьте только звук или одну сцену.** Сохраняет в M4A или MP3, вырезает фрагменты и делает субтитры из речи.
- **Выбирайте файлы с GitHub, Hugging Face или Google Drive.** Вставьте ссылку и отметьте нужные.
- **Используйте телефон или ИИ-помощника.** Загрузки можно добавлять и так, и так.

<a id="install"></a>

## Установка Mac Download Manager

Нужен Mac с чипом Apple (M1 или новее) и macOS 14 или новее.

### Терминал

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Скрипт скачивает последнюю версию, проверяет её SHA-256 и устанавливает. Чтобы обновить, завершите приложение и запустите ту же строку. Такой способ обычно минует проверку macOS для скачанных приложений, поэтому можно сначала прочитать [install.sh](../../install.sh).

### Образ диска

1. [Образ диска (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Перетащите Mac Download Manager в папку «**Программы**».
3. Откройте Mac Download Manager из папки «**Программы**». macOS сообщит, что не может проверить разработчика. Нажмите «**Готово**».
4. Откройте «**Системные настройки**» → «**Конфиденциальность и безопасность**», прокрутите вниз до Mac Download Manager и нажмите «**Все равно открыть**». Это нужно сделать только один раз.
5. Выберите язык, прочитайте и примите условия.

### Подключить браузер

Подключите Chrome, следуя подсказкам в Mac Download Manager:

1. Откройте Chrome, вставьте chrome://extensions в адресную строку и нажмите Return.
2. Включите «Режим разработчика» вверху справа на странице и не выключайте его.
3. Перетащите папку Mac Download Manager Extension из Finder на эту страницу.

<a id="features"></a>

## Возможности

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ru-dark.webp">
  <img src="images/main-ru.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Быстрый.** Делит большие файлы на части и использует до 32 соединений на файл.
- **Загрузка:** несколько адресов для одного файла, очереди и расписание, пакетные и нумерованные ссылки, Metalink, BitTorrent и magnet-ссылки, проверка MD5 и SHA.
- **Источники:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, загрузка сайтов и плагины.
- **Видео и звук:** запись трансляций HLS, фрагменты, субтитры, плейлисты, M4A и MP3, сжатие HEVC, GIF и субтитры из речи прямо на Mac (macOS 26 или новее).
- **Порядок и автоматизация:** категории, автоматические имена, правила для сайтов, распаковка, поиск дубликатов, подписки, лимиты скорости по часам, быстрые команды и копия настроек.
- **Управление:** телефон, командная строка, ИИ-ассистенты (MCP) и скрипты aria2. Изначально всё выключено.
- **Приватный.** Без аккаунта, рекламы и сбора статистики использования. Расширение не читает cookie.

<a id="limits"></a>

## Ограничения

- Материалы с DRM, например Netflix и Spotify, не поддерживаются. Приложение не обходит оплату, вход и проверку на человека.
- Сайты часто меняются, поэтому работать будут не все. Пока приложение проверено на одном Mac, а переводы не вычитаны носителями языка.

<a id="documentation"></a>

## Документация

Подробные руководства доступны на английском и китайском:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Лицензия

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Бесплатно только для некоммерческого использования. Нельзя продавать программу, брать плату за доступ или включать её в платный продукт. При распространении сохраняйте Required Notice из LICENSE.

Скачивайте только то, что принадлежит вам или что вам разрешено скачивать. Программа предоставляется как есть, без гарантий. Проект не связан с Apple Inc. Mac и macOS — товарные знаки Apple Inc.

[Условия использования](../legal/TERMS.ru.md) · [Политика конфиденциальности](../legal/PRIVACY.ru.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
