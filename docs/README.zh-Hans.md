[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**让每一个输入框，都能和 AI 对话。**

EVERYAI 让你在 Mac 或 Windows 的任何输入框里直接和 AI 对话：在触控板上五指旋转选档，按住说话，松开后结果直接写回你正在输入的地方。

<!-- quick-start:start -->
## 快速开始

**下载**（最新版本）：

- 🍎 **Mac：**[EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows：**[EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**系统要求**

- **Mac：**Apple 芯片（M 系列），macOS 14 及以上。
- **Windows：**Windows 10 / 11，64 位，需要精确式触控板。

**三步上手**

1. 用上面的链接**下载**对应系统的安装包。
2. **安装并首次打开。**Mac：打开 `.dmg`，把 EVERYAI 拖进「应用程序」。如果系统提示「无法验证开发者」，在「应用程序」里按住 Control 点 EVERYAI，选「打开」；或到「系统设置 › 隐私与安全性」点「仍要打开」。然后授予「辅助功能」「麦克风」「语音识别」权限。Windows：解压后运行 `EVERYAI.exe`。若出现 SmartScreen，点「更多信息 → 仍要运行」。
3. **填入你自己的 API Key，开始使用。**打开 EVERYAI 设置 › AI 服务，粘贴你的 DeepSeek API Key，点「保存」。然后五指放在触控板上转动选档，按住说话，松开后结果就写进输入框。

**看演示、看说明：**演示视频：[英文版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [中文版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — 安装指南（PDF）：[英文](../docs/install/install-guide-en.pdf) · [简体中文](../docs/install/install-guide-zh-Hans.pdf) · [葡萄牙语](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 功能

- **五指旋钮选档**：智能推荐、3 个自定义功能、自由。
- **按下说话、松开写回**当前输入框。
- **选中文字**：单击即可直接处理，或说一句指令来修改（如「变成日文」）。
- **按窗口自动推荐**：聊天按对方语言翻译，AI 对话优化 Prompt，地址栏输入网址，邮件整理格式。
- **翻译语气按场景自动**调整。
- **版本回看**：右 ⌘ / 右 Ctrl + ↑ ↓ 在 AI 给过的几版之间切换。
- **纯听写**：按住右 ⌘（Mac）/ 右 Ctrl（Windows），原话直接写入，不经过 AI。
- **11 种界面语言。**

## 演示视频

演示视频可在本仓库的 **Releases** 页面下载：英文版（`EVERYAI-demo-en.mp4`）和中文版（`EVERYAI-demo-zh.mp4`）。

## 下载

请到本仓库的 **Releases** 页面下载最新安装包：Mac 版 `.dmg`（Apple 芯片，macOS 14+），Windows 版 `.zip`（Windows 10/11 64 位）。

## 安装

- **Mac：**打开 `.dmg`，把 EVERYAI 拖进「应用程序」。首次打开请到「系统设置 › 隐私与安全性」点「仍要打开」，并授予「辅助功能」「麦克风」「语音识别」权限。
- **Windows：**解压后运行 `EVERYAI.exe`。若出现 SmartScreen，点「更多信息 → 仍要运行」。需要精确式触控板。
- 安装指南（PDF）：[安装说明（简体中文）](../docs/install/install-guide-zh-Hans.pdf)

## 需要的 Key

- **DeepSeek**（必填）：用于处理文字。
- **硅基流动 SiliconFlow**（Windows 推荐）：用于语音识别。
- **OpenRouter**（可选）：免费模型，失败时自动换回 DeepSeek。

本仓库不含任何 Key，请自备。

## 从源码构建

- **Mac：**安装 Xcode 命令行工具，然后运行 `mac/install.sh`（编译并安装到 /Applications）或 `mac/make_dmg.sh`（打 `.dmg` 包）。
- **Windows：**安装 .NET 10 SDK，然后运行 `windows/build.sh`（Mac/Linux 上交叉编译），或在 Windows 上运行 `dotnet publish -c Release`。

## 隐私

Key 只存在你的本机；语音在本机或你选的服务上识别；只有要处理的文字会发给你选的 AI 服务。

## 已知限制

- Mac 版通过 `dlopen` 调用苹果私有框架 *MultitouchSupport* 读取触控板，这不是公开 API，不能上架 Mac App Store，系统更新后可能失效。
- 应用没有苹果/微软签名，首次打开时系统会拦一下。

## 许可证

MIT。见 [LICENSE](../LICENSE) 和 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。
