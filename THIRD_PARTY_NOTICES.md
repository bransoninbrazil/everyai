# Third-party notices

EVERYAI itself is released under the AGPL-3.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)); v0.1.0 was released under the MIT License.
It relies on the following third-party components and services.

## Libraries bundled in the Windows build

| Component | License | Notes |
|---|---|---|
| [NAudio](https://github.com/naudio/NAudio) (`NAudio.WinMM`, `NAudio.Core`) | MIT | Microphone recording on Windows. |
| `System.Security.Cryptography.ProtectedData` (Microsoft) | MIT | Encrypts API keys on disk with Windows DPAPI. |

Both are restored from NuGet at build time; their source is not included in this repository. See each package's own license text for the full terms.

## Apple private framework (Mac)

The Mac version reads the trackpad through Apple's private **MultitouchSupport** framework, loaded at run time with `dlopen`. This is **not a public API**:

- the app cannot be distributed through the Mac App Store;
- a macOS update may change or remove the framework and break the five-finger gestures.

No Apple code is included in this repository.

## AI services

EVERYAI sends text (and, depending on your settings, audio) to the AI service you choose. On Mac that is CreaDuck after you sign in, or another provider with **your own API key**. Examples:

- **DeepSeek**
- **OpenRouter**
- **SiliconFlow (硅基流动)**

These services are governed by their own terms and privacy policies. **This repository contains no API keys.**
