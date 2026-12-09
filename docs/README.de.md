[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Verwandle jedes Textfeld in ein Gespräch mit der KI.**

Mit EVERYAI sprichst du aus jedem Textfeld auf deinem Mac oder Windows-PC mit der KI. Drehe fünf Finger auf dem Trackpad, um einen Modus zu wählen, halte zum Sprechen gedrückt, lass los – und das Ergebnis wird direkt in das Feld geschrieben, in dem du gerade getippt hast.

<!-- quick-start:start -->
## Schnellstart

**Download** (neueste Version):

- 🍎 **Mac:** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows:** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**Systemanforderungen**

- **Mac:** Apple Silicon (M-Serie), macOS 14 oder neuer.
- **Windows:** Windows 10 / 11, 64 Bit, mit Präzisions-Touchpad.

**In 3 Schritten loslegen**

1. **Lade** den Installer für dein System über die Links oben herunter.
2. **Installiere ihn und öffne ihn zum ersten Mal.** Mac: Öffne die `.dmg` und ziehe EVERYAI in *Programme*. Meldet macOS, dass der Entwickler nicht verifiziert werden kann, klicke in Programme mit gedrückter Control-Taste (Rechtsklick) auf EVERYAI und wähle **Öffnen**, oder gehe zu *Systemeinstellungen › Datenschutz & Sicherheit* und klicke auf **Trotzdem öffnen**. Erteile dann die Berechtigungen *Bedienungshilfen*, *Mikrofon* und *Spracherkennung*. Windows: Entpacke das Archiv und starte `EVERYAI.exe`. Erscheint SmartScreen, klicke auf **Weitere Informationen → Trotzdem ausführen**.
3. **Trage deinen eigenen API-Key ein und leg los.** Öffne EVERYAI Einstellungen › KI-Dienst, füge deinen DeepSeek-API-Key ein und klicke auf Speichern. Lege dann fünf Finger auf das Trackpad und drehe sie, um einen Modus zu wählen, halte zum Sprechen gedrückt und lass los: Das Ergebnis wird in das Textfeld geschrieben.

**Mehr ansehen und lesen:** Demo-Video: [Englisch](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [Chinesisch](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — Installationsanleitung (PDF): [Englisch](../docs/install/install-guide-en.pdf) · [Chinesisch (vereinfacht)](../docs/install/install-guide-zh-Hans.pdf) · [Portugiesisch](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Funktionen

- **Fünf-Finger-Drehrad** zur Modusauswahl: Intelligente Auswahl, 3 eigene Modi oder Frei.
- **Gedrückt halten zum Sprechen, loslassen zum Einfügen** in das aktuelle Textfeld.
- **Markierter Text:** Ein Klick verarbeitet ihn sofort, oder sprich eine Anweisung zum Ändern (z. B. „mach es auf Japanisch“).
- **Automatische Empfehlung je nach Fenster:** In Chat-Apps wird in die Sprache des Gegenübers übersetzt; in KI-Chats wird dein Prompt optimiert; in der Adressleiste wird die URL eingetippt; in E-Mails wird das Format aufgeräumt.
- **Der Ton der Übersetzung passt sich** automatisch dem Anlass an.
- **Versionsverlauf:** Wechsle mit rechter ⌘ / rechter Strg + ↑ ↓ zwischen den KI-Versionen.
- **Reines Diktat:** Halte rechte ⌘ (Mac) / rechte Strg (Windows) gedrückt, um genau das zu schreiben, was du sagst – ohne KI.
- **11 Oberflächensprachen.**

## Demo-Video

Demo-Videos können von der Seite **Releases** dieses Repositorys heruntergeladen werden: englische Version (`EVERYAI-demo-en.mp4`) und chinesische Version (`EVERYAI-demo-zh.mp4`).

## Download

Lade den neuesten Installer von der Seite **Releases** dieses Repositorys herunter: eine `.dmg` für Mac (Apple Silicon, macOS 14+) und eine `.zip` für Windows (10/11, 64 Bit).

## Installation

- **Mac:** Öffne die `.dmg` und ziehe EVERYAI in *Programme*. Beim ersten Start gehe zu *Systemeinstellungen › Datenschutz & Sicherheit* und klicke auf **Trotzdem öffnen**. Erteile die Berechtigungen *Bedienungshilfen*, *Mikrofon* und *Spracherkennung*.
- **Windows:** Entpacke das Archiv und starte `EVERYAI.exe`. Erscheint SmartScreen, klicke auf **Weitere Informationen → Trotzdem ausführen**. Ein Präzisions-Touchpad ist erforderlich.
- Installationsanleitung (PDF): [Installation guide (Englisch)](../docs/install/install-guide-en.pdf)

## Benötigte API-Keys

- **DeepSeek** (erforderlich): verarbeitet deinen Text.
- **SiliconFlow** (unter Windows empfohlen): Spracherkennung.
- **OpenRouter** (optional): kostenlose Modelle, mit automatischem Rückfall auf DeepSeek.

Dieses Repository enthält keine Keys. Bring deine eigenen mit.

## Aus dem Quellcode bauen

- **Mac:** Installiere die Xcode-Befehlszeilentools und führe `mac/install.sh` (baut und installiert nach /Applications) oder `mac/make_dmg.sh` (erzeugt eine `.dmg`) aus.
- **Windows:** Installiere das .NET-10-SDK und führe `windows/build.sh` (Cross-Kompilierung unter Mac/Linux) oder unter Windows `dotnet publish -c Release` aus.

## Datenschutz

Deine Keys werden nur auf deinem Gerät gespeichert. Sprache wird auf deinem Gerät oder beim von dir gewählten Dienst erkannt. Nur der zu verarbeitende Text wird an den von dir gewählten KI-Dienst gesendet.

## Bekannte Einschränkungen

- Die Mac-Version liest das Trackpad über Apples privates Framework *MultitouchSupport* (per `dlopen` geladen). Das ist keine öffentliche API, daher ist keine Veröffentlichung im Mac App Store möglich, und nach einem Systemupdate kann die Funktion ausfallen.
- Die Apps sind weder von Apple noch von Microsoft signiert oder notarisiert, daher warnt das System beim ersten Öffnen.

## Lizenz

MIT. Siehe [LICENSE](../LICENSE) und [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
