[English](README.md) | [简体中文](docs/README.zh-Hans.md) | [繁體中文](docs/README.zh-Hant.md) | [Español](docs/README.es.md) | [Português](docs/README.pt.md) | [Français](docs/README.fr.md) | [Deutsch](docs/README.de.md) | [Italiano](docs/README.it.md) | [日本語](docs/README.ja.md) | [한국어](docs/README.ko.md) | [العربية](docs/README.ar.md)

# EVERYAI

**Turn every text box into a conversation with AI.**

EVERYAI lets you talk to AI from any text field on your Mac or Windows PC. Rotate five fingers on the trackpad to pick a mode, press and hold to speak, release, and the result is written straight back into the box you were typing in.

## Features

- **Five-finger dial** to pick a mode: Smart pick, 3 custom modes, or Free.
- **Press and hold to talk, release to write back** into the current text field.
- **Selected text:** click once to process it instantly, or speak an instruction to change it (e.g. “make it Japanese”).
- **Auto-recommend by window:** in chat apps it translates into the other person's language; in AI chat it optimizes your prompt; in an address bar it types the URL; in email it tidies the format.
- **Translation tone follows the scenario** automatically.
- **Version history:** go back and forth between AI versions with Right ⌘ / Right Ctrl + ↑ ↓.
- **Pure dictation:** hold Right ⌘ (Mac) / Right Ctrl (Windows) to type exactly what you say, no AI involved.
- **11 interface languages.**

## Demo video

Demo videos can be downloaded from this repository's **Releases** page: English version (`EVERYAI-demo-en.mp4`) and Chinese version (`EVERYAI-demo-zh.mp4`).

## Download

Download the latest installer from this repository's **Releases** page: a `.dmg` for Mac (Apple silicon, macOS 14+) and a `.zip` for Windows (10/11, 64-bit).

## Install

- **Mac:** open the `.dmg` and drag EVERYAI into *Applications*. The first time, open *System Settings › Privacy & Security* and click **Open Anyway**. Grant the *Accessibility*, *Microphone* and *Speech Recognition* permissions.
- **Windows:** unzip and run `EVERYAI.exe`. If SmartScreen appears, click **More info → Run anyway**. A Precision Touchpad is required.
- Step-by-step illustrated guide (PDF): [Installation guide (English)](docs/install/install-guide-en.pdf)

## API keys you need

- **DeepSeek** (required): used to process your text.
- **SiliconFlow** (recommended on Windows): used for speech recognition.
- **OpenRouter** (optional): free models, with automatic fallback to DeepSeek.

No key is included in this repository. Bring your own.

## Build from source

- **Mac:** install the Xcode command line tools, then run `mac/install.sh` (builds and installs to /Applications) or `mac/make_dmg.sh` (builds a `.dmg`).
- **Windows:** install the .NET 10 SDK, then run `windows/build.sh` (on Mac/Linux, cross-compiles) or `dotnet publish -c Release` on Windows.

## Privacy

Your keys are stored only on your machine. Speech is recognized on your machine or on the service you choose. Only the text to be processed is sent to the AI service you choose.

## Known limitations

- The Mac version reads the trackpad through Apple's private *MultitouchSupport* framework (loaded with `dlopen`). It is not public API, so it cannot be on the Mac App Store and may break after a system update.
- The apps are not signed or notarized by Apple or Microsoft, so the system will warn you the first time you open them.

## License

MIT. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
