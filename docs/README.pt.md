[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**Transforme qualquer caixa de texto em uma conversa com IA.**

O EVERYAI permite que você converse com IA a partir de qualquer campo de texto no seu Mac ou PC com Windows. Gire cinco dedos no trackpad para escolher um modo, pressione e segure para falar, solte, e o resultado é escrito diretamente de volta na caixa em que você estava digitando.

<!-- quick-start:start -->
## Início rápido

**Download** (versão mais recente):

🛍️ **Baixe o EVERYAI para Mac na [loja gitmefive](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (grátis). Você também pode baixar aqui, pelo GitHub:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 bytes, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, versão mais antiga):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**Custo:** o app é gratuito. O uso de IA é cobrado pelo serviço que você escolher: créditos CreaDuck ou a sua própria conta em outro provedor. O reconhecimento de fala do nível Basic é gratuito.

**Requisitos de sistema**

- **Mac:** Apple silicon (série M), macOS 14 ou posterior.
- **Windows:** Windows 10 / 11, 64 bits, com um Precision Touchpad.

**3 passos para começar**

1. **Baixe** o instalador para o seu sistema usando os links acima.
2. **Instale e abra pela primeira vez.** Mac: abra o `.dmg` e arraste o EVERYAI para *Aplicativos*. Se o macOS disser que não consegue verificar o desenvolvedor, clique com a tecla Control (clique com o botão direito) no EVERYAI em Aplicativos e escolha **Abrir**, ou vá em *Ajustes do Sistema › Privacidade e Segurança* e clique em **Abrir Mesmo Assim**. Na primeira vez que abrir, leia e aceite os documentos legais e conceda as permissões de *Acessibilidade*, *Microfone* e *Reconhecimento de Fala*. Windows: descompacte e execute `EVERYAI.exe`. Se o SmartScreen aparecer, clique em **Mais informações → Executar mesmo assim**.
3. **Faça login e use.** Abra Ajustes do EVERYAI e clique em **Login no CreaDuck com um clique**, na parte de cima (uma conta para todos os modelos, sem chaves para copiar). Você também pode escolher *Outros provedores* e colar sua própria chave de API. Depois, coloque cinco dedos no trackpad e gire para escolher um modo, pressione e segure para falar, e solte: o resultado é escrito no campo de texto.

**Assista e leia mais:** Vídeo de demonstração: [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — Guia de instalação (PDF): [English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Recursos

- **Dial de cinco dedos** para escolher um modo. Reordene os modos arrastando, adicione os seus ou oculte os que não usa (até 5 no dial).
- **Pressione e segure para falar, solte para escrever de volta** no campo de texto atual.
- **Texto selecionado:** clique uma vez para processá-lo instantaneamente, ou fale uma instrução para alterá-lo (ex.: “deixe em japonês”).
- **Recomendação automática por janela:** em apps de chat, traduz para o idioma da outra pessoa; em chat de IA, otimiza seu prompt; em uma barra de endereços, digita a URL; em e-mail, organiza o formato.
- **Formato de e-mail (Mac):** em uma janela de e-mail, Recomendação inteligente, Polir, tradução, Livre e os seus próprios modos devolvem um e-mail completo: saudação, parágrafos, despedida e assinatura. Defina a assinatura em Ajustes › Modos do seletor › Escrever e-mail.
- **Modo de interface em ecrã inteiro (Mac):** um estilo opcional do dial que divide a tela inteira em faixas verticais. Desativado por padrão; ative nos Ajustes, abaixo de Meu glossário.
- **O tom da tradução segue o cenário** automaticamente.
- **Histórico de versões:** navegue entre versões da IA com Right ⌘ / Right Ctrl + ↑ ↓.
- **Ditado puro:** segure Right ⌘ (Mac) / Right Ctrl (Windows) para digitar exatamente o que você diz, sem IA envolvida.
- **11 idiomas de interface.**

## Vídeo de demonstração

Os vídeos de demonstração podem ser baixados na página **Releases** deste repositório: versão em inglês (`EVERYAI-demo-en.mp4`) e versão em chinês (`EVERYAI-demo-zh.mp4`).

## Download

Baixe o instalador mais recente na página **Releases** deste repositório: um `.dmg` para Mac (Apple silicon, macOS 14+) e um `.zip` para Windows (10/11, 64 bits).

## Instalação

- **Mac:** abra o `.dmg` e arraste o EVERYAI para *Aplicativos*. Na primeira vez, abra *Ajustes do Sistema › Privacidade e Segurança* e clique em **Abrir Mesmo Assim**. Conceda as permissões de *Acessibilidade*, *Microfone* e *Reconhecimento de Fala*.
- **Windows:** descompacte e execute `EVERYAI.exe`. Se o SmartScreen aparecer, clique em **Mais informações → Executar mesmo assim**. É necessário um Precision Touchpad.
- Guia de instalação (PDF): [Guia de instalação (inglês)](install/install-guide-en.pdf)

## Serviço de IA

- **Mac 0.4.4:** faça login com uma conta CreaDuck na parte de cima dos Ajustes. Três níveis: *Basic* (reconhecimento de fala no dispositivo + modelo de texto), *Pro* (reconhecimento de fala na nuvem + modelo de texto) e *Ultra* (um modelo de voz que escuta diretamente). Ou escolha *Outros provedores* (DeepSeek, OpenRouter, Zhipu, um servidor local, …) e cole sua própria chave. Escolha o nível e o modelo de cada etapa em Ajustes › *Plano de tecnologia de IA e seleção de modelos*. Para trocar de conta, clique em *Iniciar sessão com outra conta*.
- **Windows 0.1.0:** traga suas próprias chaves: DeepSeek (obrigatória), SiliconFlow (recomendada, reconhecimento de fala), OpenRouter (opcional).

Nenhuma chave está incluída neste repositório.

## Compilar a partir do código-fonte

- **Mac:** instale as ferramentas de linha de comando do Xcode e execute `cd mac && ./install.sh` (compila e instala em /Applications) ou `cd mac && ./make_dmg.sh` (gera um `.dmg` em `mac/dist/`).
- **Windows:** instale o .NET 10 SDK e execute `windows/build.sh` (no Mac/Linux, compila de forma cruzada) ou `dotnet publish -c Release` no Windows.

## Privacidade

Suas chaves são armazenadas apenas na sua máquina. No nível Basic, a fala é reconhecida no seu Mac; em Pro e Ultra, a gravação é enviada ao serviço de IA que você escolheu. Apenas o texto (ou gravação) a ser processado é enviado. Todos os detalhes estão na política de privacidade exibida no app (`mac/legal/privacy.html`).

## Limitações conhecidas

- A versão para Mac lê o trackpad por meio do framework privado da Apple *MultitouchSupport* (carregado com `dlopen`). Não é uma API pública, portanto não pode estar na Mac App Store e pode deixar de funcionar após uma atualização do sistema.
- Os apps não são assinados nem notarizados pela Apple ou pela Microsoft, então o sistema avisará na primeira vez que você abri-los.

## Licença

A partir do Mac 0.4.2, o EVERYAI é licenciado sob a **GNU Affero General Public License v3.0 (AGPL-3.0)**, com termos adicionais de atribuição conforme a Seção 7. Consulte [LICENSE](../LICENSE), [NOTICE](../NOTICE) e [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

Versões lançadas anteriormente (v0.1.0, incluindo a versão para Windows) permanecem disponíveis sob a Licença MIT com a qual foram publicadas.

Contato: business@creaduck.com
