[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**Verwandle jedes Textfeld in ein Gespräch mit KI.**

Mit EVERYAI kannst du von jedem Textfeld auf deinem Mac oder Windows-PC aus mit KI sprechen. Drehe fünf Finger auf dem Trackpad, um einen Modus auszuwählen, halte gedrückt, um zu sprechen, lass los, und das Ergebnis wird direkt in das Feld geschrieben, in dem du gerade tippst.

<!-- quick-start:start -->
## Schnellstart

**Herunterladen** (neueste Version):

🛍️ **EVERYAI für Mac gibt es im [gitmefive Store](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (kostenlos). Du kannst es auch hier über GitHub herunterladen:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 Bytes, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, ältere Version):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**Kosten:** Die App ist kostenlos. Die KI-Nutzung rechnet der gewählte Dienst ab: über CreaDuck-Credits oder dein eigenes Konto bei einem anderen Anbieter. Die Spracherkennung im Tarif Basic ist kostenlos.

**Systemanforderungen**

- **Mac:** Apple Silicon (M-Serie), macOS 14 oder neuer.
- **Windows:** Windows 10 / 11, 64-Bit, mit einem Precision Touchpad.

**3 Schritte zum Loslegen**

1. **Lade** den Installer für dein System über die Links oben **herunter**.
2. **Installiere und öffne die App zum ersten Mal.** Mac: Öffne die `.dmg` und ziehe EVERYAI in den Ordner *Programme*. Wenn macOS meldet, dass der Entwickler nicht verifiziert werden kann, klicke mit der Control-Taste (Rechtsklick) auf EVERYAI in *Programme* und wähle **Öffnen**, oder gehe zu *Systemeinstellungen › Datenschutz & Sicherheit* und klicke auf **Trotzdem öffnen**. Beim ersten Öffnen lies und akzeptiere die rechtlichen Dokumente und erteile dann die Berechtigungen für *Bedienungshilfen*, *Mikrofon* und *Spracherkennung*. Windows: Entpacke die Datei und starte `EVERYAI.exe`. Falls SmartScreen erscheint, klicke auf **Weitere Informationen → Trotzdem ausführen**.
3. **Melde dich an und leg los.** Öffne die EVERYAI-Einstellungen und klicke ganz oben auf **Mit einem Klick bei CreaDuck anmelden** (ein Konto für alle Modelle, keine Schlüssel zum Kopieren). Du kannst auch *Andere Anbieter* wählen und deinen eigenen API-Schlüssel einfügen. Lege dann fünf Finger auf das Trackpad und drehe, um einen Modus auszuwählen, halte gedrückt, um zu sprechen, und lass los: Das Ergebnis wird in das Textfeld geschrieben.

**Ansehen und mehr lesen:** Demo-Video: [Englisch](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — Installationsanleitung (PDF): [Englisch](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Funktionen

- **Fünf-Finger-Drehregler** zur Modusauswahl. Ordne Modi per Ziehen neu an, füge eigene hinzu oder blende die aus, die du nicht nutzt (bis zu 5 auf dem Regler).
- **Gedrückt halten zum Sprechen, loslassen zum Zurückschreiben** in das aktuelle Textfeld.
- **Ausgewählter Text:** Einmal klicken, um ihn sofort zu verarbeiten, oder eine Anweisung sprechen, um ihn zu ändern (z. B. „mach es auf Japanisch“).
- **Automatische Empfehlung je nach Fenster:** In Chat-Apps übersetzt es in die Sprache des Gegenübers; in KI-Chats optimiert es deinen Prompt; in einer Adressleiste tippt es die URL ein; in E-Mails bringt es das Format in Ordnung.
- **E-Mail-Format (Mac):** In einem E-Mail-Fenster liefern Intelligente Auswahl, Polieren, Übersetzung, Frei und deine eigenen Modi eine fertige E-Mail: Anrede, Absätze, Grußformel und Signatur. Die Signatur legst du unter Einstellungen › Drehknopf-Modi › E-Mail schreiben fest.
- **Vollbild-Oberflächenmodus (Mac):** ein optionaler Stil, der den ganzen Bildschirm in senkrechte Streifen teilt. Standardmäßig aus; einschalten in den Einstellungen unter Meine Wörterbücher.
- **Der Übersetzungston folgt automatisch dem Szenario.**
- **Versionsverlauf:** Wechsle mit Right ⌘ / Right Ctrl + ↑ ↓ zwischen KI-Versionen hin und her.
- **Reines Diktieren:** Halte Right ⌘ (Mac) / Right Ctrl (Windows) gedrückt, um genau das zu tippen, was du sagst – ohne KI.
- **11 Oberflächensprachen.**

## Demo-Video

Demo-Videos können von der Seite **Releases** dieses Repositorys heruntergeladen werden: englische Version (`EVERYAI-demo-en.mp4`) und chinesische Version (`EVERYAI-demo-zh.mp4`).

## Download

Lade den neuesten Installer von der Seite **Releases** dieses Repositorys herunter: eine `.dmg` für Mac (Apple Silicon, macOS 14+) und eine `.zip` für Windows (10/11, 64-Bit).

## Installation

- **Mac:** Öffne die `.dmg` und ziehe EVERYAI in den Ordner *Programme*. Öffne beim ersten Mal *Systemeinstellungen › Datenschutz & Sicherheit* und klicke auf **Trotzdem öffnen**. Erteile die Berechtigungen für *Bedienungshilfen*, *Mikrofon* und *Spracherkennung*.
- **Windows:** Entpacke die Datei und starte `EVERYAI.exe`. Falls SmartScreen erscheint, klicke auf **Weitere Informationen → Trotzdem ausführen**. Ein Precision Touchpad ist erforderlich.
- Installationsanleitung (PDF): [Installationsanleitung (Englisch)](install/install-guide-en.pdf)

## KI-Dienst

- **Mac 0.4.4:** Melde dich ganz oben in den Einstellungen mit einem CreaDuck-Konto an. Drei Tarife: *Basic* (Spracherkennung auf dem Gerät + Textmodell), *Pro* (Cloud-Spracherkennung + Textmodell) und *Ultra* (ein Sprachmodell, das direkt zuhört). Oder wähle *Andere Anbieter* (DeepSeek, OpenRouter, Zhipu, ein lokaler Server, …) und füge deinen eigenen Schlüssel ein. Tarif und Modell für jeden Schritt wählst du unter Einstellungen › *KI-Technologieplan und Modellauswahl*. Zum Kontowechsel klicke auf *Mit einem anderen Konto anmelden*.
- **Windows 0.1.0:** Bring deine eigenen Schlüssel mit: DeepSeek (erforderlich), SiliconFlow (empfohlen, Spracherkennung), OpenRouter (optional).

In diesem Repository ist kein Schlüssel enthalten.

## Aus dem Quellcode erstellen

- **Mac:** Installiere die Xcode-Kommandozeilenwerkzeuge und führe dann `cd mac && ./install.sh` aus (erstellt und installiert nach /Applications) oder `cd mac && ./make_dmg.sh` (erstellt eine `.dmg` in `mac/dist/`).
- **Windows:** Installiere das .NET 10 SDK und führe dann `windows/build.sh` aus (auf Mac/Linux, Cross-Kompilierung) oder `dotnet publish -c Release` unter Windows.

## Datenschutz

Deine Schlüssel werden nur auf deinem Gerät gespeichert. Im Tarif Basic wird Sprache auf deinem Mac erkannt; in Pro und Ultra wird die Aufnahme an den von dir gewählten KI-Dienst gesendet. Es wird nur der zu verarbeitende Text (oder die Aufnahme) gesendet. Alle Details stehen in der Datenschutzerklärung, die in der App angezeigt wird (`mac/legal/privacy.html`).

## Bekannte Einschränkungen

- Die Mac-Version liest das Trackpad über Apples privates *MultitouchSupport*-Framework (geladen mit `dlopen`). Es handelt sich nicht um eine öffentliche API, daher kann die App nicht im Mac App Store angeboten werden und könnte nach einem Systemupdate nicht mehr funktionieren.
- Die Apps sind nicht von Apple oder Microsoft signiert oder notarisiert, daher warnt dich das System beim ersten Öffnen.

## Lizenz

Ab Mac 0.4.2 steht EVERYAI unter der **GNU Affero General Public License v3.0 (AGPL-3.0)** mit zusätzlichen Namensnennungsbedingungen gemäß Abschnitt 7. Siehe [LICENSE](../LICENSE), [NOTICE](../NOTICE) und [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

Früher veröffentlichte Versionen (v0.1.0, einschließlich der Windows-Version) bleiben unter der MIT-Lizenz verfügbar, unter der sie veröffentlicht wurden.

Kontakt: business@creaduck.com
