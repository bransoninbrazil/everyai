[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**Transformez chaque champ de texte en conversation avec l'IA.**

EVERYAI vous permet de parler à l'IA depuis n'importe quel champ de texte sur votre Mac ou votre PC Windows. Faites tourner cinq doigts sur le trackpad pour choisir un mode, maintenez enfoncé pour parler, relâchez, et le résultat est écrit directement dans le champ où vous tapiez.

<!-- quick-start:start -->
## Démarrage rapide

**Télécharger** (dernière version) :

🛍️ **Obtenez EVERYAI pour Mac sur la [boutique gitmefive](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (gratuit). Vous pouvez aussi le télécharger ici, depuis GitHub :

- 🍎 **Mac (0.4.4) :** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 octets, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, version antérieure) :** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**Coût :** l'app est gratuite. L'utilisation de l'IA est facturée par le service choisi : crédits CreaDuck ou votre propre compte chez un autre fournisseur. La reconnaissance vocale du niveau Basic est gratuite.

**Configuration requise**

- **Mac :** Apple silicon (série M), macOS 14 ou ultérieur.
- **Windows :** Windows 10 / 11, 64 bits, avec un trackpad de précision (Precision Touchpad).

**3 étapes pour commencer**

1. **Téléchargez** l'installateur correspondant à votre système à l'aide des liens ci-dessus.
2. **Installez et ouvrez-le pour la première fois.** Mac : ouvrez le `.dmg` et glissez EVERYAI dans *Applications*. Si macOS indique qu'il ne peut pas vérifier le développeur, faites un Control-clic (clic droit) sur EVERYAI dans Applications et choisissez **Ouvrir**, ou allez dans *Réglages Système › Confidentialité et sécurité* et cliquez sur **Ouvrir quand même**. À la première ouverture, lisez et acceptez les documents juridiques, puis accordez les autorisations *Accessibilité*, *Microphone* et *Reconnaissance vocale*. Windows : décompressez et exécutez `EVERYAI.exe`. Si SmartScreen apparaît, cliquez sur **Plus d'infos → Exécuter quand même**.
3. **Connectez-vous et utilisez-le.** Ouvrez Réglages EVERYAI et cliquez sur **Connexion à CreaDuck en un clic** en haut de la fenêtre (un seul compte pour tous les modèles, aucune clé à copier). Vous pouvez aussi choisir *Autres fournisseurs* et coller votre propre clé API. Posez ensuite cinq doigts sur le trackpad et faites-les tourner pour choisir un mode, maintenez enfoncé pour parler, puis relâchez : le résultat est écrit dans le champ de texte.

**Regarder et lire davantage :** Vidéo de démonstration : [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — Guide d'installation (PDF) : [English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Fonctionnalités

- **Cadran à cinq doigts** pour choisir un mode. Réorganisez les modes par glisser-déposer, ajoutez les vôtres ou masquez ceux que vous n'utilisez pas (jusqu'à 5 sur le cadran).
- **Maintenez enfoncé pour parler, relâchez pour écrire** dans le champ de texte actuel.
- **Texte sélectionné :** cliquez une fois pour le traiter instantanément, ou dictez une instruction pour le modifier (par ex. « mets-le en japonais »).
- **Recommandation automatique selon la fenêtre :** dans les applications de messagerie, il traduit dans la langue de votre interlocuteur ; dans un chat IA, il optimise votre prompt ; dans une barre d'adresse, il saisit l'URL ; dans un e-mail, il soigne la mise en forme.
- **Format e-mail (Mac) :** dans une fenêtre d'e-mail, Recommandation intelligente, Peaufiner, la traduction, Libre et vos propres modes renvoient un e-mail complet : formule d'appel, paragraphes, formule de politesse et signature. Réglez la signature dans Réglages › Positions du sélecteur › Rédiger un e-mail.
- **Mode d'interface plein écran (Mac) :** un style de cadran facultatif qui divise tout l'écran en bandes verticales. Désactivé par défaut ; activez-le dans les Réglages, sous Mon lexique.
- **Le ton de la traduction suit automatiquement le contexte.**
- **Historique des versions :** naviguez entre les versions de l'IA avec ⌘ droit / Ctrl droit + ↑ ↓.
- **Dictée pure :** maintenez ⌘ droit (Mac) / Ctrl droit (Windows) pour saisir exactement ce que vous dites, sans IA.
- **11 langues d'interface.**

## Vidéo de démonstration

Les vidéos de démonstration peuvent être téléchargées depuis la page **Releases** de ce dépôt : version anglaise (`EVERYAI-demo-en.mp4`) et version chinoise (`EVERYAI-demo-zh.mp4`).

## Téléchargement

Téléchargez le dernier installateur depuis la page **Releases** de ce dépôt : un `.dmg` pour Mac (Apple silicon, macOS 14+) et un `.zip` pour Windows (10/11, 64 bits).

## Installation

- **Mac :** ouvrez le `.dmg` et glissez EVERYAI dans *Applications*. À la première ouverture, allez dans *Réglages Système › Confidentialité et sécurité* et cliquez sur **Ouvrir quand même**. Accordez les autorisations *Accessibilité*, *Microphone* et *Reconnaissance vocale*.
- **Windows :** décompressez et exécutez `EVERYAI.exe`. Si SmartScreen apparaît, cliquez sur **Plus d'infos → Exécuter quand même**. Un trackpad de précision (Precision Touchpad) est requis.
- Guide d'installation (PDF) : [Guide d'installation (English)](install/install-guide-en.pdf)

