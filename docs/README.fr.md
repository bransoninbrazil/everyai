[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Transformez chaque zone de texte en conversation avec l'IA.**

EVERYAI vous permet de parler à l'IA depuis n'importe quel champ de texte sur votre Mac ou votre PC Windows. Tournez cinq doigts sur le trackpad pour choisir un mode, maintenez pour parler, relâchez : le résultat s'écrit directement dans la zone où vous tapiez.

<!-- quick-start:start -->
## Démarrage rapide

**Téléchargement** (dernière version) :

- 🍎 **Mac :** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows :** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**Configuration requise**

- **Mac :** Apple silicon (série M), macOS 14 ou ultérieur.
- **Windows :** Windows 10 / 11, 64 bits, avec un pavé tactile de précision.

**3 étapes pour commencer**

1. **Téléchargez** l'installateur de votre système avec les liens ci-dessus.
2. **Installez et ouvrez-le la première fois.** Mac : ouvrez le `.dmg` et glissez EVERYAI dans *Applications*. Si macOS indique qu'il ne peut pas vérifier le développeur, faites un Control-clic (clic droit) sur EVERYAI dans Applications et choisissez **Ouvrir**, ou allez dans *Réglages Système › Confidentialité et sécurité* et cliquez sur **Ouvrir quand même**. Accordez ensuite les autorisations *Accessibilité*, *Microphone* et *Reconnaissance vocale*. Windows : décompressez et lancez `EVERYAI.exe`. Si SmartScreen s'affiche, cliquez sur **Informations complémentaires → Exécuter quand même**.
3. **Saisissez votre propre clé d'API et utilisez-le.** Ouvrez Réglages EVERYAI › Service d'IA, collez votre clé d'API DeepSeek et cliquez sur Enregistrer. Puis posez cinq doigts sur le trackpad et tournez pour choisir un mode, maintenez pour parler et relâchez : le résultat s'écrit dans le champ de texte.

**Voir et lire plus :** Vidéo de démonstration : [anglais](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [chinois](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — Guide d'installation (PDF) : [anglais](../docs/install/install-guide-en.pdf) · [chinois simplifié](../docs/install/install-guide-zh-Hans.pdf) · [portugais](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Fonctionnalités

- **Molette à cinq doigts** pour choisir un mode : Recommandation intelligente, 3 modes personnalisés ou Libre.
- **Maintenez pour parler, relâchez pour écrire** dans le champ de texte actif.
- **Texte sélectionné :** un clic le traite aussitôt, ou dictez une consigne pour le modifier (par ex. « mets-le en japonais »).
- **Recommandation automatique selon la fenêtre :** dans une messagerie, traduit dans la langue de l'interlocuteur ; dans un chat IA, optimise votre prompt ; dans la barre d'adresse, saisit l'URL ; dans un e-mail, met en forme.
- **Le ton de la traduction s'adapte** automatiquement à la situation.
- **Historique des versions :** naviguez entre les versions de l'IA avec ⌘ droite / Ctrl droite + ↑ ↓.
- **Dictée pure :** maintenez ⌘ droite (Mac) / Ctrl droite (Windows) pour écrire exactement ce que vous dites, sans IA.
- **11 langues d'interface.**

## Vidéo de démonstration

Les vidéos de démonstration peuvent être téléchargées depuis la page **Releases** de ce dépôt : version anglaise (`EVERYAI-demo-en.mp4`) et version chinoise (`EVERYAI-demo-zh.mp4`).

## Téléchargement

Téléchargez le dernier installateur depuis la page **Releases** de ce dépôt : un `.dmg` pour Mac (Apple silicon, macOS 14+) et un `.zip` pour Windows (10/11, 64 bits).

## Installation

- **Mac :** ouvrez le `.dmg` et glissez EVERYAI dans *Applications*. À la première ouverture, allez dans *Réglages Système › Confidentialité et sécurité* et cliquez sur **Ouvrir quand même**. Accordez les autorisations *Accessibilité*, *Microphone* et *Reconnaissance vocale*.
- **Windows :** décompressez et lancez `EVERYAI.exe`. Si SmartScreen s'affiche, cliquez sur **Informations complémentaires → Exécuter quand même**. Un pavé tactile de précision est requis.
- Guide d'installation (PDF) : [Installation guide (anglais)](../docs/install/install-guide-en.pdf)

## Clés d'API nécessaires

- **DeepSeek** (obligatoire) : traite votre texte.
- **SiliconFlow** (recommandée sous Windows) : reconnaissance vocale.
- **OpenRouter** (facultative) : modèles gratuits, avec repli automatique sur DeepSeek.

Ce dépôt ne contient aucune clé. Utilisez les vôtres.

## Compiler depuis les sources

- **Mac :** installez les outils en ligne de commande de Xcode, puis lancez `mac/install.sh` (compile et installe dans /Applications) ou `mac/make_dmg.sh` (génère un `.dmg`).
- **Windows :** installez le SDK .NET 10, puis lancez `windows/build.sh` (compilation croisée sous Mac/Linux) ou `dotnet publish -c Release` sous Windows.

## Confidentialité

Vos clés restent uniquement sur votre machine. La voix est reconnue sur votre machine ou sur le service que vous choisissez. Seul le texte à traiter est envoyé au service d'IA que vous choisissez.

## Limitations connues

- La version Mac lit le trackpad via le framework privé d'Apple *MultitouchSupport* (chargé avec `dlopen`). Ce n'est pas une API publique : l'app ne peut pas être publiée sur le Mac App Store et peut cesser de fonctionner après une mise à jour du système.
- Les apps ne sont ni signées ni notarisées par Apple ou Microsoft : le système affichera un avertissement à la première ouverture.

## Licence

MIT. Voir [LICENSE](../LICENSE) et [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
