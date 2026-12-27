// 多语言：界面文字以简体中文为键，翻译放在 Resources/l10n.json；{0} {1} 是占位符
import Foundation
import SwiftUI

enum L10n {
    /// 支持的界面语言（代码, 自己语言里的名字）
    static let languages: [(code: String, name: String)] = [
        ("zh-Hans", "简体中文"), ("zh-Hant", "繁體中文"), ("en", "English"), ("es", "Español"),
        ("pt", "Português"), ("fr", "Français"), ("de", "Deutsch"), ("it", "Italiano"),
        ("ja", "日本語"), ("ko", "한국어"), ("ar", "العربية"),
    ]

    /// 每种界面语言默认的识别语言
    static let speechLocale: [String: String] = [
        "zh-Hans": "zh-CN", "zh-Hant": "zh-TW", "en": "en-US", "es": "es-ES", "pt": "pt-BR",
        "fr": "fr-FR", "de": "de-DE", "it": "it-IT", "ja": "ja-JP", "ko": "ko-KR", "ar": "ar-SA",
    ]

    /// 识别语言 → 提示词里用的语言名（给 AI 看的，用中文写）
    static func nativeName(forSpeech loc: String) -> String {
        let l = loc.lowercased()
        if l.hasPrefix("zh") { return "中文" }
        let map = ["en": "英语", "es": "西班牙语", "pt": "葡萄牙语", "fr": "法语", "de": "德语", "it": "意大利语",
                   "ja": "日语", "ko": "韩语", "ar": "阿拉伯语"]
        return map[String(l.prefix(2))] ?? "中文"
    }

    /// 系统语言里第一个我们支持的
    static var systemLanguage: String {
        // 每次现读系统偏好，系统语言改了不用重启也能跟上
        CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
        CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)
        let prefs = (CFPreferencesCopyAppValue("AppleLanguages" as CFString, kCFPreferencesCurrentApplication) as? [String]) ?? Locale.preferredLanguages
        for p in prefs {
            let l = p.lowercased()
            if l.hasPrefix("zh") {
                return (l.contains("hant") || l.contains("-tw") || l.contains("-hk") || l.contains("-mo")) ? "zh-Hant" : "zh-Hans"
            }
            let two = String(l.prefix(2))
            if languages.contains(where: { $0.code == two }) { return two }
        }
        return "en"
    }

    static var current: String {
        let s = UserDefaults.standard.string(forKey: "uiLanguage") ?? "system"
        return s == "system" ? systemLanguage : s
    }
    static var isRTL: Bool { current == "ar" }
    static var direction: LayoutDirection { isRTL ? .rightToLeft : .leftToRight }

    private static let table: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "l10n", withExtension: "json")
                ?? ProcessInfo.processInfo.environment["EVERYAI_L10N"].map({ URL(fileURLWithPath: $0) }),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: [String: String]] else { return [:] }
        return obj
    }()

    static func t(_ key: String, _ args: [Any]) -> String {
        var s = key
        let lang = current
        if lang != "zh-Hans", let tr = table[key]?[lang], !tr.isEmpty { s = tr }
        for (i, a) in args.enumerated() { s = s.replacingOccurrences(of: "{\(i)}", with: "\(a)") }
        return s
    }
}

/// 界面文字：T("已写入 · {0}", label)
func T(_ key: String, _ args: Any...) -> String { L10n.t(key, args) }
