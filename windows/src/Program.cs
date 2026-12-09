using static EveryAI.L10n;
// EVERYAI Windows 版入口：托盘图标 + 接收触控板原始输入的隐藏窗口 + 全局钩子
using System;
using System.Drawing;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

namespace EveryAI
{
    internal static class Program
    {
        public static Icon AppIcon;
        static SettingsForm settings;
        static MainWindow main;

        [STAThread]
        static void Main()
        {
            using var mutex = new Mutex(true, "EVERYAI-single-instance", out bool first);
            if (!first) { MessageBox.Show(T("EVERYAI 已经在运行了，看右下角托盘图标。"), "EVERYAI"); return; }

            Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.ThreadException += (s, e) => Log.W("界面线程异常：" + e.Exception);
            AppDomain.CurrentDomain.UnhandledException += (s, e) => Log.W("未处理异常：" + e.ExceptionObject);
            try { AppIcon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { AppIcon = SystemIcons.Application; }

            Log.W("—— EVERYAI Windows 启动 " + Assembly.GetExecutingAssembly().GetName().Version);
            main = new MainWindow();
            Application.Run(main);
        }

        public static void OpenSettings()
        {
            if (main == null) return;
            main.BeginInvoke(new Action(() =>
            {
                if (settings == null || settings.IsDisposed) settings = new SettingsForm();
                settings.Show();
                settings.WindowState = FormWindowState.Normal;
                settings.TopMost = true; settings.Activate(); settings.TopMost = false;
            }));
        }
    }

    /// 隐藏的主窗口：收 WM_INPUT，挂托盘
    internal sealed class MainWindow : Form
    {
        readonly NotifyIcon tray;
        readonly Overlay overlay;
        readonly System.Windows.Forms.Timer tick;

        public MainWindow()
        {
            ShowInTaskbar = false;
            WindowState = FormWindowState.Minimized;
            FormBorderStyle = FormBorderStyle.FixedToolWindow;
            Opacity = 0;

            tray = new NotifyIcon { Icon = Program.AppIcon, Text = "EVERYAI", Visible = true, ContextMenuStrip = new ContextMenuStrip() };
            tray.ContextMenuStrip.Opening += (s, e) => BuildMenu();
            tray.MouseClick += (s, e) => { if (e.Button == MouseButtons.Left) Program.OpenSettings(); };

            overlay = new Overlay();
            tick = new System.Windows.Forms.Timer { Interval = 100 };
            tick.Tick += (s, e) => Touchpad.Shared.Tick();
        }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            Engine.Shared.Attach(this);
            var _ = overlay.Handle;   // 先建好分层窗口
            Touchpad.Shared.Register(Handle);
            Hooks.Install();
            tick.Start();
            if (!Settings.Current.CanChat) Program.OpenSettings();
        }

        protected override void SetVisibleCore(bool value) { if (!IsHandleCreated) CreateHandle(); base.SetVisibleCore(false); }   // 永远不显示

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == Native.WM_INPUT)
            {
                try { Touchpad.Shared.OnRawInput(m.LParam); } catch (Exception ex) { Log.W("触控板数据出错：" + ex.Message); }
            }
            base.WndProc(ref m);
        }

        void BuildMenu()
        {
            var menu = tray.ContextMenuStrip; menu.Items.Clear();
            var s = Settings.Current;
            menu.Items.Add(new ToolStripMenuItem(T("当前档位：{0}", s.SlotName(s.Slot))) { Enabled = false });
            for (int i = 0; i < Settings.SlotCount; i++)
            {
                int idx = i;
                menu.Items.Add(new ToolStripMenuItem("   " + s.SlotName(i), null, (o, e) => { s.Slot = idx; Engine.Shared.Slot = idx; s.Save(); }) { Checked = i == s.Slot });
            }
            menu.Items.Add(new ToolStripSeparator());
            var tone = new ToolStripMenuItem(T("翻译语气"));
            foreach (Tone t in Enum.GetValues(typeof(Tone)))
            {
                var tt = t;
                tone.DropDownItems.Add(new ToolStripMenuItem(Prompts.ToneLabel(t), null, (o, e) => { s.Tone = tt; s.Save(); }) { Checked = s.Tone == t });
            }
            menu.Items.Add(tone);
            if (Engine.History.Count > 0)
            {
                var h = new ToolStripMenuItem(T("最近结果（点一下复制）"));
                foreach (var (mode, output) in Engine.History.GetRange(0, Math.Min(8, Engine.History.Count)))
                {
                    var o2 = output;
                    var t = output.Replace("\n", " ");
                    h.DropDownItems.Add(new ToolStripMenuItem($"[{mode}] {(t.Length > 40 ? t.Substring(0, 40) : t)}", null, (o, e) => Clipboard.SetText(o2)));
                }
                menu.Items.Add(h);
            }
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add(T("设置…"), null, (o, e) => Program.OpenSettings());
            menu.Items.Add(T("退出 EVERYAI"), null, (o, e) => { Hooks.Uninstall(); tray.Visible = false; Application.Exit(); });
        }

        protected override void OnFormClosed(FormClosedEventArgs e) { Hooks.Uninstall(); tray.Visible = false; base.OnFormClosed(e); }
    }
}
