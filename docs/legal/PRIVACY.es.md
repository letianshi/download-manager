# Política de privacidad · Mac Download Manager

<!--nav-->

[Términos de uso](TERMS.es.md) · [Mac Download Manager](../i18n/README.es.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · **Español** · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Fecha de entrada en vigor: 2026-12-30

## En pocas palabras

- El autor no recibe, recopila, vende ni comparte tus datos.
- No hay cuentas, anuncios ni análisis de uso, y el autor no gestiona ningún servidor.
- Tus descargas, tu historial y tus ajustes se quedan en tu Mac.
- La app solo se conecta a los sitios desde los que descargas y a los servicios que decides usar.

Esta política se aplica a Mac Download Manager («la app») y a su extensión para el navegador.

## 1. Qué se queda en tu Mac

- Descargas, enlaces, direcciones de las páginas de origen, ajustes, archivos sin terminar, suscripciones, complementos y las identidades de los servidores SFTP. Permanecen en la carpeta Library/Application Support/FluxLocal hasta que los elimines.
- Las cuentas que guardas en Opciones → Accesos a sitios. Las contraseñas están en el llavero de macOS y solo se usan para los sitios que elegiste. El nombre de usuario y la contraseña que indicas para una sola descarga se quedan solo en la memoria hasta que sales de la app.
- Las contraseñas de archivos comprimidos que guardas. Solo tu cuenta del Mac puede leer ese archivo, pero no está cifrado.
- Estadísticas: cuánto se completó cada día desde cada sitio, durante un máximo de 400 días. Puedes borrarlas en su página.
- La voz para crear subtítulos. Se reconoce en tu Mac y nunca se sube. macOS puede descargar un modelo de voz de Apple.
- Copias de los ajustes, que se guardan solo donde tú elijas. Incluyen tus suscripciones, reglas de sitios y carpetas, así que trátalas como privadas.
- El portapapeles solo se lee si activas «Vigilar el portapapeles en busca de enlaces de descarga».
- Si eliges un atajo que se ejecute después de cada descarga, recibe el archivo terminado.

## 2. Extensión del navegador

Para encontrar vídeos y encargarse de las descargas, la extensión necesita acceso a las páginas que abres en Chrome o en otro navegador basado en Chromium.

- Lee direcciones de vídeo, calidades, títulos y tipos de respuesta para mostrar el botón de descarga.
- Pasa a la app de tu Mac el enlace, el nombre, el tamaño, la dirección de la página de origen o el contenido de lo que decides descargar.
- Si un archivo requiere iniciar sesión, deja que el navegador lo obtenga con tu sesión actual. No lee ni guarda cookies ni contraseñas.
- Guarda ajustes como la posición del botón y un número aleatorio que sirve para reanudar descargas.

La extensión no envía nada de esto al autor, no lo usa para publicidad y no lo vende. Cumple los requisitos de uso limitado de la política de datos de usuario de Chrome Web Store. «Copiar diagnóstico» solo copia al portapapeles la versión de la extensión, la hora, el nombre del sitio y el estado del reproductor, sin enlaces completos. Tú decides si lo compartes.

## 3. Sitios desde los que descargas

- La app se conecta directamente al sitio que aloja el archivo o el vídeo y a sus servidores de contenido. Pueden ver tu dirección IP y a veces la dirección de la página de origen, igual que cuando usas un navegador. Pueden estar en otros países y se aplican sus propias políticas de privacidad.
- Si configuras un proxy, las descargas de archivos normales pasan por él. Los vídeos, el capturador de sitios, las listas de archivos, las suscripciones, los complementos, SFTP y BitTorrent no lo usan.

## 4. BitTorrent

- **Con BitTorrent, otras personas pueden ver tu dirección IP y lo que estás descargando.** Para un torrent o un enlace magnet, la app se conecta a sus trackers, a personas que comparten el mismo contenido y a la red pública de BitTorrent (DHT), a la que se une a través de dht.transmissionbt.com.
- Los torrents privados no usan DHT. Las direcciones DHT recientes se guardan en la carpeta FluxLocal. Si eliges seguir compartiendo, un torrent terminado se sigue subiendo hasta alcanzar la proporción que elegiste, durante un máximo de 24 horas o hasta que salgas. Si nunca usas torrents ni enlaces magnet, no se hace ninguna de estas conexiones.

## 5. Servicios que decides usar

- Al elegir archivos de un enlace, se pide la lista de archivos a GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain o el servidor que indicaste.
- Al quitar segmentos patrocinados, se envían a sponsor.ajay.app los cuatro primeros caracteres de una huella (SHA-256) del identificador del vídeo de YouTube. La app localiza tu vídeo en tu Mac.
- Las suscripciones consultan cada dirección a la que te suscribiste una vez por hora mientras la app está abierta.
- Si activas la lista pública de trackers, se descarga de GitHub una vez al día. Los torrents privados no la usan.
- Si activas la comprobación de versiones, la app pregunta a GitHub por el número de la última versión una vez al día.
- Los complementos pueden conectarse a los sitios que declaran. La app muestra esos sitios antes de que añadas un complemento.

## 6. Teléfono, línea de comandos y asistentes de IA

- Todo esto está desactivado al principio. La línea de comandos y la interfaz de aria2 solo funcionan en este Mac. Tu Mac ofrece la página para el teléfono a tu red local, sin pasar por ningún otro servidor.
- Las peticiones del teléfono van firmadas pero no cifradas, así que otras personas de la misma red podrían ver nombres de archivos y enlaces. Las claves están en la carpeta FluxLocal y puedes revocar todos los teléfonos en cualquier momento.
- Un asistente de IA que conectes puede ver tu lista de descargas. Lo que haga con ella se rige por la política de privacidad de su proveedor.

## 7. Tus derechos

- Las leyes de privacidad te dan derechos sobre tus datos personales, como verlos, corregirlos, eliminarlos y trasladarlos, u oponerte a su uso o venta. Ejemplos son el GDPR (RGPD) en la Unión Europea y el Reino Unido, la CCPA en California, la LGPD en Brasil, la PIPL en China, la APPI en Japón, la PIPA en Corea del Sur y la ley DPDP en India.
- El autor no tiene datos sobre ti ni toma decisiones automatizadas sobre ti. Puedes ver, cambiar, copiar y eliminar todo por tu cuenta en tu Mac, sin pedírselo a nadie. Tampoco se recopilan datos de menores.
- Para los datos que conserve un sitio o servicio que hayas usado, ponte en contacto con ese sitio o servicio. También puedes reclamar ante la autoridad de protección de datos del lugar donde vives.

## 8. Cómo eliminar tus datos

1. Elimina las cuentas guardadas en Opciones → Accesos a sitios. Sus contraseñas del llavero se eliminan con ellas.
2. Quita la extensión en la página de extensiones del navegador.
3. Sal de la app y elimínala. Después elimina la carpeta FluxLocal.

Los archivos que descargaste no se ven afectados.

## 9. GitHub y cambios

- Si descargas la app de GitHub o escribes allí al proyecto, se aplica la política de privacidad de GitHub. Lo que publicas allí es público, así que no incluyas enlaces privados ni contraseñas.
- Si esta política cambia de forma relevante, la nueva versión de la app te pedirá que la leas de nuevo. Si una traducción difiere del texto en inglés, se aplica el texto en inglés, salvo que la ley del lugar donde vives disponga otra cosa.
