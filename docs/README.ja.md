[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**あらゆるテキストボックスを、AIとの対話に変える。**

EVERYAI は、MacやWindows PCのあらゆる入力欄からAIと対話できるアプリです。トラックパッド上で5本指を回してモードを選び、押しながら話し、離すと、結果がそのまま入力中の欄に書き込まれます。

<!-- quick-start:start -->
## クイックスタート

**ダウンロード**（最新版）：

- 🍎 **Mac：** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows：** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**動作環境**

- **Mac：** Appleシリコン（Mシリーズ）、macOS 14以降。
- **Windows：** Windows 10 / 11、64ビット、高精度タッチパッドが必要。

**3ステップで使い始める**

1. 上のリンクから、お使いのシステム用のインストーラーを**ダウンロード**します。
2. **インストールして初回起動します。** Mac：「.dmg」を開き、EVERYAI を「アプリケーション」にドラッグします。開発元を確認できないと表示されたら、「アプリケーション」で EVERYAI を Control キーを押しながらクリック（右クリック）して「開く」を選ぶか、「システム設定 › プライバシーとセキュリティ」で「このまま開く」をクリックします。その後「アクセシビリティ」「マイク」「音声認識」の権限を許可します。Windows：解凍して `EVERYAI.exe` を実行します。SmartScreen が表示されたら「詳細情報 → 実行」をクリックします。
3. **自分のAPIキーを入力して使います。** EVERYAI の設定 › AIサービスを開き、DeepSeek のAPIキーを貼り付けて「保存」をクリックします。あとはトラックパッドに5本指を置いて回してモードを選び、押しながら話して離すと、結果が入力欄に書き込まれます。

**デモと説明：** デモ動画：[英語版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [中国語版](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — インストールガイド（PDF）：[英語](../docs/install/install-guide-en.pdf) · [簡体字中国語](../docs/install/install-guide-zh-Hans.pdf) · [ポルトガル語](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## 機能

- **5本指ダイヤル**でモードを選択：スマート提案、カスタム3種、自由。
- **押している間だけ話し、離すと書き戻し**：現在の入力欄に入力されます。
- **選択したテキスト**：クリックするとすぐ処理、または指示を話して変更（例：「日本語にして」）。
- **ウィンドウに応じた自動提案**：チャットでは相手の言語に翻訳、AIチャットではプロンプトを最適化、アドレスバーではURLを入力、メールでは書式を整えます。
- **翻訳のトーン**は場面に合わせて自動で変わります。
- **バージョン履歴**：右⌘ / 右Ctrl + ↑ ↓ でAIが出した版を行き来できます。
- **純粋なディクテーション**：右⌘（Mac）/ 右Ctrl（Windows）を押している間、話した内容をそのまま入力します（AIは使いません）。
- **11の表示言語**に対応。

## デモ動画

デモ動画は、このリポジトリの **Releases** ページからダウンロードできます。英語版（`EVERYAI-demo-en.mp4`）と中国語版（`EVERYAI-demo-zh.mp4`）があります。

## ダウンロード

最新のインストーラーは、このリポジトリの **Releases** ページからダウンロードしてください。Mac用は `.dmg`（Appleシリコン、macOS 14以降）、Windows用は `.zip`（Windows 10/11、64ビット）です。

## インストール

- **Mac：** `.dmg` を開き、EVERYAI を「アプリケーション」にドラッグします。初回は「システム設定 › プライバシーとセキュリティ」で「このまま開く」をクリックし、「アクセシビリティ」「マイク」「音声認識」の権限を許可してください。
- **Windows：** 解凍して `EVERYAI.exe` を実行します。SmartScreen が表示されたら「詳細情報 → 実行」をクリックしてください。高精度タッチパッドが必要です。
- インストールガイド（PDF）：[インストールガイド（英語）](../docs/install/install-guide-en.pdf)

## 必要なAPIキー

- **DeepSeek**（必須）：テキストの処理に使用します。
- **SiliconFlow**（Windowsで推奨）：音声認識に使用します。
- **OpenRouter**（任意）：無料モデル。失敗時は自動的に DeepSeek に切り替わります。

このリポジトリにはキーは含まれていません。ご自身のキーをご用意ください。

## ソースからビルド

- **Mac：** Xcode コマンドラインツールをインストールし、`mac/install.sh`（ビルドして /Applications にインストール）または `mac/make_dmg.sh`（`.dmg` を作成）を実行します。
- **Windows：** .NET 10 SDK をインストールし、`windows/build.sh`（Mac/Linux でクロスコンパイル）を実行するか、Windows 上で `dotnet publish -c Release` を実行します。

## プライバシー

キーはお使いのマシンにのみ保存されます。音声はお使いのマシン、または選択したサービスで認識されます。処理対象のテキストだけが、選択したAIサービスに送信されます。

## 既知の制限

- Mac版は、Appleのプライベートフレームワーク *MultitouchSupport*（`dlopen` で読み込み）を使ってトラックパッドを読み取ります。公開APIではないため Mac App Store には出せず、システムアップデート後に動かなくなる可能性があります。
- アプリはAppleやMicrosoftによる署名・公証を受けていないため、初回起動時にシステムの警告が表示されます。

## ライセンス

MIT。[LICENSE](../LICENSE) と [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md) をご覧ください。
