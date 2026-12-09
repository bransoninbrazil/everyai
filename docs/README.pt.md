[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Transforme cada caixa de texto em uma conversa com a IA.**

O EVERYAI permite conversar com a IA a partir de qualquer campo de texto no seu Mac ou PC com Windows. Gire cinco dedos no trackpad para escolher um modo, segure para falar, solte e o resultado é escrito direto na caixa em que você estava digitando.

## Recursos

- **Dial de cinco dedos** para escolher o modo: Recomendação inteligente, 3 modos personalizados ou Livre.
- **Segure para falar, solte para escrever** no campo de texto atual.
- **Texto selecionado:** um clique processa na hora, ou diga uma instrução para alterá-lo (por exemplo, «passe para japonês»).
- **Recomendação automática conforme a janela:** em apps de chat, traduz para o idioma da outra pessoa; em chats de IA, otimiza o seu prompt; na barra de endereço, digita a URL; no e-mail, organiza o formato.
- **O tom da tradução se adapta** automaticamente ao contexto.
- **Histórico de versões:** alterne entre as versões da IA com ⌘ direito / Ctrl direito + ↑ ↓.
- **Ditado puro:** segure ⌘ direito (Mac) / Ctrl direito (Windows) para digitar exatamente o que você diz, sem IA.
- **11 idiomas de interface.**

## Vídeo de demonstração

Os vídeos de demonstração podem ser baixados na página **Releases** deste repositório: versão em inglês (`EVERYAI-demo-en.mp4`) e versão em chinês (`EVERYAI-demo-zh.mp4`).

## Download

Baixe o instalador mais recente na página **Releases** deste repositório: um `.dmg` para Mac (Apple silicon, macOS 14+) e um `.zip` para Windows (10/11, 64 bits).

## Instalação

- **Mac:** abra o `.dmg` e arraste o EVERYAI para *Aplicativos*. Na primeira vez, vá em *Ajustes do Sistema › Privacidade e Segurança* e clique em **Abrir Mesmo Assim**. Conceda as permissões de *Acessibilidade*, *Microfone* e *Reconhecimento de Fala*.
- **Windows:** descompacte e execute `EVERYAI.exe`. Se o SmartScreen aparecer, clique em **Mais informações → Executar assim mesmo**. É necessário um touchpad de precisão.
- Guia de instalação ilustrado (PDF): [Guia de instalação (português)](../docs/install/guia-de-instalacao-pt.pdf)

## Chaves de API necessárias

- **DeepSeek** (obrigatória): processa o seu texto.
- **SiliconFlow** (recomendada no Windows): reconhecimento de fala.
- **OpenRouter** (opcional): modelos gratuitos, com retorno automático ao DeepSeek.

Este repositório não inclui nenhuma chave. Use as suas.

## Compilar a partir do código-fonte

- **Mac:** instale as ferramentas de linha de comando do Xcode e execute `mac/install.sh` (compila e instala em /Applications) ou `mac/make_dmg.sh` (gera um `.dmg`).
- **Windows:** instale o SDK do .NET 10 e execute `windows/build.sh` (compilação cruzada em Mac/Linux) ou `dotnet publish -c Release` no Windows.

## Privacidade

Suas chaves ficam apenas no seu computador. A fala é reconhecida no seu computador ou no serviço que você escolher. Apenas o texto a ser processado é enviado ao serviço de IA que você escolher.

## Limitações conhecidas

- A versão para Mac lê o trackpad pelo framework privado da Apple *MultitouchSupport* (carregado com `dlopen`). Não é uma API pública, então não pode ir para a Mac App Store e pode deixar de funcionar após uma atualização do sistema.
- Os apps não são assinados nem notarizados pela Apple ou pela Microsoft, então o sistema exibirá um aviso na primeira vez que você abri-los.

## Licença

MIT. Veja [LICENSE](../LICENSE) e [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
