[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**모든 입력창을 AI와의 대화로 바꿔 보세요.**

EVERYAI는 Mac 또는 Windows PC의 어떤 입력창에서든 AI와 대화할 수 있게 해 줍니다. 트랙패드에서 다섯 손가락을 돌려 모드를 고르고, 누른 채 말한 뒤 손을 떼면 결과가 입력 중이던 곳에 그대로 적힙니다.

<!-- quick-start:start -->
## 빠른 시작

**다운로드**(최신 버전):

- 🍎 **Mac:** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows:** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**시스템 요구 사항**

- **Mac:** Apple 실리콘(M 시리즈), macOS 14 이상.
- **Windows:** Windows 10 / 11, 64비트, 정밀 터치패드 필요.

**3단계로 시작하기**

1. 위 링크에서 사용 중인 시스템용 설치 파일을 **다운로드**합니다.
2. **설치하고 처음 실행합니다.** Mac: `.dmg`를 열고 EVERYAI를 「응용 프로그램」으로 끌어다 놓습니다. 개발자를 확인할 수 없다는 메시지가 나오면 「응용 프로그램」에서 EVERYAI를 Control 키를 누른 채 클릭(오른쪽 클릭)하고 「열기」를 선택하거나, 「시스템 설정 › 개인정보 보호 및 보안」에서 「그래도 열기」를 누르세요. 그런 다음 「손쉬운 사용」「마이크」「음성 인식」 권한을 허용합니다. Windows: 압축을 풀고 `EVERYAI.exe`를 실행합니다. SmartScreen이 나타나면 「추가 정보 → 실행」을 누르세요.
3. **내 API 키를 입력하고 사용합니다.** EVERYAI 설정 › AI 서비스를 열고 DeepSeek API 키를 붙여 넣은 뒤 「저장」을 누르세요. 그런 다음 트랙패드에 다섯 손가락을 올려 돌려 모드를 고르고, 누른 채 말한 뒤 손을 떼면 결과가 입력창에 써집니다.

**데모와 설명:** 데모 영상: [영어판](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [중국어판](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — 설치 가이드(PDF): [영어](../docs/install/install-guide-en.pdf) · [중국어 간체](../docs/install/install-guide-zh-Hans.pdf) · [포르투갈어](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 기능

- **다섯 손가락 다이얼**로 모드 선택: 스마트 추천, 사용자 지정 3개, 자유.
- **누르고 말하고, 떼면 입력**: 현재 입력창에 바로 써 줍니다.
- **선택한 텍스트**: 한 번 클릭하면 즉시 처리하고, 지시를 말하면 그대로 수정합니다(예: “일본어로 바꿔 줘”).
- **창에 따른 자동 추천**: 채팅에서는 상대방 언어로 번역, AI 대화에서는 프롬프트 최적화, 주소창에서는 URL 입력, 이메일에서는 서식 정리.
- **번역 말투**가 상황에 맞게 자동으로 바뀝니다.
- **버전 기록**: 오른쪽 ⌘ / 오른쪽 Ctrl + ↑ ↓ 로 AI가 만든 여러 버전을 오갈 수 있습니다.
- **순수 받아쓰기**: 오른쪽 ⌘(Mac) / 오른쪽 Ctrl(Windows)을 누르고 있으면 말한 그대로 입력합니다(AI 미사용).
- **11개 인터페이스 언어** 지원.

## 데모 영상

데모 영상은 이 저장소의 **Releases** 페이지에서 받을 수 있습니다. 영어판(`EVERYAI-demo-en.mp4`)과 중국어판(`EVERYAI-demo-zh.mp4`)이 있습니다.

## 다운로드

최신 설치 파일은 이 저장소의 **Releases** 페이지에서 받으세요. Mac용 `.dmg`(Apple 실리콘, macOS 14 이상), Windows용 `.zip`(Windows 10/11, 64비트)입니다.

## 설치

- **Mac:** `.dmg`를 열고 EVERYAI를 「응용 프로그램」으로 끌어다 놓습니다. 처음 실행할 때는 「시스템 설정 › 개인정보 보호 및 보안」에서 「그래도 열기」를 누르고, 「손쉬운 사용」「마이크」「음성 인식」 권한을 허용하세요.
- **Windows:** 압축을 풀고 `EVERYAI.exe`를 실행합니다. SmartScreen이 나타나면 「추가 정보 → 실행」을 누르세요. 정밀 터치패드가 필요합니다.
- 설치 가이드(PDF): [설치 가이드(영어)](../docs/install/install-guide-en.pdf)

## 필요한 API 키

- **DeepSeek**(필수): 텍스트 처리에 사용됩니다.
- **SiliconFlow**(Windows 권장): 음성 인식에 사용됩니다.
- **OpenRouter**(선택): 무료 모델이며, 실패하면 자동으로 DeepSeek로 전환됩니다.

이 저장소에는 어떤 키도 포함되어 있지 않습니다. 직접 준비해 주세요.

## 소스에서 빌드하기

- **Mac:** Xcode 명령줄 도구를 설치한 뒤 `mac/install.sh`(빌드 후 /Applications에 설치) 또는 `mac/make_dmg.sh`(`.dmg` 생성)를 실행하세요.
- **Windows:** .NET 10 SDK를 설치한 뒤 `windows/build.sh`(Mac/Linux에서 크로스 컴파일)를 실행하거나, Windows에서 `dotnet publish -c Release`를 실행하세요.

## 개인정보 보호

키는 내 기기에만 저장됩니다. 음성은 내 기기 또는 선택한 서비스에서 인식됩니다. 처리할 텍스트만 선택한 AI 서비스로 전송됩니다.

## 알려진 제한 사항

- Mac 버전은 Apple의 비공개 프레임워크 *MultitouchSupport*(`dlopen`으로 로드)를 사용해 트랙패드를 읽습니다. 공개 API가 아니므로 Mac App Store에 올릴 수 없고, 시스템 업데이트 후 동작하지 않을 수 있습니다.
- 앱은 Apple이나 Microsoft의 서명·공증을 받지 않았으므로 처음 열 때 시스템 경고가 표시됩니다.

## 라이선스

MIT. [LICENSE](../LICENSE) 및 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)를 참고하세요.
