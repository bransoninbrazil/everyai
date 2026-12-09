using static EveryAI.L10n;
// 判断当前输入框在什么场景：哪个程序、是不是浏览器地址栏、网页是什么、聊天对方说什么语言 → 智能推荐
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows.Automation;

namespace EveryAI
{
    public class SmartPick { public string Name = T("润色"); public string Prompt = Prompts.Polish; public string Reason = T("普通输入框"); }

    public class FieldContext
    {
        public string AppName = "", Exe = "";
        public IntPtr Hwnd;
        public string SelectedText = "";
        public string Url = "";
        public bool IsAddressBar;
        public string Scene = "普通输入框";
        public SmartPick Pick = new SmartPick();
    }

    internal static class ContextReader
    {
        static readonly HashSet<string> Browsers = new HashSet<string> { "chrome", "msedge", "firefox", "brave", "opera", "vivaldi", "arc", "360se", "360chrome", "qqbrowser", "sogouexplorer", "2345explorer", "quark" };
        static readonly HashSet<string> AiApps = new HashSet<string> { "claude", "chatgpt", "doubao", "deepseek", "kimi", "yuanbao", "copilot", "tongyi", "qianwen" };
        static readonly HashSet<string> MailApps = new HashSet<string> { "outlook", "olk", "hxoutlook", "foxmail", "thunderbird", "mailmaster", "alimail" };
        static readonly HashSet<string> ChatApps = new HashSet<string> { "wechat", "weixin", "whatsapp", "qq", "feishu", "lark", "dingtalk", "telegram", "slack", "teams", "ms-teams", "discord", "line", "wxwork", "zalo", "welink", "signal" };
        static readonly string[] AiHosts = { "claude.ai", "chatgpt.com", "chat.openai.com", "chat.deepseek.com", "doubao.com", "gemini.google.com", "aistudio.google.com", "grok.com", "kimi.com", "kimi.moonshot.cn", "yuanbao.tencent.com", "tongyi.aliyun.com", "qianwen", "perplexity.ai", "poe.com", "openrouter.ai", "copilot.microsoft.com" };
        static readonly string[] MailHosts = { "mail.google.com", "outlook.live.com", "outlook.office.com", "outlook.office365.com", "mail.qq.com", "exmail.qq.com", "mail.163.com", "mail.126.com", "qiye.aliyun.com", "mail.aliyun.com", "mail.yahoo.com" };
        static readonly string[] ChatHosts = { "web.whatsapp.com", "web.telegram.org", "app.slack.com", "discord.com", "messenger.com", "wx.qq.com", "teams.microsoft.com", "feishu.cn/messenger", "larksuite.com/messenger", "chat.zalo.me" };

        static bool HostIn(string url, string[] list) => url.Length > 0 && list.Any(h => url.ToLowerInvariant().Contains(h));

        /// 在 STA 线程上调用
        public static FieldContext Read(IntPtr hwnd, bool withSelection, bool withLanguage = true)
        {
            var c = new FieldContext { Hwnd = hwnd };
            try
            {
                Native.GetWindowThreadProcessId(hwnd, out uint pid);
                var p = Process.GetProcessById((int)pid);
                c.Exe = p.ProcessName.ToLowerInvariant();
                try { c.AppName = p.MainModule?.FileVersionInfo?.FileDescription; } catch { }
                if (string.IsNullOrWhiteSpace(c.AppName)) c.AppName = p.ProcessName;
            }
            catch { }

            AutomationElement focused = null, win = null;
            try { focused = AutomationElement.FocusedElement; } catch { }
            try { win = AutomationElement.FromHandle(hwnd); } catch { }

            if (Browsers.Contains(c.Exe))
            {
                // 地址栏：一个名字里带「地址」或 Address 的编辑框
                try
                {
                    if (focused != null && focused.Current.ControlType == ControlType.Edit && IsAddressName(focused.Current.Name))
                        c.IsAddressBar = true;
                    var bar = win?.FindFirst(TreeScope.Descendants, new AndCondition(
                        new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.Edit),
                        new PropertyCondition(AutomationElement.IsKeyboardFocusableProperty, true)));
                    if (bar != null && IsAddressName(bar.Current.Name) && bar.TryGetCurrentPattern(ValuePattern.Pattern, out var vp))
                        c.Url = ((ValuePattern)vp).Current.Value ?? "";
                }
                catch { }
            }
            if (withSelection) c.SelectedText = TextIO.ReadSelectionSync();
            Classify(c, win, focused, withLanguage);
            return c;
        }

        static bool IsAddressName(string n) => n != null && (n.Contains(T("地址")) || n.IndexOf("address", StringComparison.OrdinalIgnoreCase) >= 0 || n.Contains(T("搜索栏")));

