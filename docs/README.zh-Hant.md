[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**把每個文字框都變成與 AI 的對話。**

EVERYAI 讓你可以在 Mac 或 Windows PC 上的任何文字欄位中與 AI 對話。在觸控板上用五指旋轉來選擇模式，按住說話、放開，結果就會直接寫回你正在輸入的文字框。

<!-- quick-start:start -->
## 快速開始

**下載**（最新版本）：

🛍️ **Mac 版推薦從 [gitmefive 商城](https://store.creaduck.com/app/?id=com.creaduck.everyai)取得**（免費）。也可以直接從 GitHub 下載：

- 🍎 **Mac (0.4.4)：** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)，1,763,862 位元組，SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0，較舊版本)：** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**費用：** 軟體免費。AI 用量由你選的服務收費：用 CreaDuck 扣點數，用其他服務商按你自己的帳戶計費。基礎版（Basic）的語音辨識免費。

**系統需求**

- **Mac：** Apple 晶片（M 系列），macOS 14 或更新版本。
- **Windows：** Windows 10 / 11，64 位元，需具備 Precision Touchpad。

**3 個步驟即可開始**

1. **下載**適用於你系統的安裝程式，使用上方連結。
2. **安裝並首次開啟。** Mac：開啟 `.dmg` 並將 EVERYAI 拖曳到*應用程式*。如果 macOS 顯示無法驗證開發者，請在「應用程式」中按住 Control 鍵（右鍵）點按 EVERYAI 並選擇**打開**，或前往*系統設定 › 隱私權與安全性*並按一下**仍要打開**。首次開啟時，請閱讀並接受法律文件，然後授予*輔助使用*、*麥克風*與*語音辨識*權限。Windows：解壓縮並執行 `EVERYAI.exe`。如果出現 SmartScreen，請按一下**更多資訊 → 仍要執行**。
3. **登入並開始使用。** 開啟 EVERYAI 設定，在最上方按一下**一鍵登入 CreaDuck**（一個帳號即可使用所有模型，無需複製金鑰）。你也可以選擇*其他供應商*並貼上自己的 API 金鑰。接著將五指放在觸控板上旋轉以選擇模式，按住說話，然後放開：結果就會寫入文字欄位。

**觀看與閱讀更多：** 示範影片：[English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — 安裝指南（PDF）：[English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 功能

- **五指引盤**用來選擇模式。拖曳即可重新排序模式、新增自訂模式，或隱藏你不使用的模式（引盤上最多 5 個）。
- **按住說話、放開寫回**目前的文字欄位。
- **選取文字：** 按一下即可立即處理，或說出指令來修改它（例如「改成日文」）。
- **依視窗自動推薦：** 在聊天應用程式中會翻譯成對方的語言；在 AI 聊天中會最佳化你的提示詞；在網址列中會輸入 URL；在電子郵件中會整理格式。
- **郵件格式（Mac）：** 在郵件視窗裡使用智慧推薦、潤飾、翻譯、自由或自訂檔位時，結果會排成完整的郵件：稱呼、分段、祝語和署名。署名在「設定 › 旋鈕檔位 › 寫郵件」中填寫。
- **介面全螢幕模式（Mac）：** 可選的旋鈕樣式，轉動選檔時整個螢幕分成幾個直條。預設關閉，在設定首頁「我的詞庫」下方開啟。
- **翻譯語氣會依情境**自動調整。
- **版本歷史：** 使用 Right ⌘ / Right Ctrl + ↑ ↓ 在 AI 版本之間前後切換。
- **純聽寫：** 按住 Right ⌘（Mac）/ Right Ctrl（Windows）即可原樣輸入你說的話，不經過 AI。
- **11 種介面語言。**

## 示範影片

示範影片可從本儲存庫的 **Releases** 頁面下載：英文版（`EVERYAI-demo-en.mp4`）與中文版（`EVERYAI-demo-zh.mp4`）。

## 下載

從本儲存庫的 **Releases** 頁面下載最新安裝程式：Mac 使用 `.dmg`（Apple 晶片，macOS 14+），Windows 使用 `.zip`（10/11，64 位元）。

## 安裝

- **Mac：** 開啟 `.dmg` 並將 EVERYAI 拖曳到*應用程式*。首次開啟時，前往*系統設定 › 隱私權與安全性*並按一下**仍要打開**。授予*輔助使用*、*麥克風*與*語音辨識*權限。
- **Windows：** 解壓縮並執行 `EVERYAI.exe`。如果出現 SmartScreen，請按一下**更多資訊 → 仍要執行**。需要 Precision Touchpad。
- 安裝指南（PDF）：[安裝指南（英文）](install/install-guide-en.pdf)

## AI 服務

- **Mac 0.4.4：** 在設定最上方使用 CreaDuck 帳號登入。共有三個等級：*Basic*（裝置端語音辨識 + 文字模型）、*Pro*（雲端語音辨識 + 文字模型）與 *Ultra*（直接聆聽的語音模型）。或選擇*其他供應商*（DeepSeek、OpenRouter、智譜、本機伺服器……）並貼上自己的金鑰。在「設定 › AI 技術方案與模型選擇」中選擇版本和每一步使用的模型。要換帳號，按「用另一個帳號登入」。
- **Windows 0.1.0：** 自備金鑰：DeepSeek（必要）、SiliconFlow（建議，用於語音辨識）、OpenRouter（選用）。

本儲存庫不包含任何金鑰。

## 從原始碼建置

- **Mac：** 安裝 Xcode 命令列工具，然後執行 `cd mac && ./install.sh`（建置並安裝到 /Applications）或 `cd mac && ./make_dmg.sh`（在 `mac/dist/` 中建置 `.dmg`）。
- **Windows：** 安裝 .NET 10 SDK，然後執行 `windows/build.sh`（在 Mac/Linux 上交叉編譯）或在 Windows 上執行 `dotnet publish -c Release`。

## 隱私

你的金鑰只儲存在你的機器上。在 Basic 等級中，語音會在你的 Mac 上辨識；在 Pro 與 Ultra 中，錄音會傳送給你所選擇的 AI 服務。只會傳送要處理的文字（或錄音）。完整細節請見應用程式中顯示的隱私權政策（`mac/legal/privacy.html`）。

## 已知限制

- Mac 版本透過 Apple 的私有 *MultitouchSupport* 框架（以 `dlopen` 載入）讀取觸控板。這不是公開 API，因此無法上架 Mac App Store，且可能在系統更新後失效。
- 這些應用程式未經 Apple 或 Microsoft 簽署或公證，因此系統會在首次開啟時警告你。

## 授權

從 Mac 0.4.2 起，EVERYAI 採用 **GNU Affero General Public License v3.0 (AGPL-3.0)** 授權，並依第 7 條附加署名條款。請參閱 [LICENSE](../LICENSE)、[NOTICE](../NOTICE) 與 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。

較早發布的版本（v0.1.0，包含 Windows 版本）仍依其發布時所採用的 MIT License 提供。

聯絡：business@creaduck.com