## Service IA

- **Mac 0.4.4 :** connectez-vous avec un compte CreaDuck en haut des Réglages. Trois niveaux : *Basic* (reconnaissance vocale sur l'appareil + modèle de texte), *Pro* (reconnaissance vocale dans le cloud + modèle de texte) et *Ultra* (un modèle vocal qui écoute directement). Ou choisissez *Autres fournisseurs* (DeepSeek, OpenRouter, Zhipu, un serveur local, …) et collez votre propre clé. Choisissez le niveau et le modèle de chaque étape dans Réglages › *Plan technologique IA et sélection des modèles*. Pour changer de compte, cliquez sur *Se connecter avec un autre compte*.
- **Windows 0.1.0 :** apportez vos propres clés : DeepSeek (obligatoire), SiliconFlow (recommandé, reconnaissance vocale), OpenRouter (facultatif).

Aucune clé n'est incluse dans ce dépôt.

## Compiler depuis les sources

- **Mac :** installez les outils en ligne de commande Xcode, puis exécutez `cd mac && ./install.sh` (compile et installe dans /Applications) ou `cd mac && ./make_dmg.sh` (génère un `.dmg` dans `mac/dist/`).
- **Windows :** installez le SDK .NET 10, puis exécutez `windows/build.sh` (sur Mac/Linux, compilation croisée) ou `dotnet publish -c Release` sous Windows.

## Confidentialité

Vos clés sont stockées uniquement sur votre machine. Dans le niveau Basic, la parole est reconnue sur votre Mac ; dans Pro et Ultra, l'enregistrement est envoyé au service IA que vous avez choisi. Seul le texte (ou l'enregistrement) à traiter est envoyé. Tous les détails figurent dans la politique de confidentialité affichée dans l'application (`mac/legal/privacy.html`).

## Limitations connues

- La version Mac lit le trackpad via le framework privé d'Apple *MultitouchSupport* (chargé avec `dlopen`). Ce n'est pas une API publique : elle ne peut donc pas être sur le Mac App Store et peut cesser de fonctionner après une mise à jour du système.
- Les applications ne sont ni signées ni notariées par Apple ou Microsoft, le système vous avertira donc à la première ouverture.

## Licence

À compter de Mac 0.4.2, EVERYAI est distribué sous la **GNU Affero General Public License v3.0 (AGPL-3.0)**, avec des conditions d'attribution supplémentaires au titre de la Section 7. Voir [LICENSE](../LICENSE), [NOTICE](../NOTICE) et [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

Les versions publiées antérieurement (v0.1.0, y compris la version Windows) restent disponibles sous la licence MIT avec laquelle elles ont été publiées.

Contact : business@creaduck.com
