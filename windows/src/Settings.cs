// 设置（%APPDATA%\EVERYAI\settings.json）、Key（Windows DPAPI 加密，只有本机本用户能解开）、提示词
using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace EveryAI
{
    public class Mode { public string Name { get; set; } = ""; public string Prompt { get; set; } = ""; }

    public enum Tone { Auto, Business, Normal, Friendly }
    public enum Provider { DeepSeek, OpenRouter }
    public enum SpeechEngine { SenseVoice, Windows }

    public class Settings
    {
        public List<Mode> Modes { get; set; } = Prompts.DefaultModes(L10n.SystemLanguage);
        public string BaseUrl { get; set; } = "https://api.deepseek.com";
        public string Model { get; set; } = "deepseek-flash";
        public Provider Provider { get; set; } = Provider.DeepSeek;
        public string OrModel { get; set; } = "google/gemma-4-31b-it:free";
        public SpeechEngine Speech { get; set; } = SpeechEngine.SenseVoice;
        public string SenseVoiceModel { get; set; } = "FunAudioLLM/SenseVoiceSmall";
        public string SpeechLanguage { get; set; } = L10n.SpeechLocale.GetValueOrDefault(L10n.SystemLanguage, "zh-CN");
        public string UiLanguage { get; set; } = "system";
        public bool HotkeyEnabled { get; set; } = true;     // 按住右 Ctrl 听写
        public double DegreesPerSlot { get; set; } = 5;
        public int Slot { get; set; } = 0;
        public Tone Tone { get; set; } = Tone.Auto;
        public string ManualWords { get; set; } = "";
        public bool AutoStart { get; set; } = false;

        public const int SlotCount = 5;   // 0 智能推荐 | 1-3 自定义功能 | 4 自由

        // ---------- 读写 ----------
        public static readonly string Dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "EVERYAI");
        static string FilePath => Path.Combine(Dir, "settings.json");
        static readonly JsonSerializerOptions Opt = new JsonSerializerOptions { WriteIndented = true, Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping };

        public static Settings Current { get; private set; } = Load();

        static Settings Load()
        {
            try
            {
                if (File.Exists(FilePath))
                {
                    var s = JsonSerializer.Deserialize<Settings>(File.ReadAllText(FilePath, Encoding.UTF8), Opt);
                    if (s != null && s.Modes != null && s.Modes.Count == 3) return s;
                }
            }
            catch (Exception e) { Log.W("设置读取失败：" + e.Message); }
            return new Settings();
        }

        public void Save()
        {
            try { Directory.CreateDirectory(Dir); File.WriteAllText(FilePath, JsonSerializer.Serialize(this, Opt), Encoding.UTF8); }
            catch (Exception e) { Log.W("设置保存失败：" + e.Message); }
        }

        /// 换界面语言：识别语言跟着换；档位还是旧语言默认的，也换成新语言的默认；SenseVoice 不支持的语言改用 Windows 识别
        public void ApplyUiLanguage(string code)
        {
            string old = L10n.Current;
            UiLanguage = code;
            string now = L10n.Current;
            if (old != now)
            {
                SpeechLanguage = L10n.SpeechLocale.GetValueOrDefault(now, SpeechLanguage);
                static string Sig(List<Mode> ms) => string.Join("\u0002", ms.ConvertAll(m => m.Name + "\u0001" + m.Prompt));
                if (Sig(Modes) == Sig(Prompts.DefaultModes(old))) Modes = Prompts.DefaultModes(now);
                if (!SenseVoiceSupports(SpeechLanguage)) Speech = SpeechEngine.Windows;
            }
            Save();
        }
        /// SenseVoice 支持中文、粤语、英语、日语、韩语
        public static bool SenseVoiceSupports(string loc) { var l = (loc ?? "").ToLowerInvariant(); return l.StartsWith("zh") || l.StartsWith("yue") || l.StartsWith("en") || l.StartsWith("ja") || l.StartsWith("ko"); }

        public string SlotName(int i) => i == 0 ? L10n.T("智能推荐") : i <= 3 ? Modes[i - 1].Name : L10n.T("自由");

        // ---------- Key：DPAPI 加密存文件 ----------
        static string KeyPath(string name) => Path.Combine(Dir, name + ".key");
        public static string GetKey(string name)
        {
            try
            {
                var p = KeyPath(name);
                if (!File.Exists(p)) return "";
                return Encoding.UTF8.GetString(ProtectedData.Unprotect(File.ReadAllBytes(p), null, DataProtectionScope.CurrentUser)).Trim();
            }
            catch { return ""; }
        }
        public static void SetKey(string name, string value)
        {
            Directory.CreateDirectory(Dir);
            var v = (value ?? "").Trim();
            if (v.Length == 0) { try { File.Delete(KeyPath(name)); } catch { } return; }
            File.WriteAllBytes(KeyPath(name), ProtectedData.Protect(Encoding.UTF8.GetBytes(v), null, DataProtectionScope.CurrentUser));
        }
        public static string DeepSeekKey => GetKey("deepseek");
        public static string OpenRouterKey => GetKey("openrouter");
        public static string SiliconFlowKey => GetKey("siliconflow");
        public bool CanChat => DeepSeekKey.Length > 0 || (Provider == Provider.OpenRouter && OpenRouterKey.Length > 0);

        public List<string> ManualWordList()
        {
            var l = new List<string>();
            foreach (var w in (ManualWords ?? "").Split('\n'))
            {
                var t = w.Trim();
                if (t.Length >= 2 && !l.Contains(t)) l.Add(t);
            }
            return l;
        }
    }

    /// 和 Mac 版同一套提示词（从 Mac 源码导出的 prompts.json）
    public static class Prompts
    {
        static readonly JsonObject J = LoadJson();
        static JsonObject LoadJson()
        {
            using var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("prompts.json");
            using var r = new StreamReader(s, Encoding.UTF8);
            return JsonNode.Parse(r.ReadToEnd()).AsObject();
        }
        static string S(string k) => (string)J[k];

        public static List<Mode> DefaultModes()
        {
            var l = new List<Mode>();
            foreach (var m in J["modes"].AsArray()) l.Add(new Mode { Name = (string)m["name"], Prompt = (string)m["prompt"] });
            return l;
        }
        /// 新用户按界面语言给默认的 3 个档位（提示词给 AI 看，统一用中文写）
        public static List<Mode> DefaultModes(string lang)
        {
            if (lang == "zh-Hans") return DefaultModes();
            var names = new Dictionary<string, string[]> {
                ["zh-Hant"] = new[] { "中英互譯", "譯成日文", "潤飾" }, ["en"] = new[] { "English ↔ Spanish", "To Chinese", "Polish" },
                ["es"] = new[] { "Español ↔ Inglés", "Al chino", "Pulir" }, ["pt"] = new[] { "Português ↔ Inglês", "Para chinês", "Polir" },
                ["fr"] = new[] { "Français ↔ Anglais", "Vers le chinois", "Peaufiner" }, ["de"] = new[] { "Deutsch ↔ Englisch", "Ins Chinesische", "Verfeinern" },
                ["it"] = new[] { "Italiano ↔ Inglese", "In cinese", "Rifinire" }, ["ja"] = new[] { "日本語 ↔ 英語", "中国語に翻訳", "推敲" },
                ["ko"] = new[] { "한국어 ↔ 영어", "중국어로 번역", "다듬기" }, ["ar"] = new[] { "العربية ↔ الإنجليزية", "إلى الصينية", "تحسين" } };
            var n = names.GetValueOrDefault(lang, names["en"]);
            var native = L10n.NativeName(L10n.SpeechLocale.GetValueOrDefault(lang, "en-US"));
            string p1, p2;
            if (lang == "zh-Hant") { p1 = "翻译下面的文字：如果主要是中文，就译成自然地道的英文；如果是英文或其他语言，就译成繁体中文（用台湾、香港的习惯用语）。"; p2 = Translate("日语"); }
            else if (lang == "en") { p1 = "翻译下面的文字：如果主要是英语，就译成自然地道的西班牙语；如果是其他语言，就译成英语。"; p2 = Translate("简体中文"); }
            else { p1 = $"翻译下面的文字：如果主要是{native}，就译成自然地道的英语；如果是英语或其他语言，就译成{native}。"; p2 = Translate("简体中文"); }
            return new List<Mode> { new Mode { Name = n[0], Prompt = p1 }, new Mode { Name = n[1], Prompt = p2 }, new Mode { Name = n[2], Prompt = Polish } };
        }

        public static string OutputRule => S("outputRule");
        public static string Polish => DefaultModes()[2].Prompt;
        public static string PromptOpt => S("prompt");
        public static string Url => S("url");
        public static string Email => S("email");
        public static string Edit => S("edit") + OutputRule;
        public static string Translate(string lang) => S("translate").Replace("{lang}", lang);
        public static string Free(string app, string scene) => S("free").Replace("{app}", app).Replace("{scene}", scene);

        public static string ToneText(Tone t, string scene)
        {
            string business = S("business"), normal = S("normal"), friendly = S("friendly");
            switch (t)
            {
                case Tone.Business: return business;
                case Tone.Normal: return normal;
                case Tone.Friendly: return friendly;
                default:
                    if (scene.Contains("邮件")) return "这是在写邮件，" + business;
                    if (scene.Contains("聊天")) return "这是在聊天软件里发消息，" + friendly + "简短自然，不要像书面语。";
                    return normal;
            }
        }
        public static bool IsTranslation(string name, string prompt) => name.Contains("译") || prompt.Contains("翻译") || prompt.Contains("译成");

        public static string ToneLabel(Tone t) => t switch { Tone.Business => L10n.T("更商务"), Tone.Normal => L10n.T("正常"), Tone.Friendly => L10n.T("更友善"), _ => L10n.T("跟着窗口自动") };
    }

    /// 日志：%APPDATA%\EVERYAI\EVERYAI.log
    public static class Log
    {
        static readonly object L = new object();
        public static string FilePath => Path.Combine(Settings.Dir, "EVERYAI.log");
        public static void W(string s)
        {
            try
            {
                lock (L)
                {
                    Directory.CreateDirectory(Settings.Dir);
                    var fi = new FileInfo(FilePath);
                    if (fi.Exists && fi.Length > 2_000_000) fi.Delete();
                    File.AppendAllText(FilePath, DateTime.Now.ToString("MM-dd HH:mm:ss.fff ") + s + Environment.NewLine, Encoding.UTF8);
                }
            }
            catch { }
        }
    }
}
