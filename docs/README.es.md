[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)

# EVERYAI

**Convierte cada cuadro de texto en una conversación con la IA.**

EVERYAI te permite hablar con la IA desde cualquier campo de texto en tu Mac o PC con Windows. Gira cinco dedos en el trackpad para elegir un modo, mantén pulsado para hablar, suelta y el resultado se escribe directamente en el cuadro donde estabas.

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
- Guía de instalación ilustrada (PDF): [Installation guide (inglés)](../docs/install/install-guide-en.pdf)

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
