[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Trasforma ogni campo di testo in una conversazione con l'IA.**

EVERYAI ti permette di parlare con l'IA da qualsiasi campo di testo sul tuo Mac o PC Windows. Ruota cinque dita sul trackpad per scegliere una modalità, tieni premuto per parlare, rilascia e il risultato viene scritto direttamente nel campo in cui stavi scrivendo.

## Funzionalità

- **Rotella a cinque dita** per scegliere la modalità: Scelta intelligente, 3 modalità personalizzate o Libera.
- **Tieni premuto per parlare, rilascia per scrivere** nel campo di testo attivo.
- **Testo selezionato:** un clic lo elabora subito, oppure pronuncia un'istruzione per modificarlo (ad es. «trasformalo in giapponese»).
- **Consiglio automatico in base alla finestra:** nelle chat traduce nella lingua dell'interlocutore; nelle chat con IA ottimizza il prompt; nella barra degli indirizzi digita l'URL; nelle e-mail sistema il formato.
- **Il tono della traduzione si adatta** automaticamente alla situazione.
- **Cronologia delle versioni:** passa da una versione dell'IA all'altra con ⌘ destro / Ctrl destro + ↑ ↓.
- **Dettatura pura:** tieni premuto ⌘ destro (Mac) / Ctrl destro (Windows) per scrivere esattamente ciò che dici, senza IA.
- **11 lingue dell'interfaccia.**

## Video dimostrativo

I video dimostrativi si possono scaricare dalla pagina **Releases** di questo repository: versione inglese (`EVERYAI-demo-en.mp4`) e versione cinese (`EVERYAI-demo-zh.mp4`).

## Download

Scarica l'ultimo installer dalla pagina **Releases** di questo repository: un `.dmg` per Mac (Apple silicon, macOS 14+) e un `.zip` per Windows (10/11, 64 bit).

## Installazione

- **Mac:** apri il `.dmg` e trascina EVERYAI in *Applicazioni*. La prima volta vai in *Impostazioni di Sistema › Privacy e sicurezza* e fai clic su **Apri comunque**. Concedi i permessi di *Accessibilità*, *Microfono* e *Riconoscimento vocale*.
- **Windows:** decomprimi ed esegui `EVERYAI.exe`. Se compare SmartScreen, fai clic su **Ulteriori informazioni → Esegui comunque**. È richiesto un touchpad di precisione.
- Guida all'installazione illustrata (PDF): [Installation guide (inglese)](../docs/install/install-guide-en.pdf)

## Chiavi API necessarie

- **DeepSeek** (obbligatoria): elabora il tuo testo.
- **SiliconFlow** (consigliata su Windows): riconoscimento vocale.
- **OpenRouter** (facoltativa): modelli gratuiti, con ripiego automatico su DeepSeek.

Questo repository non include alcuna chiave. Usa le tue.

## Compilare dal codice sorgente

- **Mac:** installa gli strumenti da riga di comando di Xcode, poi esegui `mac/install.sh` (compila e installa in /Applications) oppure `mac/make_dmg.sh` (crea un `.dmg`).
- **Windows:** installa l'SDK .NET 10, poi esegui `windows/build.sh` (compilazione incrociata su Mac/Linux) oppure `dotnet publish -c Release` su Windows.

## Privacy

Le tue chiavi restano solo sul tuo dispositivo. La voce viene riconosciuta sul tuo dispositivo o sul servizio che scegli. Solo il testo da elaborare viene inviato al servizio di IA che scegli.

## Limitazioni note

- La versione per Mac legge il trackpad tramite il framework privato di Apple *MultitouchSupport* (caricato con `dlopen`). Non è un'API pubblica, quindi non può essere pubblicata sul Mac App Store e potrebbe smettere di funzionare dopo un aggiornamento di sistema.
- Le app non sono firmate né notarizzate da Apple o Microsoft, quindi il sistema mostrerà un avviso alla prima apertura.

## Licenza

MIT. Vedi [LICENSE](../LICENSE) e [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
