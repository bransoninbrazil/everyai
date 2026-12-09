[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**讓每一個輸入框，都能和 AI 對話。**

EVERYAI 讓你在 Mac 或 Windows 的任何輸入框裡直接和 AI 對話：在觸控板上五指旋轉選檔，按住說話，放開後結果直接寫回你正在輸入的地方。

<!-- quick-start:start -->
## 快速開始

**下載**（最新版本）：

- 🍎 **Mac：**[EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows：**[EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**系統需求**

- **Mac：**Apple 晶片（M 系列），macOS 14 以上。
- **Windows：**Windows 10 / 11，64 位元，需要精確式觸控板。

**三步上手**

1. 用上面的連結**下載**對應系統的安裝檔。
2. **安裝並首次開啟。**Mac：開啟 `.dmg`，把 EVERYAI 拖進「應用程式」。如果系統提示「無法驗證開發者」，在「應用程式」裡按住 Control 點 EVERYAI，選「打開」；或到「系統設定 › 隱私權與安全性」按「仍要打開」。然後授予「輔助使用」「麥克風」「語音辨識」權限。Windows：解壓縮後執行 `EVERYAI.exe`。若出現 SmartScreen，按「其他資訊 → 仍要執行」。
3. **填入你自己的 API Key，開始使用。**開啟 EVERYAI 設定 › AI 服務，貼上你的 DeepSeek API Key，按「儲存」。然後五指放在觸控板上轉動選檔，按住說話，放開後結果就寫進輸入框。

**看示範、看說明：**示範影片：[英文版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [中文版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — 安裝指南（PDF）：[英文](../docs/install/install-guide-en.pdf) · [簡體中文](../docs/install/install-guide-zh-Hans.pdf) · [葡萄牙語](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 功能

- **五指旋鈕選檔**：智慧推薦、3 個自訂功能、自由。
- **按下說話、放開寫回**目前的輸入框。
- **選取文字**：單擊即可直接處理，或說一句指令來修改（如「變成日文」）。
- **依視窗自動推薦**：聊天依對方語言翻譯，AI 對話優化 Prompt，網址列輸入網址，郵件整理格式。
- **翻譯語氣依場景自動**調整。
- **版本回看**：右 ⌘ / 右 Ctrl + ↑ ↓ 在 AI 給過的幾個版本之間切換。
- **純聽寫**：按住右 ⌘（Mac）/ 右 Ctrl（Windows），原話直接寫入，不經過 AI。
- **11 種介面語言。**

## 示範影片

示範影片可在本儲存庫的 **Releases** 頁面下載：英文版（`EVERYAI-demo-en.mp4`）和中文版（`EVERYAI-demo-zh.mp4`）。

## 下載

請到本儲存庫的 **Releases** 頁面下載最新安裝檔：Mac 版 `.dmg`（Apple 晶片，macOS 14+），Windows 版 `.zip`（Windows 10/11 64 位元）。

## 安裝

- **Mac：**開啟 `.dmg`，把 EVERYAI 拖進「應用程式」。首次開啟請到「系統設定 › 隱私權與安全性」按「仍要打開」，並授予「輔助使用」「麥克風」「語音辨識」權限。
- **Windows：**解壓縮後執行 `EVERYAI.exe`。若出現 SmartScreen，按「其他資訊 → 仍要執行」。需要精確式觸控板。
- 安裝指南（PDF）：[安裝說明（英文）](../docs/install/install-guide-en.pdf)

## 需要的 Key

- **DeepSeek**（必填）：用於處理文字。
- **矽基流動 SiliconFlow**（Windows 建議）：用於語音辨識。
- **OpenRouter**（選填）：免費模型，失敗時自動改用 DeepSeek。

本儲存庫不含任何 Key，請自備。

## 從原始碼建置

- **Mac：**安裝 Xcode 命令列工具，然後執行 `mac/install.sh`（編譯並安裝到 /Applications）或 `mac/make_dmg.sh`（打包 `.dmg`）。
- **Windows：**安裝 .NET 10 SDK，然後執行 `windows/build.sh`（在 Mac/Linux 上交叉編譯），或在 Windows 上執行 `dotnet publish -c Release`。

## 隱私

Key 只存在你的本機；語音在本機或你選擇的服務上辨識；只有要處理的文字會傳給你選擇的 AI 服務。

## 已知限制

- Mac 版透過 `dlopen` 呼叫蘋果私有框架 *MultitouchSupport* 讀取觸控板，這不是公開 API，無法上架 Mac App Store，系統更新後可能失效。
- 應用程式沒有蘋果/微軟簽署，首次開啟時系統會攔一下。

## 授權

MIT。見 [LICENSE](../LICENSE) 與 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。
