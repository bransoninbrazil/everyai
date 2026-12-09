// 多语言：界面文字以简体中文为键，翻译在 l10n.json（和 Mac 版同一种格式）；{0} {1} 是占位符
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Text;
using System.Text.Json;

namespace EveryAI
{
    internal static class L10n
    {
        public static readonly (string code, string name)[] Languages = {
            ("zh-Hans", "简体中文"), ("zh-Hant", "繁體中文"), ("en", "English"), ("es", "Español"),
            ("pt", "Português"), ("fr", "Français"), ("de", "Deutsch"), ("it", "Italiano"),
            ("ja", "日本語"), ("ko", "한국어"), ("ar", "العربية") };

        public static readonly Dictionary<string, string> SpeechLocale = new Dictionary<string, string> {
            ["zh-Hans"] = "zh-CN", ["zh-Hant"] = "zh-TW", ["en"] = "en-US", ["es"] = "es-ES", ["pt"] = "pt-BR",
            ["fr"] = "fr-FR", ["de"] = "de-DE", ["it"] = "it-IT", ["ja"] = "ja-JP", ["ko"] = "ko-KR", ["ar"] = "ar-SA" };

        /// 识别语言 → 提示词里用的语言名（给 AI 看，用中文）
        public static string NativeName(string loc)
        {
            var l = (loc ?? "").ToLowerInvariant();
            if (l.StartsWith("zh")) return "中文";
            var map = new Dictionary<string, string> { ["en"] = "英语", ["es"] = "西班牙语", ["pt"] = "葡萄牙语", ["fr"] = "法语", ["de"] = "德语", ["it"] = "意大利语", ["ja"] = "日语", ["ko"] = "韩语", ["ar"] = "阿拉伯语" };
            return l.Length >= 2 && map.TryGetValue(l.Substring(0, 2), out var n) ? n : "中文";
        }

        public static string SystemLanguage
        {
            get
            {
                var c = CultureInfo.CurrentUICulture.Name.ToLowerInvariant();
                if (c.StartsWith("zh")) return (c.Contains("hant") || c.Contains("-tw") || c.Contains("-hk") || c.Contains("-mo")) ? "zh-Hant" : "zh-Hans";
                var two = c.Length >= 2 ? c.Substring(0, 2) : "en";
                foreach (var l in Languages) if (l.code == two) return two;
                return "en";
            }
        }

        public static string Current => Settings.Current.UiLanguage == "system" ? SystemLanguage : Settings.Current.UiLanguage;
        public static bool IsRTL => Current == "ar";

        static readonly Dictionary<string, Dictionary<string, string>> table = Load();
        static Dictionary<string, Dictionary<string, string>> Load()
        {
            try
            {
                using var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("l10n.json");
                using var r = new StreamReader(s, Encoding.UTF8);
                return JsonSerializer.Deserialize<Dictionary<string, Dictionary<string, string>>>(r.ReadToEnd());
            }
            catch { return new Dictionary<string, Dictionary<string, string>>(); }
        }

        public static string T(string key, params object[] args)
        {
            var s = key;
            var lang = Current;
            if (lang != "zh-Hans" && table.TryGetValue(key, out var tr) && tr.TryGetValue(lang, out var v) && !string.IsNullOrEmpty(v)) s = v;
            for (int i = 0; i < args.Length; i++) s = s.Replace("{" + i + "}", Convert.ToString(args[i], CultureInfo.CurrentCulture));
            return s;
        }
    }
}