        static void Classify(FieldContext c, AutomationElement win, AutomationElement focused, bool withLanguage)
        {
            string name = c.AppName;
            string host = "";
            try { if (c.Url.Length > 0) host = new Uri(c.Url.StartsWith("http") ? c.Url : "https://" + c.Url).Host; } catch { }
            string where = host.Length == 0 ? name : $"{name} · {host}";

            if (c.IsAddressBar) { c.Scene = "浏览器地址栏"; c.Pick = new SmartPick { Name = T("输入网址"), Prompt = Prompts.Url, Reason = T("{0} · 地址栏", name) }; return; }
            if (AiApps.Contains(c.Exe) || HostIn(c.Url, AiHosts)) { c.Scene = "和 AI 对话的输入框"; c.Pick = new SmartPick { Name = T("优化 Prompt"), Prompt = Prompts.PromptOpt, Reason = T("{0} · AI 对话", where) }; return; }
            if (MailApps.Contains(c.Exe) || HostIn(c.Url, MailHosts)) { c.Scene = "写邮件"; c.Pick = new SmartPick { Name = T("写成邮件"), Prompt = Prompts.Email, Reason = T("{0} · 邮件", where) }; return; }
            if (ChatApps.Contains(c.Exe) || HostIn(c.Url, ChatHosts))
            {
                c.Scene = "聊天窗口";
                string lang = withLanguage && win != null ? ChatLanguage(win, focused) : null;
                // 对方说的就是你的母语 → 润色；否则译成对方的语言
                string native = L10n.NativeName(Settings.Current.SpeechLanguage);
                if (lang == null)
                    c.Pick = new SmartPick { Name = T("润色"), Prompt = Prompts.Polish, Reason = T("{0} · 聊天", where) };
                else if (lang == native)
                    c.Pick = new SmartPick { Name = T("润色"), Prompt = Prompts.Polish, Reason = T("{0} · 对方说{1}", where, T(lang)) };
                else
                    c.Pick = new SmartPick { Name = T("译成{0}", T(lang)), Prompt = Prompts.Translate(lang), Reason = T("{0} · 对方在说{1}", where, T(lang)) };
                return;
            }
            c.Scene = "普通输入框";
            c.Pick = new SmartPick { Name = T("润色"), Prompt = Prompts.Polish, Reason = where };
        }

        /// 读窗口里的文字，猜聊天的主要语言（全在本机）
        static string ChatLanguage(AutomationElement win, AutomationElement exclude)
        {
            var texts = new List<string>();
            var sw = Stopwatch.StartNew();
            var walker = TreeWalker.ControlViewWalker;
            var stack = new Stack<AutomationElement>();
            stack.Push(win);
            int visited = 0;
            try
            {
                while (stack.Count > 0 && visited < 2000 && sw.ElapsedMilliseconds < 600)
                {
                    var n = stack.Pop(); visited++;
                    if (exclude != null && Automation.Compare(n, exclude)) continue;
                    string s = null;
                    try { s = n.Current.Name; } catch { }
                    if (!string.IsNullOrWhiteSpace(s) && s.Trim().Length >= 4) texts.Add(s.Trim());
                    var kids = new List<AutomationElement>();
                    var ch = walker.GetFirstChild(n);
                    while (ch != null && kids.Count < 300) { kids.Add(ch); ch = walker.GetNextSibling(ch); }
                    for (int i = kids.Count - 1; i >= 0; i--) stack.Push(kids[i]);
                }
            }
            catch { }
            var w = new Dictionary<string, double>();
            foreach (var t in texts.Skip(Math.Max(0, texts.Count - 30)))
            {
                var (lang, conf) = Guess(t);
                if (lang != null) w[lang] = w.GetValueOrDefault(lang) + Math.Min(t.Length, 200) * conf;
            }
            if (w.Count == 0) return null;
            var best = w.OrderByDescending(kv => kv.Value).First();
            return best.Value >= 12 ? best.Key : null;
        }

        static readonly string[] Pt = { "não", "você", "obrigad", "tudo", "está", "então", "também", "muito", "agora", "amanhã", "bom dia", "boa", "que", "para", "com", "uma", "isso", "vou", "pode" };
        static readonly string[] Es = { "usted", "gracias", "está", "también", "mañana", "hola", "pero", "para", "porque", "qué", "muy", "bueno" };
        static readonly string[] En = { "the", "you", "and", "is", "are", "to", "what", "please", "thanks", "thank", "will", "can", "have", "this", "that", "for", "with" };

        /// 简单的语言判断：看字符和常用词
        public static (string, double) Guess(string t)
        {
            int cjk = 0, kana = 0, hangul = 0, latin = 0;
            foreach (char ch in t)
            {
                if (ch >= 0x4E00 && ch <= 0x9FFF) cjk++;
                else if ((ch >= 0x3040 && ch <= 0x30FF)) kana++;
                else if (ch >= 0xAC00 && ch <= 0xD7AF) hangul++;
                else if (char.IsLetter(ch)) latin++;
            }
            int total = cjk + kana + hangul + latin;
            if (total < 4) return (null, 0);
            if (kana > 0 && kana * 5 >= total) return ("日语", 0.9);
            if (hangul * 2 >= total) return ("韩语", 0.9);
            if (cjk * 2 >= total) return ("中文", 0.9);
            if (latin * 2 < total) return (null, 0);
            var words = Regex.Split(t.ToLowerInvariant(), @"[^\p{L}]+").Where(x => x.Length > 0).ToList();
            int Score(string[] l) => words.Count(x => l.Any(k => x == k || (k.Length > 4 && x.StartsWith(k))));
            int pt = Score(Pt) + Regex.Matches(t, "[ãõç]").Count * 2, es = Score(Es) + Regex.Matches(t, "[ñ¿¡]").Count * 2, en = Score(En);
            if (pt == 0 && es == 0 && en == 0) return (null, 0);
            if (pt >= es && pt >= en) return ("葡萄牙语", 0.8);
            if (es >= en) return ("西班牙语", 0.8);
            return ("英语", 0.8);
        }
    }
}
