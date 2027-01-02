[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**Convierte cada campo de texto en una conversación con IA.**

EVERYAI te permite hablar con la IA desde cualquier campo de texto de tu Mac o PC con Windows. Gira cinco dedos sobre el trackpad para elegir un modo, mantén pulsado para hablar, suelta, y el resultado se escribe directamente en el campo en el que estabas escribiendo.

<!-- quick-start:start -->
## Inicio rápido

**Descarga** (última versión):

🛍️ **Consigue EVERYAI para Mac en la [tienda gitmefive](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (gratis). También puedes descargarlo aquí, desde GitHub:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg), 1,763,862 bytes, SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0, versión anterior):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**Coste:** la app es gratuita. El uso de la IA lo cobra el servicio que elijas: créditos de CreaDuck o tu propia cuenta con otro proveedor. El reconocimiento de voz del nivel Basic es gratuito.

**Requisitos del sistema**

- **Mac:** Apple silicon (serie M), macOS 14 o posterior.
- **Windows:** Windows 10 / 11, 64 bits, con un Precision Touchpad.

**3 pasos para empezar**

1. **Descarga** el instalador para tu sistema usando los enlaces de arriba.
2. **Instálalo y ábrelo por primera vez.** Mac: abre el `.dmg` y arrastra EVERYAI a *Aplicaciones*. Si macOS indica que no puede verificar al desarrollador, haz Control-clic (clic derecho) en EVERYAI dentro de Aplicaciones y elige **Abrir**, o ve a *Ajustes del Sistema › Privacidad y seguridad* y haz clic en **Abrir de todos modos**. La primera vez que se abra, lee y acepta los documentos legales y, después, concede los permisos de *Accesibilidad*, *Micrófono* y *Reconocimiento de voz*. Windows: descomprime y ejecuta `EVERYAI.exe`. Si aparece SmartScreen, haz clic en **Más información → Ejecutar de todos modos**.
3. **Inicia sesión y úsalo.** Abre Ajustes de EVERYAI y haz clic en **Iniciar sesión en CreaDuck con un clic**, en la parte superior (una sola cuenta para todos los modelos, sin claves que copiar). También puedes elegir *Otros proveedores* y pegar tu propia clave de API. Después, coloca cinco dedos sobre el trackpad y gira para elegir un modo, mantén pulsado para hablar y suelta: el resultado se escribe en el campo de texto.

**Mira y lee más:** Vídeo de demostración: [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — Guía de instalación (PDF): [English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## Funciones

- **Dial de cinco dedos** para elegir un modo. Reordena los modos arrastrándolos, añade los tuyos o oculta los que no uses (hasta 5 en el dial).
- **Mantén pulsado para hablar, suelta para escribir** en el campo de texto actual.
- **Texto seleccionado:** haz clic una vez para procesarlo al instante, o di una instrucción para cambiarlo (p. ej., «hazlo en japonés»).
- **Recomendación automática según la ventana:** en apps de chat traduce al idioma de la otra persona; en un chat de IA optimiza tu prompt; en una barra de direcciones escribe la URL; en el correo mejora el formato.
- **Formato de correo (Mac):** en una ventana de correo, Recomendación inteligente, Pulir, la traducción, Libre y tus propios modos devuelven un correo completo: saludo, párrafos, despedida y firma. Define la firma en Ajustes › Posición del dial › Escribir correo.
- **Modo de interfaz a pantalla completa (Mac):** un estilo de dial opcional que divide toda la pantalla en franjas verticales. Desactivado de forma predeterminada; actívalo en Ajustes, debajo de Mi vocabulario.
- **El tono de la traducción sigue el escenario** automáticamente.
- **Historial de versiones:** ve y vuelve entre versiones de la IA con ⌘ derecho / Ctrl derecho + ↑ ↓.
- **Dictado puro:** mantén pulsado ⌘ derecho (Mac) / Ctrl derecho (Windows) para escribir exactamente lo que dices, sin IA de por medio.
- **11 idiomas de interfaz.**

## Vídeo de demostración

Los vídeos de demostración se pueden descargar desde la página **Releases** de este repositorio: versión en inglés (`EVERYAI-demo-en.mp4`) y versión en chino (`EVERYAI-demo-zh.mp4`).

## Descarga

Descarga el instalador más reciente desde la página **Releases** de este repositorio: un `.dmg` para Mac (Apple silicon, macOS 14+) y un `.zip` para Windows (10/11, 64 bits).

## Instalación

- **Mac:** abre el `.dmg` y arrastra EVERYAI a *Aplicaciones*. La primera vez, abre *Ajustes del Sistema › Privacidad y seguridad* y haz clic en **Abrir de todos modos**. Concede los permisos de *Accesibilidad*, *Micrófono* y *Reconocimiento de voz*.
- **Windows:** descomprime y ejecuta `EVERYAI.exe`. Si aparece SmartScreen, haz clic en **Más información → Ejecutar de todos modos**. Se requiere un Precision Touchpad.
- Guía de instalación (PDF): [Guía de instalación (English)](install/install-guide-en.pdf)

## Servicio de IA

- **Mac 0.4.4:** inicia sesión con una cuenta de CreaDuck en la parte superior de Ajustes. Tres niveles: *Basic* (reconocimiento de voz en el dispositivo + modelo de texto), *Pro* (reconocimiento de voz en la nube + modelo de texto) y *Ultra* (un modelo de voz que escucha directamente). O elige *Otros proveedores* (DeepSeek, OpenRouter, Zhipu, un servidor local, …) y pega tu propia clave. Elige el nivel y el modelo de cada paso en Ajustes › *Plan de tecnología de IA y selección de modelos*. Para cambiar de cuenta, haz clic en *Iniciar sesión con otra cuenta*.
- **Windows 0.1.0:** usa tus propias claves: DeepSeek (obligatoria), SiliconFlow (recomendada, reconocimiento de voz), OpenRouter (opcional).

En este repositorio no se incluye ninguna clave.

## Compilar desde el código fuente

- **Mac:** instala las herramientas de línea de comandos de Xcode y ejecuta `cd mac && ./install.sh` (compila e instala en /Applications) o `cd mac && ./make_dmg.sh` (compila un `.dmg` en `mac/dist/`).
- **Windows:** instala el SDK de .NET 10 y ejecuta `windows/build.sh` (en Mac/Linux, compilación cruzada) o `dotnet publish -c Release` en Windows.

## Privacidad

Tus claves se guardan solo en tu máquina. En el nivel Basic la voz se reconoce en tu Mac; en Pro y Ultra la grabación se envía al servicio de IA que hayas elegido. Solo se envía el texto (o la grabación) que se va a procesar. Todos los detalles están en la política de privacidad que se muestra en la app (`mac/legal/privacy.html`).

## Limitaciones conocidas

- La versión para Mac lee el trackpad mediante el framework privado de Apple *MultitouchSupport* (cargado con `dlopen`). No es API pública, por lo que no puede estar en la Mac App Store y podría dejar de funcionar tras una actualización del sistema.
- Las apps no están firmadas ni notarizadas por Apple ni Microsoft, así que el sistema te avisará la primera vez que las abras.

## Licencia

A partir de Mac 0.4.2, EVERYAI se distribuye bajo la **GNU Affero General Public License v3.0 (AGPL-3.0)**, con términos adicionales de atribución conforme a la Sección 7. Consulta [LICENSE](../LICENSE), [NOTICE](../NOTICE) y [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

Las versiones publicadas anteriormente (v0.1.0, incluida la versión para Windows) siguen disponibles bajo la licencia MIT con la que se publicaron.

Contacto: business@creaduck.com
