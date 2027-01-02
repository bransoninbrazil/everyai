# Guide for AI coding agents

EVERYAI lets people talk to AI in any text field. The Mac version (Swift, 0.4.4) is the one being developed. The Windows version (C#, .NET 10) stays at 0.1.0. For product facts, read [llms.txt](llms.txt), or [llms-full.txt](llms-full.txt) for all the documentation in one file.

## Build and test

Mac, with Apple silicon and the Xcode command line tools:

```sh
cd mac
./make_dmg.sh    # builds mac/dist/EVERYAI.dmg without touching the installed app
./tests/run.sh   # tests with a temporary home folder and a mock server; needs Node.js
```

`mac/install.sh` quits EVERYAI and replaces the copy in `/Applications`. Ask the user before you run it.

Windows, with the .NET 10 SDK: run `windows/build.sh`.

## Layout

| Path | Contents |
|---|---|
| `mac/Sources/Engine.swift` | Main flow: choose a mode, record, recognize, call AI, write back |
| `mac/Sources/Input.swift` | Five-finger dial, press, and keyboard shortcuts |
| `mac/Sources/Context.swift` | Reads the current app and text field, and writes the result |
| `mac/Sources/Speech.swift` | Recording and macOS speech recognition |
| `mac/Sources/Store.swift` | Settings, modes, and prompts |
| `mac/Sources/SettingsHome.swift` | First settings page: CreaDuck account, AI models, and links to the other pages |
| `mac/Sources/Moved.swift` | Moves settings from the old app identifier `local.everyai` to `com.creaduck.everyai` on first launch |
| `mac/Sources/Providers.swift`, `LLM.swift` | AI providers and requests |
| `mac/Resources/l10n.json` | Interface text. Keys are Simplified Chinese |
| `windows/src/` | The Windows version |

## Rules

- Never commit API keys, logs, vocabulary files, or anything a user said or typed.
- Do not send text or audio to a new service without asking the user.
- `CreaDuckKit.swift`, `CreaDuckKitUI.swift`, `Induction.swift`, `Charter.swift`, and `Adslot.swift` are shared modules copied from another project. Do not edit them here.
- New interface text needs a translation in `l10n.json` for all 10 other languages.
- Keep the attribution that [NOTICE](NOTICE) requires.
- Change the Mac version number in both `mac/charter.json` and `mac/install.sh`.
- For a new release, also update the READMEs, both tutorials, `docs/FAQ.md`, `CHANGELOG.md`, and `llms.txt`. `llms-full.txt`, `codemeta.json`, and `CITATION.cff` are generated from them.
