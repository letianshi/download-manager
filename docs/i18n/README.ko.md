<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**Mac용 무료 다운로드 관리자.**<br>웹 동영상을 원하는 화질로 저장하고, 큰 다운로드는 멈춘 곳부터 이어받으세요.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[할 수 있는 일](#use) · [Mac Download Manager 설치](#install) · [기능](#features) · [제한 사항](#limits) · [문서](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · **한국어**</sub>

<img src="../images/demo-video-en.gif" width="900" alt="보고 있는 동영상 저장하기">

<sub>샘플 영상을 사용해 앱에서 직접 녹화했습니다. 다운로드 과정은 빠르게 재생됩니다.</sub>

</div>

<a id="use"></a>

## 할 수 있는 일

### 보고 있는 동영상 저장하기

동영상을 재생하고 플레이어 위의 버튼을 클릭한 다음 화질을 고르세요.

### 처음부터 다시 받지 않고 큰 다운로드 끝내기

Wi-Fi가 끊기거나 Mac이 잠자기에 들어갔나요? 앱이 알아서 이어받습니다. 일시 정지했다가 나중에 계속해도 됩니다. 링크가 만료되면 새 링크를 붙여 넣고 같은 지점부터 이어받으세요.

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="처음부터 다시 받지 않고 큰 다운로드 끝내기">

</div>

### 이렇게도 쓸 수 있습니다

- **페이지에 있는 것을 모두 모으기.** 이미지, 동영상, 파일을 목록으로 보여 주므로 원하는 것만 선택하면 됩니다.
- **팟캐스트, 채널, 재생목록 챙겨 받기.** 한 번 구독하면 앱이 열려 있는 동안 새 항목이 다운로드됩니다.
- **밤사이에 받기.** 모두 대기열에 넣고 시작 시간을 정하세요. 끝나면 Mac을 끌 수도 있습니다.
- **소리만, 또는 한 장면만 남기기.** M4A나 MP3로 저장하고, 클립을 자르고, 음성으로 자막을 만듭니다.
- **GitHub, Hugging Face, Google Drive에서 파일 고르기.** 링크를 붙여 넣고 원하는 파일을 선택하세요.
- **휴대폰이나 AI 도우미 사용하기.** 둘 다 다운로드를 추가할 수 있습니다.

<a id="install"></a>

## Mac Download Manager 설치

Apple 칩이 탑재된 Mac(M1 이상)과 macOS 14 이상이 필요합니다.

### 터미널

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

스크립트가 최신 버전을 받아 SHA-256을 확인한 뒤 설치합니다. 업데이트하려면 앱을 종료하고 같은 줄을 다시 실행하세요. 이 방법은 보통 다운로드한 앱에 대한 macOS의 확인을 건너뛰므로, 먼저 [install.sh](../../install.sh) 파일을 읽어 보셔도 됩니다.

### 디스크 이미지

1. [디스크 이미지 (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Mac Download Manager를 ‘**응용 프로그램**’ 폴더로 드래그하세요.
3. ‘**응용 프로그램**’에서 Mac Download Manager를 여세요. macOS에서 개발자를 확인할 수 없다고 표시하면 ‘**완료**’를 클릭하세요.
4. ‘**시스템 설정**’ → ‘**개인정보 보호 및 보안**’을 열고 아래로 스크롤하여 Mac Download Manager의 ‘**그래도 열기**’를 클릭하세요. 한 번만 하면 됩니다.
5. 언어를 선택하고 약관을 읽은 후 동의하세요.

### 브라우저 연결

Mac Download Manager의 안내에 따라 Chrome을 연결하세요:

1. Chrome을 열고 주소창에 chrome://extensions를 붙여넣은 뒤 Return 키를 누르세요.
2. 페이지 오른쪽 위의 ‘개발자 모드’를 켜고 계속 켜 두세요.
3. Finder에서 Mac Download Manager Extension 폴더를 그 페이지로 드래그하세요.

<a id="features"></a>

## 기능

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-ko-dark.webp">
  <img src="images/main-ko.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **빠릅니다.** 큰 파일을 나누어 파일당 최대 32개 연결로 받습니다.
- **다운로드:** 한 파일을 여러 주소에서 받기, 대기열과 일정, 일괄 링크와 번호 링크, Metalink, BitTorrent와 마그넷 링크, MD5와 SHA 확인.
- **출처:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, 사이트 수집기, 플러그인.
- **동영상과 소리:** HLS 라이브 녹화, 구간 자르기, 자막, 재생 목록, M4A와 MP3, HEVC 압축, GIF, Mac에서 음성으로 자막 만들기(macOS 26 이상).
- **정리와 자동화:** 분류, 자동 이름, 사이트 규칙, 압축 풀기, 중복 파일 찾기, 구독, 시간대별 속도 제한, 단축어, 설정 백업.
- **제어:** 휴대폰, 명령줄, AI 비서(MCP), aria2 스크립트. 처음에는 모두 꺼져 있습니다.
- **개인 정보를 지킵니다.** 계정, 광고, 사용 분석이 없습니다. 확장 프로그램은 쿠키를 읽지 않습니다.

<a id="limits"></a>

## 제한 사항

- Netflix, Spotify처럼 DRM으로 보호된 콘텐츠는 지원하지 않습니다. 결제, 로그인, 사람 확인을 우회하지 않습니다.
- 사이트는 자주 바뀌므로 모든 사이트가 되지는 않습니다. 지금까지 Mac 한 대에서만 시험했으며, 번역은 원어민이 검토하지 않았습니다.

<a id="documentation"></a>

## 문서

자세한 안내서는 영어와 중국어로 있습니다:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## 라이선스

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

비상업적 용도로만 무료입니다. 판매하거나, 이용료를 받거나, 유료 제품에 넣을 수 없습니다. 공유할 때는 LICENSE의 Required Notice를 유지하세요.

본인의 콘텐츠이거나 다운로드가 허용된 콘텐츠만 받으세요. 소프트웨어는 있는 그대로 보증 없이 제공됩니다. 이 프로젝트는 Apple Inc.와 관련이 없습니다. Mac과 macOS는 Apple Inc.의 상표입니다.

[이용 약관](../legal/TERMS.ko.md) · [개인정보 처리방침](../legal/PRIVACY.ko.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)
