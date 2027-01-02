[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**把每一个文本框都变成与 AI 的对话。**

EVERYAI 让你在 Mac 或 Windows PC 上的任意文本框中与 AI 对话。在触控板上用五指旋转来选择模式，按住说话，松开后结果会直接写回你正在输入的文本框。

<!-- quick-start:start -->
## 快速开始

**下载**（最新版本）：

🛍️ **Mac 版推荐从 [gitmefive 商城](https://store.creaduck.com/app/?id=com.creaduck.everyai)获取**（免费）。也可以直接从 GitHub 下载：

- 🍎 **Mac (0.4.4)：** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)，1,763,862 字节，SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0，较旧版本)：** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**费用：** 软件免费。AI 用量由你选的服务收费：用 CreaDuck 扣积分，用其他服务商按你自己的账户计费。基础版（Basic）的语音识别免费。

**系统要求**

- **Mac：** Apple 芯片（M 系列），macOS 14 或更高版本。
- **Windows：** Windows 10 / 11，64 位，配备 Precision Touchpad。

**三步上手**

1. **下载**适合你系统的安装包，使用上方链接。
2. **首次安装并打开。** Mac：打开 `.dmg`，将 EVERYAI 拖入*应用程序*。如果 macOS 提示无法验证开发者，请在*应用程序*中按住 Control 键点按（右键点按）EVERYAI 并选择**打开**，或前往*系统设置 › 隐私与安全性*并点击**仍要打开**。首次打开时，请阅读并接受法律文件，然后授予*辅助功能*、*麦克风*和*语音识别*权限。Windows：解压并运行 `EVERYAI.exe`。如果出现 SmartScreen，请点击**更多信息 → 仍要运行**。
3. **登录并开始使用。** 打开 EVERYAI 设置，在最上面点击**一键登录 CreaDuck**（一个账号即可使用所有模型，无需复制密钥）。你也可以选择*其他提供商*并粘贴自己的 API 密钥。然后将五指放在触控板上旋转以选择模式，按住说话，松开：结果会写入文本框中。

**观看和阅读更多：** 演示视频：[English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — 0.1.0 和 Windows 版的安装指南（PDF）：[English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 功能

- **五指拨盘**选择模式。拖动可重新排序模式，添加自己的模式，或隐藏不用的模式（拨盘上最多 5 个）。
- **按住说话，松开写回**当前文本框。
- **选中文本：** 单击一次即可立即处理，或说出指令来修改它（例如“改成日语”）。
- **按窗口自动推荐：** 在聊天应用中翻译成对方的语言；在 AI 聊天中优化你的提示词；在地址栏中输入网址；在邮件中整理格式。
- **邮件格式（Mac）：** 在邮件窗口里用智能推荐、润色、翻译、自由或自己写的档位，结果会排成完整的邮件：称呼、分段、祝语和署名。署名在“设置 › 旋钮档位 › 写邮件”里填。
- **界面全屏模式（Mac）：** 可选的旋钮样式，转动选档时整块屏幕分成几个竖条。默认关闭，在设置首页“我的词库”下面打开。
- **翻译语气自动跟随场景**。
- **版本历史：** 使用右 ⌘ / 右 Ctrl + ↑ ↓ 在 AI 版本之间来回切换。
- **纯听写：** 按住右 ⌘（Mac）/ 右 Ctrl（Windows）即可原样输入你说的话，不涉及 AI。
- **11 种界面语言。**

## 说明文件

| 文件 | 给谁看 |
|---|---|
| [使用教程](TUTORIAL.zh-Hans.md) | 第一次使用的人，一步一步讲 |
| [常见问题](FAQ.md) | 想了解费用、隐私，或遇到问题的人 |
| [更新记录](../CHANGELOG.md) | 想知道每个版本改了什么的人 |
| [llms.txt](../llms.txt) | AI 助手，集中列出准确信息 |
| [llms-full.txt](../llms-full.txt) | AI 助手，全部说明合成一个文件 |
| [AGENTS.md](../AGENTS.md) | 帮忙改代码的 AI |

## 演示视频

演示视频可从本仓库的 **Releases** 页面下载：英文版（`EVERYAI-demo-en.mp4`）和中文版（`EVERYAI-demo-zh.mp4`）都对应 0.4.4，都在 v0.4.4 里。

## 下载

从本仓库的 **Releases** 页面下载最新安装包：Mac 版为 `.dmg`（Apple 芯片，macOS 14+），Windows 版为 `.zip`（10/11，64 位）。

## 安装

- **Mac：** 打开 `.dmg`，将 EVERYAI 拖入*应用程序*。首次打开时，前往*系统设置 › 隐私与安全性*并点击**仍要打开**。授予*辅助功能*、*麦克风*和*语音识别*权限。
- **Windows：** 解压并运行 `EVERYAI.exe`。如果出现 SmartScreen，请点击**更多信息 → 仍要运行**。需要 Precision Touchpad。
- 0.1.0 和 Windows 版的安装指南（PDF）：[安装指南（英文）](install/install-guide-en.pdf)

## AI 服务

- **Mac 0.4.4：** 在设置最上面用 CreaDuck 账号登录。三个档位：*Basic*（设备端语音识别 + 文本模型）、*Pro*（云端语音识别 + 文本模型）和 *Ultra*（直接聆听的语音模型）。或者选择*其他提供商*（DeepSeek、OpenRouter、智谱、本地服务器……）并粘贴自己的密钥。在“设置 › AI 技术方案与模型选择”里选版本和每一步用的模型。换账号点“用另一个账号登录”。
- **Windows 0.1.0：** 自带密钥：DeepSeek（必需）、SiliconFlow（推荐，语音识别）、OpenRouter（可选）。

本仓库不包含任何密钥。

## 从源码构建

- **Mac：** 安装 Xcode 命令行工具，然后运行 `cd mac && ./install.sh`（构建并安装到 /Applications）或 `cd mac && ./make_dmg.sh`（在 `mac/dist/` 中构建 `.dmg`）。
- **Windows：** 安装 .NET 10 SDK，然后运行 `windows/build.sh`（在 Mac/Linux 上交叉编译）或在 Windows 上运行 `dotnet publish -c Release`。

## 隐私

你的密钥仅存储在你的机器上。在 Basic 档位中，语音在你的 Mac 上识别；在 Pro 和 Ultra 档位中，录音会发送到你选择的 AI 服务。仅发送待处理的文本（或录音）。完整详情见应用内显示的隐私政策（`mac/legal/privacy.html`）。

## 已知限制

- Mac 版本通过 Apple 的私有 *MultitouchSupport* 框架（使用 `dlopen` 加载）读取触控板。它不是公开 API，因此无法上架 Mac App Store，且可能在系统更新后失效。
- 这些应用未经 Apple 或 Microsoft 签名或公证，因此首次打开时系统会发出警告。

## 许可证

从 Mac 0.4.2 开始，EVERYAI 采用 **GNU Affero General Public License v3.0 (AGPL-3.0)** 许可，并附带第 7 条下的额外署名条款。参见 [LICENSE](../LICENSE)、[NOTICE](../NOTICE) 和 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。

更早发布的版本（v0.1.0，包括 Windows 版本）仍按其发布时采用的 MIT 许可证提供。

联系：business@creaduck.com
