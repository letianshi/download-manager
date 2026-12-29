<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Un gestor de descargas gratuito para Mac.**<br>Guarda vídeos de la web con la calidad que elijas y retoma las descargas grandes donde se quedaron.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Qué puedes hacer](#use) · [Instalar Mac Download Manager](#install) · [Funciones](#features) · [Límites](#limits) · [Documentación](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="Guarda el vídeo que estás viendo">

<sub>Grabado en la app con una película de muestra. La descarga se ve acelerada.</sub>

</div>

<a id="use"></a>

## Qué puedes hacer

### Guarda el vídeo que estás viendo

Reprodúcelo, haz clic en el botón del reproductor y elige la calidad.

### Termina descargas grandes sin empezar de cero

¿Se cortó el wifi o el Mac entró en reposo? La app continúa sola. También puedes pausar y volver más tarde. Si un enlace ha caducado, pega uno nuevo y sigue desde el mismo punto.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="Termina descargas grandes sin empezar de cero">

</div>

### Más ideas

- **Guarda todo lo que hay en una página.** Muestra sus imágenes, vídeos y archivos para que marques los que quieras.
- **Sigue un pódcast, un canal o una lista.** Suscríbete una vez y lo nuevo se descarga mientras la app está abierta.
- **Descarga por la noche.** Ponlo todo en cola y fija una hora de inicio. El Mac puede apagarse al terminar.
- **Quédate solo con el sonido o con una escena.** Guarda M4A o MP3, recorta clips y crea subtítulos a partir de la voz.
- **Elige archivos de GitHub, Hugging Face o Google Drive.** Pega el enlace y marca los que quieras.
- **Usa el teléfono o un asistente de IA.** Los dos pueden añadir descargas.

<a id="install"></a>

## Instalar Mac Download Manager

Requiere un Mac con chip de Apple (M1 o posterior) y macOS 14 o posterior.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

El script descarga la última versión, comprueba su SHA-256 y la instala. Para actualizar, sal de la app y ejecuta la misma línea. Este método suele omitir la comprobación que macOS hace a las apps descargadas, así que puedes leer antes [install.sh](../../install.sh).

### Imagen de disco

1. [Imagen de disco (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Arrastra Mac Download Manager a la carpeta «**Aplicaciones**».
3. Abre Mac Download Manager desde «**Aplicaciones**». macOS avisará de que no puede verificar al desarrollador. Haz clic en «**Aceptar**».
4. Abre «**Ajustes del Sistema**» → «**Privacidad y seguridad**», baja hasta Mac Download Manager y haz clic en «**Abrir igualmente**». Solo hay que hacerlo una vez.
5. Elige el idioma, lee los términos y acéptalos.

### Conectar un navegador

Sigue los pasos de Mac Download Manager para conectar Chrome:

1. Abre Chrome, pega chrome://extensions en la barra de direcciones y pulsa Intro.
2. Activa el «Modo de desarrollador» en la parte superior derecha de la página y déjalo activado.
3. Arrastra la carpeta Mac Download Manager Extension desde el Finder a esa página.

<a id="features"></a>

## Funciones

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-es-dark.webp">
  <img src="images/main-es.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rápido.** Divide los archivos grandes en segmentos, con hasta 32 conexiones por archivo.
- **Descargas:** varias direcciones para un archivo, colas y programador, enlaces por lotes y numerados, Metalink, BitTorrent y enlaces magnet, sumas MD5 y SHA.
- **Orígenes:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, capturador de sitios y complementos.
- **Vídeo y audio:** grabación de directos HLS, recortes, subtítulos, listas de reproducción, M4A y MP3, compresión HEVC, GIF y subtítulos a partir de la voz en tu Mac (macOS 26 o posterior).
- **Organización y automatización:** categorías, nombres automáticos, reglas por sitio, extracción de archivos, búsqueda de duplicados, suscripciones, límites de velocidad por horas, atajos y copia de los ajustes.
- **Control:** teléfono, línea de comandos, asistentes de IA (MCP) y scripts de aria2. Todo está desactivado al principio.
- **Privado.** Sin cuenta, sin anuncios y sin análisis de uso. La extensión no lee las cookies.

<a id="limits"></a>

## Límites

- No admite contenido protegido con DRM, como Netflix y Spotify, ni elude pagos, inicios de sesión o verificaciones humanas.
- Los sitios cambian a menudo y no todos funcionarán. Por ahora la app solo se ha probado en un Mac, y ningún hablante nativo ha revisado las traducciones.

<a id="documentation"></a>

## Documentación

Las guías detalladas están en inglés y chino:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licencia

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Gratis solo para uso no comercial. No se permite venderla, cobrar por el acceso ni incluirla en un producto de pago. Conserva el Required Notice de LICENSE al compartirla.

Descarga solo contenido tuyo o que tengas permiso para descargar. El software se ofrece tal cual, sin garantía. Este proyecto no está afiliado a Apple Inc. Mac y macOS son marcas de Apple Inc.

[Términos de uso](../legal/TERMS.es.md) · [Política de privacidad](../legal/PRIVACY.es.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
