# EVERYAI tutorial

[English](TUTORIAL.md) | [简体中文](TUTORIAL.zh-Hans.md)

For EVERYAI 0.4.4 on Mac: Apple silicon, macOS 14 or later, with a trackpad. The Windows version is still 0.1.0 and works differently; see its [installation guide](install/install-guide-en.pdf).

## 1. Install

1. Get the .dmg from the [gitmefive store](https://store.creaduck.com/app/?id=com.creaduck.everyai) or [download it from GitHub](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), open it, and drag EVERYAI into **Applications**.
2. Open EVERYAI. If macOS says it can't verify the developer, go to **System Settings > Privacy & Security** and click **Open Anyway**. You only do this once.
3. Read the legal documents, then click **同意并开始** ("Agree and start"). This first window is in Chinese.

## 2. Grant three permissions

| Permission | Why EVERYAI needs it |
|---|---|
| Accessibility | To read selected text, write the result into the text field, and take over the five-finger press |
| Microphone | To hear you |
| Speech Recognition | To turn speech into text |

Click **Allow** when macOS asks. For Accessibility, turn on EVERYAI in **System Settings > Privacy & Security > Accessibility**. You can check all three in EVERYAI under **Settings > System permissions**.

If you update from 0.4.2 or earlier, grant all three again. Since 0.4.3 EVERYAI has a new app identifier, so macOS treats it as a new app. Your settings move over by themselves. If you update from 0.4.3, remove EVERYAI from the Accessibility list and add it again.

If five-finger gestures clash with macOS gestures, turn off the four- and five-finger ones in **System Settings > Trackpad > More Gestures**.

## 3. Connect an AI service

Open EVERYAI **Settings**. The first section, **CreaDuck account and AI models**, is where you connect. Pick one:

- **CreaDuck (simplest):** click **One-click sign-in to CreaDuck** and approve it in your browser. AI use is charged to your CreaDuck credits. If CREADUCK-API is installed, sign in there and EVERYAI follows. To change accounts later, click **Sign in with another account** on the account card. If CREADUCK-API is installed, this opens it, and your other apps change account too.
- **Other providers:** open **AI Technology Plan and Model Selection** below the account card. Under a model step, switch from CreaDuck to **Other providers** and enter your own API key. DeepSeek, OpenAI, Claude, Gemini, OpenRouter, Kimi, Qwen, and others are built in. Ollama and LM Studio on your own Mac work without a key, and you can add any OpenAI- or Anthropic-compatible address.

## 4. Say your first sentence

1. Click in any text field, such as a chat box or a note.
2. Put five fingers on the trackpad. The dial appears. Rotate to choose a mode.
3. Press the trackpad down and hold it while you talk, for up to 60 seconds.
4. Release. The result is written where your cursor is.

If you don't like the result, do it again. In most apps EVERYAI replaces its last version instead of adding a second one.

## 5. The five modes

| Mode | What it does |
|---|---|
| Smart pick | Chooses for you. In a chat it translates into the other person's language, or polishes if you share a language. In an AI chat it improves your prompt, in an address bar it enters the URL, and in email it formats a message (see below) |
| English ↔ Spanish | Translates in both directions |
| To Chinese | Translates into Chinese |
| Polish | Turns loose thoughts into a clear message |
| Free | Treats what you say as an instruction to AI and inserts the answer |

The two translation modes depend on your interface language.

### In email

When you write in an email window, Smart pick, Polish, the translation modes, Free, and the modes you add all return a finished email: a greeting, the text in paragraphs, a closing line, and your signature. EVERYAI is told to use only what you said and add no new facts. Translation modes translate the greeting and closing too.

Set the signature in **Settings > Knob positions > Write Email**. If you leave it empty, EVERYAI uses the full name of your Mac user account. Read the email before you send it.

## 6. Change text you already have

Select some text first, then:

- **Click once with five fingers, without speaking:** the current mode processes the selection and replaces it.
- **Press, hold, and say what you want,** such as "make it shorter" or "turn it into Japanese": EVERYAI edits the selection that way.

## 7. Two keyboard shortcuts

| Shortcut | What it does |
|---|---|
| Hold Right ⌘ and talk | Dictation. Types what you say without rewriting it |
| Right ⌘ + ↑ or ↓ | Goes back and forth between the versions in this text field, including your original. Pressing Return clears them |

You can switch dictation to Right ⌥ or turn it off in **Settings > Trigger & speech**.

## 8. Choose a tier

| Tier | How it works | Cost |
|---|---|---|
| Basic | macOS speech recognition, then a text model | Speech recognition is free |
| Pro | Cloud speech recognition, then a text model | More accurate, billed by duration |
| Ultra | A voice model listens to the recording directly | Best quality, most expensive |

Open **AI Technology Plan and Model Selection**, the row below your account in **Settings**. Choose the default tier there, and the model for each step. Each mode can also use its own tier in **Settings > Knob positions**. If a tier isn't available, EVERYAI uses the next lower one.

## 9. Make it yours

- **Modes:** in **Settings > Knob positions**, drag to reorder, switch modes on or off, or click **Add function** to write your own. The dial holds up to 5.
- **Translation tone:** automatic, more formal, neutral, or friendlier.
- **Names and special terms:** add them in **Settings > My vocabulary**, one per line, so they are recognized correctly.
- **Full-screen interface mode:** in **Settings**, below **My vocabulary**. When it is on, rotating splits the whole screen into vertical strips, one per mode. It is off by default.
- **Dial sensitivity and spoken language:** in **Settings > Trigger & speech**.
- **Recent results:** click the EVERYAI icon in the menu bar, then click a result to copy it.

Problems or questions? See the [FAQ](FAQ.md).
