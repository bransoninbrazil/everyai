[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**모든 텍스트 상자를 AI와의 대화로 바꿔 보세요.**

EVERYAI를 사용하면 Mac 또는 Windows PC의 어떤 텍스트 필드에서든 AI와 대화할 수 있습니다. 트랙패드에서 다섯 손가락을 회전시켜 모드를 선택하고, 길게 눌러 말한 뒤 손을 떼면 결과가 입력 중이던 상자에 바로 작성됩니다.

<!-- quick-start:start -->
## 빠른 시작

**다운로드** (최신 릴리스):

🛍️ **Mac 버전은 [gitmefive 스토어](https://store.creaduck.com/app/?id=com.creaduck.everyai)에서 받을 수 있습니다**(무료). GitHub에서 바로 다운로드할 수도 있습니다:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 바이트, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, 이전 버전):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**비용:** 앱은 무료입니다. AI 사용 요금은 선택한 서비스에서 부과합니다. CreaDuck은 크레딧을 사용하고, 다른 제공업체는 본인 계정으로 청구됩니다. Basic 등급의 음성 인식은 무료입니다.

**시스템 요구 사항**

- **Mac:** Apple silicon (M 시리즈), macOS 14 이상.
- **Windows:** Windows 10 / 11, 64비트, Precision Touchpad 필요.

**시작하기 위한 3단계**

1. 위 링크를 사용해 시스템에 맞는 설치 프로그램을 **다운로드**하세요.
2. **설치하고 처음으로 실행하세요.** Mac: `.dmg`를 열고 EVERYAI를 *Applications*로 드래그하세요. macOS에서 개발자를 확인할 수 없다고 표시되면 Applications에서 EVERYAI를 Control-클릭(우클릭)하고 **열기**를 선택하거나, *시스템 설정 › 개인정보 보호 및 보안*으로 이동해 **확인 없이 열기**를 클릭하세요. 처음 실행할 때 법적 문서를 읽고 동의한 다음 *손쉬운 사용*, *마이크*, *음성 인식* 권한을 부여하세요. Windows: 압축을 풀고 `EVERYAI.exe`를 실행하세요. SmartScreen이 나타나면 **추가 정보 → 실행**을 클릭하세요.
3. **로그인하고 사용하세요.** EVERYAI 설정을 열고 맨 위의 **원클릭으로 CreaDuck 로그인**을 클릭하세요(모든 모델에 하나의 계정, 복사할 키 없음). *기타 제공자*를 선택해 직접 API 키를 붙여넣을 수도 있습니다. 그런 다음 트랙패드에 다섯 손가락을 올리고 회전시켜 모드를 선택하고, 길게 눌러 말한 뒤 손을 떼면 결과가 텍스트 필드에 작성됩니다.

**더 보고 읽어 보기:** 데모 영상: [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — 설치 가이드 (PDF): [English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 기능

- **다섯 손가락 다이얼**로 모드를 선택합니다. 드래그하여 모드 순서를 바꾸거나, 직접 추가하거나, 사용하지 않는 모드를 숨길 수 있습니다(다이얼에 최대 5개).
- **길게 눌러 말하고, 손을 떼면 현재 텍스트 필드에 작성**됩니다.
- **선택한 텍스트:** 한 번 클릭하면 즉시 처리하거나, 지시 사항을 말해 변경할 수 있습니다(예: “일본어로 바꿔”).
- **창에 따른 자동 추천:** 채팅 앱에서는 상대방의 언어로 번역하고, AI 채팅에서는 프롬프트를 최적화하며, 주소 표시줄에서는 URL을 입력하고, 이메일에서는 형식을 정리합니다.
- **이메일 형식(Mac):** 이메일 창에서 스마트 추천, 다듬기, 번역, 자유 또는 직접 만든 모드를 쓰면 인사말, 단락, 맺음말, 서명을 갖춘 이메일로 정리됩니다. 서명은 설정 › 노브 모드 › 이메일 작성에서 입력합니다.
- **인터페이스 전체 화면 모드(Mac):** 화면 전체를 세로 띠로 나누는 선택형 다이얼 화면입니다. 기본값은 꺼짐이며, 설정의 내 단어장 아래에서 켤 수 있습니다.
- **번역 어조가 시나리오에 따라** 자동으로 조정됩니다.
- **버전 기록:** Right ⌘ / Right Ctrl + ↑ ↓로 AI 버전 사이를 오갈 수 있습니다.
- **순수 받아쓰기:** Right ⌘(Mac) / Right Ctrl(Windows)을 길게 눌러 말한 내용을 그대로 입력합니다. AI는 개입하지 않습니다.
- **11개 인터페이스 언어.**

## 데모 영상

데모 영상은 이 저장소의 **Releases** 페이지에서 다운로드할 수 있습니다: 영어 버전(`EVERYAI-demo-en.mp4`)과 중국어 버전(`EVERYAI-demo-zh.mp4`).

## 다운로드

이 저장소의 **Releases** 페이지에서 최신 설치 프로그램을 다운로드하세요: Mac용 `.dmg`(Apple silicon, macOS 14+)와 Windows용 `.zip`(10/11, 64비트).

## 설치

- **Mac:** `.dmg`를 열고 EVERYAI를 *Applications*로 드래그하세요. 처음에는 *시스템 설정 › 개인정보 보호 및 보안*을 열고 **확인 없이 열기**를 클릭하세요. *손쉬운 사용*, *마이크*, *음성 인식* 권한을 부여하세요.
- **Windows:** 압축을 풀고 `EVERYAI.exe`를 실행하세요. SmartScreen이 나타나면 **추가 정보 → 실행**을 클릭하세요. Precision Touchpad가 필요합니다.
- 설치 가이드 (PDF): [설치 가이드 (English)](install/install-guide-en.pdf)

## AI 서비스

- **Mac 0.4.4:** 설정 맨 위에서 CreaDuck 계정으로 로그인하세요. 세 가지 등급: *Basic*(온디바이스 음성 인식 + 텍스트 모델), *Pro*(클라우드 음성 인식 + 텍스트 모델), *Ultra*(직접 듣는 음성 모델). 또는 *기타 제공자*(DeepSeek, OpenRouter, Zhipu, 로컬 서버, …)를 선택하고 직접 키를 붙여넣으세요. 등급과 단계별 모델은 설정 › *AI 기술 방안 및 모델 선택*에서 고릅니다. 계정을 바꾸려면 *다른 계정으로 로그인*을 클릭하세요.
- **Windows 0.1.0:** 직접 키를 준비하세요: DeepSeek(필수), SiliconFlow(권장, 음성 인식), OpenRouter(선택).

이 저장소에는 어떤 키도 포함되어 있지 않습니다.

## 소스에서 빌드

- **Mac:** Xcode 명령줄 도구를 설치한 다음 `cd mac && ./install.sh`(빌드 후 /Applications에 설치) 또는 `cd mac && ./make_dmg.sh`(mac/dist/에 `.dmg` 빌드)를 실행하세요.
- **Windows:** .NET 10 SDK를 설치한 다음 `windows/build.sh`(Mac/Linux에서 크로스 컴파일) 또는 Windows에서 `dotnet publish -c Release`를 실행하세요.

## 개인정보 보호

키는 사용자의 컴퓨터에만 저장됩니다. Basic 등급에서는 음성이 Mac에서 인식됩니다. Pro와 Ultra에서는 녹음이 선택한 AI 서비스로 전송됩니다. 처리할 텍스트(또는 녹음)만 전송됩니다. 자세한 내용은 앱에 표시되는 개인정보 처리방침(`mac/legal/privacy.html`)에 있습니다.

## 알려진 제한 사항

- Mac 버전은 Apple의 비공개 *MultitouchSupport* 프레임워크(`dlopen`으로 로드)를 통해 트랙패드를 읽습니다. 공개 API가 아니므로 Mac App Store에 등록할 수 없으며 시스템 업데이트 후 작동이 중단될 수 있습니다.
- 앱은 Apple 또는 Microsoft의 서명이나 공증을 받지 않았으므로 처음 실행할 때 시스템 경고가 표시됩니다.

## 라이선스

Mac 0.4.2부터 EVERYAI는 **GNU Affero General Public License v3.0 (AGPL-3.0)**에 따라 라이선스가 부여되며, 제7조에 따른 추가 저작자 표시 조건이 적용됩니다. [LICENSE](../LICENSE), [NOTICE](../NOTICE) 및 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)를 참조하세요.

이전에 릴리스된 버전(v0.1.0, Windows 버전 포함)은 게시 당시의 MIT License에 따라 계속 제공됩니다.

문의: business@creaduck.com
