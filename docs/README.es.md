[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Convierte cada cuadro de texto en una conversación con la IA.**

EVERYAI te permite hablar con la IA desde cualquier campo de texto en tu Mac o PC con Windows. Gira cinco dedos en el trackpad para elegir un modo, mantén pulsado para hablar, suelta y el resultado se escribe directamente en el cuadro donde estabas.

<!-- quick-start:start -->
## Inicio rápido

**Descarga** (última versión):

- 🍎 **Mac:** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)
- 🪟 **Windows:** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-windows-x64.zip)

**Requisitos del sistema**

- **Mac:** Apple silicon (serie M), macOS 14 o posterior.
- **Windows:** Windows 10 / 11, 64 bits, con panel táctil de precisión.

**3 pasos para empezar**

1. **Descarga** el instalador de tu sistema con los enlaces de arriba.
2. **Instálalo y ábrelo por primera vez.** Mac: abre el `.dmg` y arrastra EVERYAI a *Aplicaciones*. Si macOS dice que no puede verificar el desarrollador, haz clic con Control (clic derecho) en EVERYAI dentro de Aplicaciones y elige **Abrir**, o ve a *Ajustes del Sistema › Privacidad y seguridad* y pulsa **Abrir igualmente**. Luego concede los permisos de *Accesibilidad*, *Micrófono* y *Reconocimiento de voz*. Windows: descomprime y ejecuta `EVERYAI.exe`. Si aparece SmartScreen, pulsa **Más información → Ejecutar de todas formas**.
3. **Introduce tu propia clave de API y úsalo.** Abre Ajustes de EVERYAI › Servicio de IA, pega tu clave de API de DeepSeek y pulsa Guardar. Luego pon cinco dedos en el trackpad y gíralos para elegir un modo, mantén pulsado para hablar y suelta: el resultado se escribe en el campo de texto.

**Ver y leer más:** Vídeo de demostración: [inglés](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-en.mp4) · [chino](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-demo-zh.mp4) — Guía de instalación (PDF): [inglés](../docs/install/install-guide-en.pdf) · [chino simplificado](../docs/install/install-guide-zh-Hans.pdf) · [portugués](../docs/install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Funciones

- **Dial de cinco dedos** para elegir modo: Recomendación inteligente, 3 modos personalizados o Libre.
- **Mantén pulsado para hablar y suelta para escribir** en el campo de texto actual.
- **Texto seleccionado:** un clic lo procesa al instante, o di una instrucción para modificarlo (p. ej., «pásalo a japonés»).
- **Recomendación automática según la ventana:** en el chat traduce al idioma de la otra persona; en un chat de IA optimiza tu prompt; en la barra de direcciones escribe la URL; en el correo ordena el formato.
- **El tono de la traducción se adapta** automáticamente al contexto.
- **Historial de versiones:** alterna entre las versiones de la IA con ⌘ derecha / Ctrl derecho + ↑ ↓.
- **Dictado puro:** mantén ⌘ derecha (Mac) / Ctrl derecho (Windows) para escribir exactamente lo que dices, sin IA.
- **11 idiomas de interfaz.**

## Vídeo de demostración

Los vídeos de demostración se pueden descargar desde la página **Releases** de este repositorio: versión en inglés (`EVERYAI-demo-en.mp4`) y versión en chino (`EVERYAI-demo-zh.mp4`).

## Descarga

Descarga el instalador más reciente desde la página **Releases** de este repositorio: un `.dmg` para Mac (Apple silicon, macOS 14+) y un `.zip` para Windows (10/11, 64 bits).

## Instalación

- **Mac:** abre el `.dmg` y arrastra EVERYAI a *Aplicaciones*. La primera vez, ve a *Ajustes del Sistema › Privacidad y seguridad* y pulsa **Abrir igualmente**. Concede los permisos de *Accesibilidad*, *Micrófono* y *Reconocimiento de voz*.
- **Windows:** descomprime y ejecuta `EVERYAI.exe`. Si aparece SmartScreen, pulsa **Más información → Ejecutar de todas formas**. Se requiere un panel táctil de precisión.
- Guía de instalación (PDF): [Installation guide (inglés)](../docs/install/install-guide-en.pdf)

## Claves de API necesarias

- **DeepSeek** (obligatoria): procesa tu texto.
- **SiliconFlow** (recomendada en Windows): reconocimiento de voz.
- **OpenRouter** (opcional): modelos gratuitos, con recurso automático a DeepSeek.

Este repositorio no incluye ninguna clave. Usa las tuyas.

## Compilar desde el código fuente

- **Mac:** instala las herramientas de línea de comandos de Xcode y ejecuta `mac/install.sh` (compila e instala en /Applications) o `mac/make_dmg.sh` (genera un `.dmg`).
- **Windows:** instala el SDK de .NET 10 y ejecuta `windows/build.sh` (compilación cruzada en Mac/Linux) o `dotnet publish -c Release` en Windows.

## Privacidad

Tus claves solo se guardan en tu equipo. La voz se reconoce en tu equipo o en el servicio que elijas. Solo el texto a procesar se envía al servicio de IA que elijas.

## Limitaciones conocidas

- La versión de Mac lee el trackpad mediante el framework privado de Apple *MultitouchSupport* (cargado con `dlopen`). No es una API pública, por lo que no puede publicarse en la Mac App Store y podría dejar de funcionar tras una actualización del sistema.
- Las apps no están firmadas ni notarizadas por Apple ni Microsoft, así que el sistema mostrará un aviso la primera vez que las abras.

## Licencia

MIT. Consulta [LICENSE](../LICENSE) y [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
