# EVERYAI FAQ / 常见问题

Applies to Mac version 0.4.4. 适用版本：Mac 版 0.4.4。

[English](#english) | [中文](#中文)

## English

### What is EVERYAI?

EVERYAI is an open-source Mac app that lets you talk to AI in any text field. Rotate five fingers on the trackpad to choose a mode, press and hold to speak, and release. The result is written into the field you were typing in. It can translate, polish, answer questions, and edit selected text.

### Which computers does EVERYAI support?

EVERYAI 0.4.4 needs a Mac with Apple silicon, macOS 14 or later, and a trackpad. The Windows version stays at 0.1.0 and needs 64-bit Windows 10 or 11 with a Precision Touchpad.

### How much does EVERYAI cost?

The installer is a free download from GitHub. AI use is billed by the service you choose: CreaDuck credits, or your own account with another provider. Speech recognition in the Basic tier is free, and models that run on your Mac through Ollama or LM Studio have no usage fee.

### Do I need an API key?

No. You can sign in with a CreaDuck account instead. If you prefer another provider, open **Settings > AI Technology Plan and Model Selection**, switch a model step to **Other providers**, and enter your own key. From 0.4.3, CreaDuck works by sign-in only: there is no field for pasting a CreaDuck key.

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

### Does EVERYAI format emails?

Yes, from version 0.4.4. In an email window, Smart pick, Polish, the translation modes, Free, and your own modes return a greeting, paragraphs, a closing line, and a signature. Set the signature in **Settings > Knob positions > Write Email**. If it is empty, EVERYAI uses the full name of your Mac user account.

### How do I switch to another CreaDuck account?

Open **Settings** and click **Sign in with another account** on the account card. If CREADUCK-API is installed, EVERYAI opens it, and your other CreaDuck apps change account too. Otherwise EVERYAI signs out and starts a new sign-in.

### How do I turn on the full-screen dial?

Open **Settings** and turn on **Full-screen interface mode**, below **My vocabulary**. Rotating then splits the whole screen into vertical strips, one per mode. It is off by default.

### How do I update EVERYAI?

Download the new .dmg from the [gitmefive store](https://store.creaduck.com/app/?id=com.creaduck.everyai) or [GitHub Releases](https://github.com/bransoninbrazil/everyai/releases/latest), quit EVERYAI, and replace it in Applications. Your settings and keys are kept. When you update from 0.4.2 or earlier, grant Accessibility, Microphone, and Speech Recognition again, because the app identifier changed in 0.4.3. If the gestures stop working after an update, remove EVERYAI from the Accessibility list and add it again. **Check for Updates…** in the menu opens the store in CREADUCK-API if you have it installed.

### How do I uninstall EVERYAI?

Quit it from the menu bar and move it from Applications to the Trash. To remove your keys and vocabulary too, delete `~/Library/Application Support/EVERYAI/`.

### What license does EVERYAI use?

AGPL-3.0 with extra attribution terms from version 0.4.2, see [NOTICE](../NOTICE). Version 0.1.0, including the Windows version, stays under the MIT License.

## 中文

### EVERYAI 是什么？

EVERYAI 是一款开源的 Mac 软件，让你在任意输入框里和 AI 说话。五指在触控板上转动选档位，按住说话，松开后结果直接写进输入框。它可以翻译、润色、回答问题，也可以按你说的修改选中的文字。

### 哪些电脑能用 EVERYAI？

EVERYAI 0.4.4 需要 Apple 芯片的 Mac、macOS 14 或更新版本，以及触控板。Windows 版仍是 0.1.0，需要 64 位的 Windows 10 或 11 和精确式触摸板。

### EVERYAI 怎么收费？

安装包可以在 GitHub 免费下载。AI 用量由你选的服务收费：用 CreaDuck 扣积分，用其他服务商按你自己的账户计费。基础版的语音识别免费，用 Ollama 或 LM Studio 在本机运行的模型没有用量费。

### 一定要有 API 密钥吗？

不用，登录 CreaDuck 账号就能用。想用其他服务商，打开“设置 > AI 技术方案与模型选择”，在模型那一步切换到“其他服务商”，填自己的密钥。从 0.4.3 起，CreaDuck 只用登录，不再有粘贴 CreaDuck 密钥的地方。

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

### EVERYAI 能排邮件格式吗？

能，从 0.4.4 起。在邮件窗口里用智能推荐、润色、翻译、自由或自己加的档位，结果会有称呼、分段、祝语和署名。署名在“设置 > 旋钮档位 > 写邮件”里填，空着就用这台 Mac 的用户全名。

### 怎么换成另一个 CreaDuck 账号？

打开“设置”，点账号卡片上的“用另一个账号登录”。装了 CREADUCK-API 时，EVERYAI 会打开它来换，其他 CreaDuck 软件也会一起换。没装时，EVERYAI 会先退出，再重新登录。

### 怎么打开全屏的旋钮？

打开“设置”，在“我的词库”下面把“界面全屏模式”打开。之后转动选档时，整块屏幕会分成几个竖条，一条一个档位。默认是“否”。

### 怎么更新 EVERYAI？

到 [gitmefive 商城](https://store.creaduck.com/app/?id=com.creaduck.everyai)或 [GitHub Releases](https://github.com/bransoninbrazil/everyai/releases/latest) 下载新的安装包，退出 EVERYAI，在“应用程序”里替换它。设置和密钥会保留。从 0.4.2 或更早的版本更新时，因为 0.4.3 换了软件标识，辅助功能、麦克风和语音识别要重新允许一次。更新后手势没反应的话，在辅助功能列表里删掉 EVERYAI 再加回来。装了 CREADUCK-API 时，菜单里的“检查更新…”会打开它的商城。

### 怎么卸载 EVERYAI？

从菜单栏退出，再把它从“应用程序”拖进废纸篓。想把密钥和词库也删掉，就删除 `~/Library/Application Support/EVERYAI/`。

### EVERYAI 用什么许可？

从 0.4.2 起是 AGPL-3.0，另有署名要求，见 [NOTICE](../NOTICE)。0.1.0（包括 Windows 版）仍是 MIT 许可。
