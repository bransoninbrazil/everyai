using static EveryAI.L10n;
// 设置窗口
using System;
using System.Diagnostics;
using System.Drawing;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Win32;

namespace EveryAI
{
    internal sealed class SettingsForm : Form
    {
        readonly Settings s = Settings.Current;
        readonly Font small = new Font("Microsoft YaHei UI", 8.5f);

        public SettingsForm()
        {
            Text = T("EVERYAI 设置");
            RightToLeft = L10n.IsRTL ? RightToLeft.Yes : RightToLeft.No;
            RightToLeftLayout = L10n.IsRTL;
            Font = new Font("Microsoft YaHei UI", 9.5f);
            Icon = Program.AppIcon;
            ClientSize = new Size(640, 640);
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            AutoScaleMode = AutoScaleMode.Dpi;

            var tabs = new TabControl { Dock = DockStyle.Fill, Padding = new Point(14, 6) };
            tabs.TabPages.Add(Page(T("开始"), StartPage()));
            tabs.TabPages.Add(Page(T("AI 服务"), AiPage()));
            tabs.TabPages.Add(Page(T("语音识别"), SpeechPage()));
            tabs.TabPages.Add(Page(T("旋钮档位"), ModesPage()));
            tabs.TabPages.Add(Page(T("我的词库"), VocabPage()));
            Controls.Add(tabs);
            FormClosing += (o, e) => s.Save();
        }

        static TabPage Page(string title, Control content)
        {
            var p = new TabPage(title) { Padding = new Padding(16), AutoScroll = true };
            content.Dock = DockStyle.Top;
            p.Controls.Add(content);
            return p;
        }

        FlowLayoutPanel Col() => new FlowLayoutPanel { FlowDirection = FlowDirection.TopDown, WrapContents = false, AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, Width = 580 };
        Label L(string t, bool bold = false, bool gray = false) => new Label
        {
            Text = t, AutoSize = true, MaximumSize = new Size(570, 0), Margin = new Padding(0, bold ? 12 : 3, 0, 3),
            Font = bold ? new Font(Font, FontStyle.Bold) : gray ? small : Font, ForeColor = gray ? Color.DimGray : SystemColors.ControlText
        };
        static Button B(string t, EventHandler h) { var b = new Button { Text = t, AutoSize = true, Margin = new Padding(0, 4, 8, 4) }; b.Click += h; return b; }
        static FlowLayoutPanel Row(params Control[] cs) { var r = new FlowLayoutPanel { AutoSize = true, WrapContents = false, Margin = new Padding(0) }; r.Controls.AddRange(cs); return r; }

        // ---------- 开始 ----------
        Control StartPage()
        {
            var c = Col();
            c.Controls.Add(new Label { Text = "EVERYAI", Font = new Font("Microsoft YaHei UI", 18, FontStyle.Bold), AutoSize = true });
            c.Controls.Add(L(T("让每一个输入框，都能和 AI 对话"), gray: true));
            c.Controls.Add(L(T("界面语言"), true));
            var langBox = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList, Width = 220 };
            langBox.Items.Add(T("跟随系统"));
            foreach (var l in L10n.Languages) langBox.Items.Add(l.name);
            int li = Array.FindIndex(L10n.Languages, l => l.code == s.UiLanguage);
            langBox.SelectedIndex = li < 0 ? 0 : li + 1;
            langBox.SelectedIndexChanged += (o, e) =>
            {
                s.ApplyUiLanguage(langBox.SelectedIndex == 0 ? "system" : L10n.Languages[langBox.SelectedIndex - 1].code);
                BeginInvoke(new Action(() => { Close(); Program.OpenSettings(); }));   // 整页按新语言重建
            };
            c.Controls.Add(langBox);
            c.Controls.Add(L(T("识别语言默认跟着界面语言走，也可以单独改。"), gray: true));
            c.Controls.Add(L(T("第一次使用"), true));
            c.Controls.Add(L(T("1. 在「AI 服务」里填 DeepSeek 的 Key（platform.deepseek.com 注册，充一点钱就够用很久）。")));
            c.Controls.Add(L(T("2. 在「语音识别」里填硅基流动的 Key（cloud.siliconflow.cn 注册），中文识别更准。不填就用 Windows 自带识别。")));
            c.Controls.Add(L(T("3. 五指放到触控板上转一下，看到桌面分成五个区就成功了。")));
            c.Controls.Add(L(T("怎么用"), true));
            foreach (var line in new[] {
                T("• 五指转动选档：智能推荐｜3 个自定义功能｜自由"),
                T("• 没选中文字：五指按下说话，松开后结果写进光标所在的输入框"),
                T("• 选中文字：单击不说话 = 按当前档处理并替换；按住说一句要求 = 按你说的改"),
                T("• 「自由」档：说的话就是给 AI 的指令"),
                T("• 按住右 Ctrl：纯听写，说什么写什么"),
                T("• 右 Ctrl + ↑ / ↓：在 AI 给过的几版之间切换，回车发出后清空"),
                T("• 一次最多录 60 秒") }) c.Controls.Add(L(line));
            c.Controls.Add(L(T("设备"), true));
            int n = Touchpad.Shared.Devices;
            c.Controls.Add(L(n > 0 ? T("✓ 已识别到精确式触控板（{0} 个）", n) : T("还没收到触控板数据：把五指放上去试试。如果一直没有，说明这台电脑的触控板不是「精确式触控板」。"), gray: n == 0));
            var auto = new CheckBox { Text = T("开机自动启动"), Checked = s.AutoStart, AutoSize = true, Margin = new Padding(0, 10, 0, 0) };
            auto.CheckedChanged += (o, e) => { s.AutoStart = auto.Checked; s.Save(); SetAutoStart(auto.Checked); };
            c.Controls.Add(auto);
            var dict = new CheckBox { Text = T("按住右 Ctrl 听写"), Checked = s.HotkeyEnabled, AutoSize = true };
            dict.CheckedChanged += (o, e) => { s.HotkeyEnabled = dict.Checked; s.Save(); };
            c.Controls.Add(dict);
            c.Controls.Add(Row(B(T("打开日志"), (o, e) => Open(Log.FilePath)), B(T("打开数据文件夹"), (o, e) => Open(Settings.Dir))));
            return c;
        }

