<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Um gerenciador de downloads com várias conexões para macOS.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Instalar o Mac Download Manager](#install) · [Recursos](#features) · [Limites](#limits) · [Documentação](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · **Português** · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-pt-dark.webp">
  <img src="images/main-pt.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Rápido.** Divide arquivos grandes em segmentos, com até 32 conexões por arquivo.
- **Resiste a interrupções.** Continua depois de uma queda de rede ou do repouso. Se um link expirar, informe outro e siga em frente. Antes de juntar as partes, confere se o arquivo não mudou.
- **Integrado ao navegador.** Assume os downloads do Chrome e permite escolher a qualidade do vídeo na própria página.
- **Privado.** Sem conta, sem anúncios e sem análise de uso. A extensão não lê cookies.

<a id="install"></a>

## Instalar o Mac Download Manager

Requer um Mac com chip da Apple (M1 ou posterior) e macOS 14 ou posterior.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

O script baixa a versão mais recente, confere o SHA-256 e instala. Para atualizar, encerre o app e execute a mesma linha. Esse método costuma pular a verificação que o macOS faz em apps baixados, então você pode ler o [install.sh](../../install.sh) antes.

### Imagem de disco

1. [Imagem de disco (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Arraste o Mac Download Manager para a pasta “**Aplicativos**”.
3. Abra o Mac Download Manager em “**Aplicativos**”. O macOS avisa que não pode verificar o desenvolvedor. Clique em “**OK**”.
4. Abra “**Ajustes**” → “**Privacidade e Segurança**”, role até o Mac Download Manager e clique em “**Abrir Mesmo Assim**”. Isso só precisa ser feito uma vez.
5. Escolha o idioma, leia e aceite os termos.

### Conectar um navegador

Siga as etapas no Mac Download Manager para conectar o Chrome:

1. Abra o Chrome, cole chrome://extensions na barra de endereço e pressione Return.
2. Ative o “Modo do desenvolvedor” no canto superior direito da página e deixe-o ativado.
3. Arraste a pasta Mac Download Manager Extension do Finder para essa página.

<a id="features"></a>

## Recursos

- **Downloads:** vários endereços para um arquivo, filas e agendador, links em lote e numerados, Metalink, BitTorrent e links magnet, somas MD5 e SHA.
- **Fontes:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, captura de sites e plug-ins.
- **Vídeo e áudio:** gravação de transmissões HLS, recortes, legendas, playlists, M4A e MP3, compressão HEVC, GIF e legendas a partir da fala no seu Mac (macOS 26 ou posterior).
- **Organização e automação:** categorias, nomes automáticos, regras por site, extração de arquivos, busca de duplicados, assinaturas, limites de velocidade por horário, atalhos e backup dos ajustes.
- **Controle:** celular, linha de comando, assistentes de IA (MCP) e scripts do aria2. Tudo começa desativado.

<a id="limits"></a>

## Limites

- Conteúdo protegido por DRM, como Netflix e Spotify, não é compatível. O app não contorna pagamento, login nem verificação humana.
- Os sites mudam com frequência e nem todos vão funcionar. Até agora o app foi testado em um único Mac, e as traduções não foram revisadas por falantes nativos.

<a id="documentation"></a>

## Documentação

Os guias detalhados estão em inglês e chinês:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Licença

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Grátis apenas para uso não comercial. Não é permitido vender, cobrar pelo acesso ou incluir em um produto pago. Mantenha o Required Notice do LICENSE ao compartilhar.

Baixe apenas conteúdo seu ou que você tenha permissão para baixar. O software é fornecido como está, sem garantia. Este projeto não é afiliado à Apple Inc. Mac e macOS são marcas da Apple Inc.

[Termos de uso](../../TERMS.md) · [Política de privacidade](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
