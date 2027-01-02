[English](../README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [Español](README.es.md) | [Português](README.pt.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Italiano](README.it.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [العربية](README.ar.md)
# EVERYAI

**حوّل كل مربع نص إلى محادثة مع الذكاء الاصطناعي.**

يتيح لك EVERYAI التحدث مع الذكاء الاصطناعي من أي حقل نصي على جهاز Mac أو Windows. حرّك خمسة أصابع على لوحة التتبع لاختيار الوضع، ثم اضغط مع الاستمرار للتحدث، وارفع إصبعك، وتُكتب النتيجة مباشرةً في المربع الذي كنت تكتب فيه.

<!-- quick-start:start -->
## البدء السريع

**تنزيل** (أحدث إصدار):

🛍️ **احصل على EVERYAI لأجهزة Mac من [متجر gitmefive](https://store.creaduck.com/app/?id=com.creaduck.everyai)** (مجانًا). يمكنك أيضًا تنزيله من GitHub هنا:

- 🍎 **Mac (0.4.4):** [EVERYAI-mac-arm64.dmg](https://github.com/bransoninbrazil/everyai/releases/latest/download/EVERYAI-mac-arm64.dmg)، 1,763,862 بايت، SHA-256 `cd9d788e1387b1696256ac3409855cf181fc3086938faef737765739841db3a2`
- 🪟 **Windows (0.1.0، إصدار أقدم):** [EVERYAI-windows-x64.zip](https://github.com/bransoninbrazil/everyai/releases/download/v0.1.0/EVERYAI-windows-x64.zip)

**التكلفة:** التطبيق مجاني. يُحتسب استخدام الذكاء الاصطناعي لدى الخدمة التي تختارها: برصيد CreaDuck أو من حسابك لدى مزوّد آخر. التعرف على الكلام في فئة Basic مجاني.

**متطلبات النظام**

- **Mac:** شريحة Apple silicon (سلسلة M)، نظام macOS 14 أو أحدث.
- **Windows:** نظام Windows 10 / 11، 64 بت، مع لوحة تتبع Precision Touchpad.

**3 خطوات للبدء**

1. **نزّل** المثبّت المناسب لنظامك باستخدام الروابط أعلاه.
2. **ثبّته وافتحه لأول مرة.** على Mac: افتح ملف `.dmg` واسحب EVERYAI إلى *Applications*. إذا أظهر macOS أنه لا يمكنه التحقق من المطوّر، فاضغط مع الاستمرار على Control (أو انقر بزر الفأرة الأيمن) على EVERYAI في Applications واختر **Open**، أو انتقل إلى *System Settings › Privacy & Security* وانقر على **Open Anyway**. عند فتحه لأول مرة، اقرأ المستندات القانونية ووافق عليها، ثم امنح أذونات *Accessibility* و*Microphone* و*Speech Recognition*. على Windows: فك ضغط الملف وشغّل `EVERYAI.exe`. إذا ظهر SmartScreen، فانقر على **More info → Run anyway**.
3. **سجّل الدخول وابدأ الاستخدام.** افتح إعدادات EVERYAI وانقر في الأعلى على **تسجيل الدخول إلى CreaDuck بنقرة واحدة** (حساب واحد لجميع النماذج، دون نسخ أي مفاتيح). يمكنك أيضًا اختيار *Other providers* ولصق مفتاح API الخاص بك. ثم ضع خمسة أصابع على لوحة التتبع وحرّكها لاختيار الوضع، واضغط مع الاستمرار للتحدث، ثم ارفع إصبعك: تُكتب النتيجة في الحقل النصي.

**شاهد واقرأ المزيد:** فيديو العرض التوضيحي: [English](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-en.mp4) (0.4.4) · [中文](https://github.com/bransoninbrazil/everyai/releases/download/v0.4.4/EVERYAI-demo-zh.mp4) (0.4.4) — دليل التثبيت (PDF): [English](install/install-guide-en.pdf) · [简体中文](install/install-guide-zh-Hans.pdf) · [Português](install/guia-de-instalacao-pt.pdf)

<!-- quick-start:end -->

## الميزات

- **قرص بخمسة أصابع** لاختيار الوضع. أعد ترتيب الأوضاع بالسحب، أو أضف أوضاعك الخاصة، أو أخفِ ما لا تستخدمه (حتى 5 على القرص).
- **اضغط مع الاستمرار للتحدث، وارفع إصبعك للكتابة** في الحقل النصي الحالي.
- **النص المحدد:** انقر مرة واحدة لمعالجته فورًا، أو انطق تعليمات لتغييره (مثل «اجعله باليابانية»).
- **اقتراح تلقائي حسب النافذة:** في تطبيقات المحادثة يترجم إلى لغة الطرف الآخر؛ وفي محادثات الذكاء الاصطناعي يحسّن طلبك؛ وفي شريط العنوان يكتب عنوان URL؛ وفي البريد الإلكتروني يرتّب التنسيق.
- **تنسيق البريد الإلكتروني (Mac):** في نافذة البريد، تُخرج أوضاع «اختيار ذكي» و«صقل» والترجمة و«حر» وأوضاعك الخاصة رسالة كاملة: تحية وفقرات وعبارة ختام وتوقيع. اضبط التوقيع من الإعدادات › مواضع القرص الدوار › كتابة بريد إلكتروني.
- **وضع واجهة ملء الشاشة (Mac):** نمط اختياري يقسم الشاشة كلها إلى أشرطة عمودية. متوقف افتراضيًا، ويمكن تشغيله من الإعدادات أسفل «قاموسي».
- **نبرة الترجمة تتبع السياق** تلقائيًا.
- **سجل الإصدارات:** تنقّل ذهابًا وإيابًا بين إصدارات الذكاء الاصطناعي باستخدام Right ⌘ / Right Ctrl + ↑ ↓.
- **إملاء خالص:** اضغط مع الاستمرار على Right ⌘ (Mac) / Right Ctrl (Windows) لكتابة ما تقوله بالضبط، دون تدخل الذكاء الاصطناعي.
- **11 لغة للواجهة.**

## فيديو العرض التوضيحي

يمكن تنزيل فيديوهات العرض التوضيحي من صفحة **Releases** في هذا المستودع: النسخة الإنجليزية (`EVERYAI-demo-en.mp4`) والنسخة الصينية (`EVERYAI-demo-zh.mp4`).

## التنزيل

نزّل أحدث مثبّت من صفحة **Releases** في هذا المستودع: ملف `.dmg` لنظام Mac (Apple silicon، macOS 14+) وملف `.zip` لنظام Windows (10/11، 64 بت).

## التثبيت

- **Mac:** افتح ملف `.dmg` واسحب EVERYAI إلى *Applications*. في المرة الأولى، افتح *System Settings › Privacy & Security* وانقر على **Open Anyway**. امنح أذونات *Accessibility* و*Microphone* و*Speech Recognition*.
- **Windows:** فك ضغط الملف وشغّل `EVERYAI.exe`. إذا ظهر SmartScreen، فانقر على **More info → Run anyway**. يلزم وجود لوحة تتبع Precision Touchpad.
- دليل التثبيت (PDF): [Installation guide (English)](install/install-guide-en.pdf)

## خدمة الذكاء الاصطناعي

- **Mac 0.4.4:** سجّل الدخول بحساب CreaDuck من أعلى الإعدادات. ثلاث فئات: *Basic* (تعرّف على الكلام على الجهاز + نموذج نصي)، و*Pro* (تعرّف على الكلام عبر السحابة + نموذج نصي)، و*Ultra* (نموذج صوتي يستمع مباشرةً). أو اختر *Other providers* (DeepSeek، OpenRouter، Zhipu، خادم محلي، …) والصق مفتاحك الخاص. اختر الفئة ونموذج كل خطوة من الإعدادات › *خطة تقنية الذكاء الاصطناعي واختيار النماذج*. ولتغيير الحساب انقر على *تسجيل الدخول بحساب آخر*.
- **Windows 0.1.0:** أحضر مفاتيحك الخاصة: DeepSeek (مطلوب)، SiliconFlow (موصى به، لتعرّف الكلام)، OpenRouter (اختياري).

لا يتضمن هذا المستودع أي مفتاح.

## البناء من المصدر

- **Mac:** ثبّت أدوات سطر أوامر Xcode، ثم شغّل `cd mac && ./install.sh` (يبني ويثبّت في /Applications) أو `cd mac && ./make_dmg.sh` (يبني ملف `.dmg` في `mac/dist/`).
- **Windows:** ثبّت .NET 10 SDK، ثم شغّل `windows/build.sh` (على Mac/Linux، ترجمة متقاطعة) أو `dotnet publish -c Release` على Windows.

## الخصوصية

تُخزَّن مفاتيحك على جهازك فقط. في فئة Basic يُتعرَّف على الكلام على جهاز Mac الخاص بك؛ وفي Pro وUltra يُرسَل التسجيل إلى خدمة الذكاء الاصطناعي التي اخترتها. لا يُرسَل سوى النص (أو التسجيل) المطلوب معالجته. التفاصيل الكاملة في سياسة الخصوصية المعروضة داخل التطبيق (`mac/legal/privacy.html`).

## القيود المعروفة

- يقرأ إصدار Mac لوحة التتبع عبر إطار العمل الخاص *MultitouchSupport* من Apple (يُحمَّل باستخدام `dlopen`). وهو ليس واجهة برمجية عامة، لذا لا يمكن نشره على Mac App Store وقد يتعطل بعد تحديث النظام.
- التطبيقات غير موقّعة أو موثّقة من Apple أو Microsoft، لذا سيحذّرك النظام عند فتحها لأول مرة.

## الترخيص

بدءًا من Mac 0.4.2، يُرخَّص EVERYAI بموجب **GNU Affero General Public License v3.0 (AGPL-3.0)**، مع شروط إسناد إضافية وفقًا للقسم 7. راجع [LICENSE](../LICENSE) و[NOTICE](../NOTICE) و[THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

تظل الإصدارات الصادرة سابقًا (v0.1.0، بما في ذلك إصدار Windows) متاحة بموجب ترخيص MIT الذي نُشرت به.

للتواصل: business@creaduck.com
