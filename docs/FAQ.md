# EVERYAI FAQ / 常见问题

Applies to Mac version 0.4.2. 适用版本：Mac 版 0.4.2。

[English](#english) | [中文](#中文)

## English

### What is EVERYAI?

EVERYAI is an open-source Mac app that lets you talk to AI in any text field. Rotate five fingers on the trackpad to choose a mode, press and hold to speak, and release. The result is written into the field you were typing in. It can translate, polish, answer questions, and edit selected text.

### Which computers does EVERYAI support?

EVERYAI 0.4.2 needs a Mac with Apple silicon, macOS 14 or later, and a trackpad. The Windows version stays at 0.1.0 and needs 64-bit Windows 10 or 11 with a Precision Touchpad.

### How much does EVERYAI cost?

The installer is a free download from GitHub. AI use is billed by the service you choose: CreaDuck credits, or your own account with another provider. Speech recognition in the Basic tier is free, and models that run on your Mac through Ollama or LM Studio have no usage fee.

### Do I need an API key?

No. You can sign in with a CreaDuck account instead. If you prefer another provider, enter your own key in **Settings > AI Service**.

### What does EVERYAI send to the cloud?

- **Basic:** speech is recognized on your Mac when macOS supports that for your language; otherwise Apple's service recognizes it. The text to process goes to the AI service you chose.
- **Pro and Ultra:** the recording also goes to the AI service.
- **Dictation with Right ⌘:** the words are not sent to a text model. With Pro or Ultra as the default tier, the recording goes to cloud speech recognition.

### What does EVERYAI store on my Mac?

API keys and imported vocabulary are in `~/Library/Application Support/EVERYAI/`. A log in `~/Library/Logs/EVERYAI.log` helps with troubleshooting. It contains what you said and the beginning of each result, so check it before you share it. You can delete it at any time.

### Nothing happens when I press with five fingers. What should I check?

1. In **Settings > System permissions**, all three permissions should show a green check.
2. If EVERYAI is listed under Accessibility but still shows as off, remove it from the list with **−**, then add it again from Applications.
3. Turn off four- and five-finger gestures in **System Settings > Trackpad > More Gestures**.
4. Quit EVERYAI and open it again.

### Why is EVERYAI not on the Mac App Store?

It reads the trackpad through MultitouchSupport, a private Apple framework, which the App Store does not allow. A macOS update may break the gestures.

### How do I update EVERYAI?

Download the new .dmg from [Releases](https://github.com/bransoninbrazil/everyai/releases/latest), quit EVERYAI, and replace it in Applications. Your settings and keys are kept. If the gestures stop working after an update, remove EVERYAI from the Accessibility list and add it again. **Check for Updates…** in the menu opens the store in CREADUCK-API if you have it installed.

### How do I uninstall EVERYAI?

Quit it from the menu bar and move it from Applications to the Trash. To remove your keys and vocabulary too, delete `~/Library/Application Support/EVERYAI/`.

### What license does EVERYAI use?

AGPL-3.0 with extra attribution terms from version 0.4.2, see [NOTICE](../NOTICE). Version 0.1.0, including the Windows version, stays under the MIT License.

## 中文

### EVERYAI 是什么？

EVERYAI 是一款开源的 Mac 软件，让你在任意输入框里和 AI 说话。五指在触控板上转动选档位，按住说话，松开后结果直接写进输入框。它可以翻译、润色、回答问题，也可以按你说的修改选中的文字。

### 哪些电脑能用 EVERYAI？

EVERYAI 0.4.2 需要 Apple 芯片的 Mac、macOS 14 或更新版本，以及触控板。Windows 版仍是 0.1.0，需要 64 位的 Windows 10 或 11 和精确式触摸板。

### EVERYAI 怎么收费？

安装包可以在 GitHub 免费下载。AI 用量由你选的服务收费：用 CreaDuck 扣积分，用其他服务商按你自己的账户计费。基础版的语音识别免费，用 Ollama 或 LM Studio 在本机运行的模型没有用量费。

### 一定要有 API 密钥吗？

不用，登录 CreaDuck 账号就能用。想用其他服务商，在“设置 > AI 服务”里填自己的密钥。

### EVERYAI 会把哪些内容发到网上？

- **基础版**：系统支持在本机识别你的语言时，语音只在本机识别，否则由苹果的服务识别。要处理的文字会发给你选的 AI 服务。
- **Pro 和 Ultra**：录音也会发给 AI 服务。
- **右 ⌘ 听写**：文字不会交给文本模型。默认版本是 Pro 或 Ultra 时，录音会发到云端识别。

### EVERYAI 在我电脑上存了什么？

API 密钥和导入的词库在 `~/Library/Application Support/EVERYAI/`。`~/Library/Logs/EVERYAI.log` 是排查问题用的日志，里面有你说过的话和每次结果的开头，发给别人前请先看一遍，也可以随时删除。

### 五指按下没有反应怎么办？

1. 在“设置 > 系统权限”里看三项是不是都打了绿勾。
2. 辅助功能列表里有 EVERYAI，但仍显示没打开：先用“−”删掉它，再从“应用程序”加回来。
3. 到“系统设置 > 触控板 > 更多手势”里关掉四指和五指的手势。
4. 退出 EVERYAI，再重新打开。

### 为什么 Mac App Store 里没有 EVERYAI？

它用苹果的私有框架 MultitouchSupport 读取触控板，App Store 不允许这样做。macOS 更新后，手势也可能失效。

### 怎么更新 EVERYAI？

到 [Releases](https://github.com/bransoninbrazil/everyai/releases/latest) 下载新的安装包，退出 EVERYAI，在“应用程序”里替换它。设置和密钥会保留。更新后手势没反应的话，在辅助功能列表里删掉 EVERYAI 再加回来。装了 CREADUCK-API 时，菜单里的“检查更新…”会打开它的商城。

### 怎么卸载 EVERYAI？

从菜单栏退出，再把它从“应用程序”拖进废纸篓。想把密钥和词库也删掉，就删除 `~/Library/Application Support/EVERYAI/`。

### EVERYAI 用什么许可？

从 0.4.2 起是 AGPL-3.0，另有署名要求，见 [NOTICE](../NOTICE)。0.1.0（包括 Windows 版）仍是 MIT 许可。
