[English](README.md) | [简体中文](docs/README.zh-Hans.md) | [繁體中文](docs/README.zh-Hant.md) | [Español](docs/README.es.md) | [Português](docs/README.pt.md) | [Français](docs/README.fr.md) | [Deutsch](docs/README.de.md) | [Italiano](docs/README.it.md) | [日本語](docs/README.ja.md) | [한국어](docs/README.ko.md) | [العربية](docs/README.ar.md)

# EVERYAI

**Turn every text box into a conversation with AI.**

EVERYAI lets you talk to AI from any text field on your Mac or Windows PC. Rotate five fingers on the trackpad to pick a mode, press and hold to speak, release, and the result is written straight back into the box you were typing in.

<!-- quick-start:start -->
## Quick start

**Download** (latest release):

🛍️ **Get EVERYAI for Mac from the [gitmefive store](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (free). You can also download it here from GitHub:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 bytes, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, older version):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**Cost:** the app is free. AI use is billed by the service you choose: CreaDuck credits, or your own account with another provider. Speech recognition in the Basic tier is free.

**System requirements**

- **Mac:** Apple silicon (M-series), macOS 14 or later.
- **Windows:** Windows 10 / 11, 64-bit, with a Precision Touchpad.

**3 steps to get going**

1. **Download** the installer for your system using the links above.
2. **Install and open it the first time.** Mac: open the `.dmg` and drag EVERYAI into *Applications*. If macOS says it can't verify the developer, Control-click (right-click) EVERYAI in Applications and choose **Open**, or go to *System Settings › Privacy & Security* and click **Open Anyway**. The first time it opens, read and accept the legal documents, then grant the *Accessibility*, *Microphone* and *Speech Recognition* permissions. Windows: unzip and run `EVERYAI.exe`. If SmartScreen appears, click **More info → Run anyway**.
3. **Sign in and use it.** Open EVERYAI Settings and click **One-click sign-in to CreaDuck** at the top (one account for all models, no keys to copy). You can also choose *Other providers* and paste your own API key. Then put five fingers on the trackpad and rotate to pick a mode, press and hold to talk, and release: the result is written into the text field.

**Watch and read more:** Demo video: [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — Install guide for 0.1.0 and Windows (PDF): [English](docs/install/install-guide-en.pdf) · [简体中文](docs/install/install-guide-zh-Hans.pdf) · [Português](docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Features

- **Five-finger dial** to pick a mode. Reorder modes by dragging, add your own, or hide the ones you don't use (up to 5 on the dial).
- **Press and hold to talk, release to write back** into the current text field.
- **Selected text:** click once to process it instantly, or speak an instruction to change it (e.g. “make it Japanese”).
- **Auto-recommend by window:** in chat apps it translates into the other person's language; in AI chat it optimizes your prompt; in an address bar it types the URL; in email it tidies the format.
- **Email format (Mac):** in an email window, Smart pick, Polish, translation, Free, and your own modes return a finished email: greeting, paragraphs, closing line, and signature. Set the signature in Settings › Knob positions › Write Email.
- **Full-screen interface mode (Mac):** an optional dial that splits the whole screen into vertical strips. Off by default; turn it on in Settings, below My vocabulary.
- **Translation tone follows the scenario** automatically.
- **Version history:** go back and forth between AI versions with Right ⌘ / Right Ctrl + ↑ ↓.
- **Pure dictation:** hold Right ⌘ (Mac) / Right Ctrl (Windows) to type exactly what you say, no AI involved.
- **11 interface languages.**

## Documentation

| File | For |
|---|---|
| [Tutorial](docs/TUTORIAL.md) ([中文](docs/TUTORIAL.zh-Hans.md)) | First-time users, step by step |
| [FAQ](docs/FAQ.md) | Cost, privacy, and troubleshooting |
| [Changelog](CHANGELOG.md) | What changed in each version |
| [llms.txt](llms.txt) | AI assistants: a short fact sheet |
| [llms-full.txt](llms-full.txt) | AI assistants: all documentation in one file |
| [AGENTS.md](AGENTS.md) | AI coding agents working on the source |

## Demo video

Demo videos can be downloaded from this repository's **Releases** page: the English (`EVERYAI-demo-en.mp4`) and Chinese (`EVERYAI-demo-zh.mp4`) videos for 0.4.4 are both in v0.4.4.

## Download

Download the latest installer from this repository's **Releases** page: a `.dmg` for Mac (Apple silicon, macOS 14+) and a `.zip` for Windows (10/11, 64-bit).

## Install

- **Mac:** open the `.dmg` and drag EVERYAI into *Applications*. The first time, open *System Settings › Privacy & Security* and click **Open Anyway**. Grant the *Accessibility*, *Microphone* and *Speech Recognition* permissions.
- **Windows:** unzip and run `EVERYAI.exe`. If SmartScreen appears, click **More info → Run anyway**. A Precision Touchpad is required.
- Installation guide for 0.1.0 and Windows (PDF): [Installation guide (English)](docs/install/install-guide-en.pdf)

## AI service

- **Mac 0.4.4:** sign in with a CreaDuck account at the top of Settings. Three tiers: *Basic* (on-device speech recognition + text model), *Pro* (cloud speech recognition + text model) and *Ultra* (a voice model that listens directly). Or pick *Other providers* (DeepSeek, OpenRouter, Zhipu, a local server, …) and paste your own key. Choose the tier and the model for each step in Settings › *AI Technology Plan and Model Selection*. To change accounts, click *Sign in with another account*.
- **Windows 0.1.0:** bring your own keys: DeepSeek (required), SiliconFlow (recommended, speech recognition), OpenRouter (optional).

No key is included in this repository.

## Build from source

- **Mac:** install the Xcode command line tools, then run `cd mac && ./install.sh` (builds and installs to /Applications) or `cd mac && ./make_dmg.sh` (builds a `.dmg` in `mac/dist/`).
- **Windows:** install the .NET 10 SDK, then run `windows/build.sh` (on Mac/Linux, cross-compiles) or `dotnet publish -c Release` on Windows.

## Privacy

Your keys are stored only on your machine. In the Basic tier speech is recognized on your Mac; in Pro and Ultra the recording is sent to the AI service you chose. Only the text (or recording) to be processed is sent. Full details are in the privacy policy shown in the app (`mac/legal/privacy.html`).

## Known limitations

- The Mac version reads the trackpad through Apple's private *MultitouchSupport* framework (loaded with `dlopen`). It is not public API, so it cannot be on the Mac App Store and may break after a system update.
- The apps are not signed or notarized by Apple or Microsoft, so the system will warn you the first time you open them.

## License

Starting with Mac 0.4.2, EVERYAI is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)**, with additional attribution terms under Section 7. See [LICENSE](LICENSE), [NOTICE](NOTICE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Versions released earlier (v0.1.0, including the Windows version) remain available under the MIT License they were published with.

Contact: business@creaduck.com