        public static void SetAutoStart(bool on)
        {
            try
            {
                using var k = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Run", true);
                if (on) k.SetValue("EVERYAI", "\"" + Application.ExecutablePath + "\""); else k.DeleteValue("EVERYAI", false);
            }
            catch (Exception e) { Log.W("开机启动设置失败：" + e.Message); }
        }

        // ---------- AI 服务 ----------
        Control AiPage()
        {
            var c = Col();
            c.Controls.Add(L(T("用哪个"), true));
            var ds = new RadioButton { Text = T("DeepSeek（推荐）"), Checked = s.Provider == Provider.DeepSeek, AutoSize = true };
            var or = new RadioButton { Text = T("OpenRouter 免费模型（出错或限流时自动换 DeepSeek）"), Checked = s.Provider == Provider.OpenRouter, AutoSize = true };
            ds.CheckedChanged += (o, e) => { if (ds.Checked) { s.Provider = Provider.DeepSeek; s.Save(); } };
            or.CheckedChanged += (o, e) => { if (or.Checked) { s.Provider = Provider.OpenRouter; s.Save(); } };
            c.Controls.Add(ds); c.Controls.Add(or);

            c.Controls.Add(L("DeepSeek Key", true));
            c.Controls.Add(KeyRow("deepseek"));
            c.Controls.Add(L(T("在 platform.deepseek.com 的「API Keys」里创建。Key 加密保存在这台电脑上。"), gray: true));
            var url = new TextBox { Text = s.BaseUrl, Width = 300 }; url.TextChanged += (o, e) => s.BaseUrl = url.Text;
            var model = new TextBox { Text = s.Model, Width = 200 }; model.TextChanged += (o, e) => s.Model = model.Text;
            c.Controls.Add(Row(new Label { Text = T("接口地址"), AutoSize = true, Margin = new Padding(0, 8, 6, 0) }, url));
            c.Controls.Add(Row(new Label { Text = T("模型"), AutoSize = true, Margin = new Padding(0, 8, 6, 0) }, model));

            c.Controls.Add(L(T("OpenRouter Key（选免费模型时用）"), true));
            c.Controls.Add(KeyRow("openrouter"));
            var om = new ComboBox { Width = 330, Text = s.OrModel };
            om.Items.AddRange(new object[] { "google/gemma-4-31b-it:free", "openrouter/free", "nvidia/nemotron-3-ultra-550b-a55b:free", "meta/muse-ember-1.1:free" });
            om.TextChanged += (o, e) => s.OrModel = om.Text;
            c.Controls.Add(Row(new Label { Text = T("免费模型"), AutoSize = true, Margin = new Padding(0, 8, 6, 0) }, om));

            var result = L("", gray: true);
            c.Controls.Add(B(T("测试一下"), async (o, e) =>
            {
                s.Save(); result.Text = T("测试中…");
                try { var r = await LLM.Chat(Prompts.DefaultModes()[0].Prompt + Prompts.OutputRule, "<text>\n你好，世界\n</text>"); result.Text = T("✓ 通了（{0}）：{1}", LLM.LastVia, r); }
                catch (Exception ex) { result.Text = ex.Message; }
            }));
            c.Controls.Add(result);

            c.Controls.Add(L(T("翻译语气"), true));
            var tone = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList, Width = 200 };
            foreach (Tone t in Enum.GetValues(typeof(Tone))) tone.Items.Add(Prompts.ToneLabel(t));
            tone.SelectedIndex = (int)s.Tone;
            tone.SelectedIndexChanged += (o, e) => { s.Tone = (Tone)tone.SelectedIndex; s.Save(); };
            c.Controls.Add(tone);
            c.Controls.Add(L(T("自动：聊天软件里亲切口语，邮件里商务得体，其他地方正常。"), gray: true));
            return c;
        }

        Control KeyRow(string name)
        {
            bool has = Settings.GetKey(name).Length > 0;
            var box = new TextBox { Width = 380, UseSystemPasswordChar = true, PlaceholderText = has ? T("已填好，想换就贴新的") : T("粘贴你的 Key") };
            var save = B(T("保存"), null);
            save.Click += (o, e) => { Settings.SetKey(name, box.Text); box.Text = ""; box.PlaceholderText = T("已填好，想换就贴新的"); };
            return Row(box, save);
        }

        // ---------- 语音识别 ----------
        Control SpeechPage()
        {
            var c = Col();
            var sv = new RadioButton { Text = T("硅基流动 SenseVoice（推荐，中文准）"), Checked = s.Speech == SpeechEngine.SenseVoice, AutoSize = true };
            var win = new RadioButton { Text = T("Windows 自带语音识别（免费，要打开「联机语音识别」）"), Checked = s.Speech == SpeechEngine.Windows, AutoSize = true };
            sv.CheckedChanged += (o, e) => { if (sv.Checked) { s.Speech = SpeechEngine.SenseVoice; s.Save(); } };
            win.CheckedChanged += (o, e) => { if (win.Checked) { s.Speech = SpeechEngine.Windows; s.Save(); } };
            c.Controls.Add(sv); c.Controls.Add(win);
            c.Controls.Add(L(T("硅基流动 Key"), true));
            c.Controls.Add(KeyRow("siliconflow"));
            c.Controls.Add(Row(B(T("去硅基流动注册 / 拿 Key"), (o, e) => Open("https://cloud.siliconflow.cn/account/ak")),
                               B(T("打开 Windows 语音隐私设置"), (o, e) => Open("ms-settings:privacy-speech"))));
            c.Controls.Add(L(T("没填硅基流动 Key 时，会自动用 Windows 自带识别。"), gray: true));
            c.Controls.Add(L(T("说话的语言"), true));
            c.Controls.Add(L(T("SenseVoice 支持中文、粤语、英语、日语、韩语；其他语言请用 Windows 自带识别。"), gray: true));
            var lang = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList, Width = 200 };
            string[] codes = { "zh-CN", "zh-TW", "en-US", "en-GB", "es-ES", "es-MX", "pt-BR", "pt-PT", "fr-FR", "de-DE", "it-IT", "ja-JP", "ko-KR", "ar-SA" };
            lang.Items.AddRange(new object[] { "中文（普通话）", "中文（台灣）", "English (US)", "English (UK)", "Español (España)", "Español (México)", "Português (Brasil)", "Português (Portugal)", "Français", "Deutsch", "Italiano", "日本語", "한국어", "العربية" });
            lang.SelectedIndex = Math.Max(0, Array.IndexOf(codes, s.SpeechLanguage));
            lang.SelectedIndexChanged += (o, e) => { s.SpeechLanguage = codes[lang.SelectedIndex]; s.Save(); };
            c.Controls.Add(lang);
            c.Controls.Add(L(T("麦克风没声音？到 Windows 设置 › 隐私和安全性 › 麦克风，打开「允许桌面应用访问麦克风」。"), gray: true));
            c.Controls.Add(B(T("打开麦克风隐私设置"), (o, e) => Open("ms-settings:privacy-microphone")));
            return c;
        }

        // ---------- 旋钮档位 ----------
        Control ModesPage()
        {
            var c = Col();
            c.Controls.Add(L(T("从左到右"), true));
            c.Controls.Add(L(T("✦ 智能推荐：按你点进的输入框自动选。聊天看对方语言翻译或润色，AI 对话优化 Prompt，地址栏输入网址，邮件整理格式。"), gray: true));
            for (int i = 0; i < 3; i++)
            {
                int idx = i;
                var name = new TextBox { Text = s.Modes[i].Name, Width = 160 };
                name.TextChanged += (o, e) => s.Modes[idx].Name = name.Text;
                var prompt = new TextBox { Text = s.Modes[i].Prompt.Replace("\n", "\r\n"), Multiline = true, ScrollBars = ScrollBars.Vertical, Width = 560, Height = 70 };
                prompt.TextChanged += (o, e) => s.Modes[idx].Prompt = prompt.Text.Replace("\r\n", "\n");
                c.Controls.Add(Row(new Label { Text = "①②③"[i] + T(" 档位名称"), AutoSize = true, Margin = new Padding(0, 14, 6, 0) }, name));
                c.Controls.Add(prompt);
            }
            c.Controls.Add(L(T("✧ 自由：没选中时，说的话就是给 AI 的指令。"), gray: true));
            c.Controls.Add(B(T("恢复默认的 3 个档位"), (o, e) => { s.Modes = Prompts.DefaultModes(); s.Save(); MessageBox.Show(T("已恢复默认，重新打开设置可以看到。"), "EVERYAI"); }));

            c.Controls.Add(L(T("旋钮灵敏度"), true));
            var lab = L(T("五指转 {0}° 换一档", s.DegreesPerSlot));
            var tb = new TrackBar { Minimum = 3, Maximum = 30, Value = (int)Math.Clamp(s.DegreesPerSlot, 3, 30), Width = 400, TickFrequency = 3 };
            tb.ValueChanged += (o, e) => { s.DegreesPerSlot = tb.Value; lab.Text = T("五指转 {0}° 换一档", tb.Value); s.Save(); };
            c.Controls.Add(lab); c.Controls.Add(tb);
            return c;
        }

        // ---------- 我的词库 ----------
        Control VocabPage()
        {
            var c = Col();
            c.Controls.Add(L(T("常用人名、专有词（一行一个）"), true));
            c.Controls.Add(L(T("语音识别听错时，AI 会按这些词纠正同音字。最重要的人名放这里。"), gray: true));
            var box = new TextBox { Multiline = true, ScrollBars = ScrollBars.Vertical, Width = 560, Height = 260, Text = (s.ManualWords ?? "").Replace("\n", "\r\n") };
            box.TextChanged += (o, e) => s.ManualWords = box.Text.Replace("\r\n", "\n");
            c.Controls.Add(box);
            c.Controls.Add(B(T("从文本文件导入…（一行一个词）"), (o, e) =>
            {
                using var d = new System.Windows.Forms.OpenFileDialog { Filter = T("文本词库|*.txt;*.csv;*.dic|所有文件|*.*") };
                if (d.ShowDialog() != DialogResult.OK) return;
                var words = Vocab.ParseText(System.IO.File.ReadAllBytes(d.FileName));
                box.AppendText((box.Text.Length > 0 && !box.Text.EndsWith("\n") ? "\r\n" : "") + string.Join("\r\n", words));
                MessageBox.Show(T("导入了 {0} 个词。", words.Count), "EVERYAI");
            }));
            c.Controls.Add(L(T("只会把前 80 个词交给 AI 参考，所以放最重要的就好。"), gray: true));
            return c;
        }

        static void Open(string target) { try { Process.Start(new ProcessStartInfo(target) { UseShellExecute = true }); } catch { } }
    }

    internal static class Vocab
    {
        /// 文本词库：每行取其中的中文词（去掉拼音、词频），也收英文专有名词
        public static System.Collections.Generic.List<string> ParseText(byte[] d)
        {
            string s;
            try { s = new System.Text.UTF8Encoding(false, true).GetString(d); }
            catch
            {
                System.Text.Encoding.RegisterProvider(System.Text.CodePagesEncodingProvider.Instance);
                s = System.Text.Encoding.GetEncoding("GB18030").GetString(d);
            }
            if (d.Length > 1 && d[0] == 0xFF && d[1] == 0xFE) s = System.Text.Encoding.Unicode.GetString(d, 2, d.Length - 2);
            var seen = new System.Collections.Generic.HashSet<string>(); var outl = new System.Collections.Generic.List<string>();
            foreach (var line in s.Split('\n'))
            {
                var l = line.Trim();
                if (l.Length == 0 || l.StartsWith("#")) continue;
                var cjk = System.Text.RegularExpressions.Regex.Matches(l, T("[一-鿿]{2,10}"));
                if (cjk.Count > 0) { foreach (System.Text.RegularExpressions.Match m in cjk) if (seen.Add(m.Value)) outl.Add(m.Value); }
                else if (l.Length <= 30 && !l.Contains('\'')) { if (seen.Add(l)) outl.Add(l); }
            }
            return outl;
        }
    }
}
