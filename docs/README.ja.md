[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**あらゆるテキストボックスを AI との会話に。**

EVERYAI を使えば、Mac や Windows PC のあらゆるテキストフィールドから AI と話せます。トラックパッド上で 5 本指を回してモードを選び、押し続けて話し、離すと、結果が入力中のボックスにそのまま書き戻されます。

<!-- quick-start:start -->
## クイックスタート

**ダウンロード**（最新リリース）：

🛍️ **Mac 版は [gitmefive ストア](https://store.creaduck.com/app/?id=com.creaduck.everyai)から入手できます**（無料）。GitHub から直接ダウンロードすることもできます：

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)、1,763,862 バイト、SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0、旧バージョン):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**料金：** アプリは無料です。AI の利用料は選んだサービスごとにかかります。CreaDuck ならクレジットを消費し、ほかのプロバイダーなら自分のアカウントに請求されます。Basic プランの音声認識は無料です。

**システム要件**

- **Mac:** Apple silicon（M シリーズ）、macOS 14 以降。
- **Windows:** Windows 10 / 11、64 ビット、Precision Touchpad 搭載。

**使い始めるまでの 3 ステップ**

1. 上記のリンクから、お使いのシステム用のインストーラーを**ダウンロード**します。
2. **インストールして初回起動します。** Mac：`.dmg` を開き、EVERYAI を*アプリケーション*にドラッグします。macOS が開発元を検証できないと表示した場合は、アプリケーション内の EVERYAI を Control キーを押しながらクリック（右クリック）して**開く**を選択するか、*システム設定 › プライバシーとセキュリティ*に移動して**このまま開く**をクリックします。初回起動時に法的文書を読んで同意し、*アクセシビリティ*、*マイク*、*音声認識*の権限を許可します。Windows：解凍して `EVERYAI.exe` を実行します。SmartScreen が表示された場合は、**詳細情報 → 実行**をクリックします。
3. **サインインして使います。** EVERYAI の設定を開き、一番上の**ワンクリックで CreaDuck にログイン**をクリックします（すべてのモデルを 1 つのアカウントで利用でき、キーをコピーする必要はありません）。*その他のプロバイダー*を選んで独自の API キーを貼り付けることもできます。あとはトラックパッドに 5 本指を置いて回してモードを選び、押し続けて話し、離すと、結果がテキストフィールドに書き込まれます。

**動画と詳細：** デモ動画：[English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — インストールガイド（PDF）：[English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 機能

- **5 本指ダイヤル**でモードを選択。ドラッグでモードを並べ替えたり、独自のモードを追加したり、使わないモードを非表示にしたりできます（ダイヤルには最大 5 つ）。
- **押し続けて話し、離すと書き戻し**：現在のテキストフィールドに結果が書き込まれます。
- **選択テキスト：** 1 回クリックすると即座に処理され、指示を話すと内容を変更できます（例：「日本語にして」）。
- **ウィンドウによる自動おすすめ：** チャットアプリでは相手の言語に翻訳し、AI チャットではプロンプトを最適化し、アドレスバーでは URL を入力し、メールでは書式を整えます。
- **メール形式（Mac）：** メールのウィンドウでスマート提案、推敲、翻訳、自由、自作のモードを使うと、宛名、段落、結びの言葉、署名のそろったメールになります。署名は「設定 › つまみのポジション › メールを作成」で設定します。
- **インターフェース全画面モード（Mac）：** 画面全体を縦の帯に分ける、オプションのダイヤル表示です。初期設定はオフで、設定の「マイ辞書」の下でオンにできます。
- **翻訳のトーンはシナリオに自動で追従**します。
- **バージョン履歴：** Right ⌘ / Right Ctrl + ↑ ↓ で AI のバージョンを行き来できます。
- **純粋なディクテーション：** Right ⌘（Mac）/ Right Ctrl（Windows）を押し続けると、話した内容をそのまま入力でき、AI は介在しません。
- **11 言語のインターフェース。**

## デモ動画

デモ動画はこのリポジトリの **Releases** ページからダウンロードできます：英語版（`EVERYAI-demo-en.mp4`）と中国語版（`EVERYAI-demo-zh.mp4`）。

## ダウンロード

最新のインストーラーはこのリポジトリの **Releases** ページからダウンロードできます：Mac 用の `.dmg`（Apple silicon、macOS 14 以降）と Windows 用の `.zip`（10/11、64 ビット）。

## インストール

- **Mac：** `.dmg` を開き、EVERYAI を*アプリケーション*にドラッグします。初回は*システム設定 › プライバシーとセキュリティ*を開き、**このまま開く**をクリックします。*アクセシビリティ*、*マイク*、*音声認識*の権限を許可してください。
- **Windows：** 解凍して `EVERYAI.exe` を実行します。SmartScreen が表示された場合は、**詳細情報 → 実行**をクリックします。Precision Touchpad が必要です。
- インストールガイド（PDF）：[インストールガイド（英語）](install/install-guide-en.pdf)

## AI サービス

- **Mac 0.4.4：** 設定の一番上で CreaDuck アカウントにサインインします。3 つのプランがあります：*Basic*（オンデバイス音声認識 + テキストモデル）、*Pro*（クラウド音声認識 + テキストモデル）、*Ultra*（直接聞き取る音声モデル）。または*その他のプロバイダー*（DeepSeek、OpenRouter、Zhipu、ローカルサーバーなど）を選んで独自のキーを貼り付けることもできます。プランと各ステップのモデルは「設定 › AI技術方案とモデル選択」で選びます。アカウントを変えるには「別のアカウントでログイン」をクリックします。
- **Windows 0.1.0：** 独自のキーを用意します：DeepSeek（必須）、SiliconFlow（推奨、音声認識）、OpenRouter（任意）。

このリポジトリにはキーは含まれていません。

## ソースからビルド

- **Mac：** Xcode コマンドラインツールをインストールしてから、`cd mac && ./install.sh`（ビルドして /Applications にインストール）または `cd mac && ./make_dmg.sh`（`mac/dist/` に `.dmg` をビルド）を実行します。
- **Windows：** .NET 10 SDK をインストールしてから、`windows/build.sh`（Mac/Linux 上でクロスコンパイル）または Windows 上で `dotnet publish -c Release` を実行します。

## プライバシー

キーはお使いのマシンにのみ保存されます。Basic プランでは音声が Mac 上で認識されます。Pro と Ultra では録音が選択した AI サービスに送信されます。送信されるのは処理対象のテキスト（または録音）のみです。詳細はアプリ内に表示されるプライバシーポリシー（`mac/legal/privacy.html`）に記載されています。

## 既知の制限

- Mac 版は Apple の非公開 *MultitouchSupport* フレームワーク（`dlopen` で読み込み）を通じてトラックパッドを読み取ります。公開 API ではないため、Mac App Store には掲載できず、システムアップデート後に動作しなくなる可能性があります。
- アプリは Apple や Microsoft による署名・公証を受けていないため、初回起動時にシステムから警告が表示されます。

## ライセンス

Mac 0.4.2 以降、EVERYAI は **GNU Affero General Public License v3.0 (AGPL-3.0)** の下でライセンスされ、第 7 条に基づく追加の帰属条件が付きます。[LICENSE](../LICENSE)、[NOTICE](../NOTICE)、[THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md) を参照してください。

それ以前にリリースされたバージョン（v0.1.0、Windows 版を含む）は、公開時の MIT License の下で引き続き利用可能です。

連絡先：business@creaduck.com
