using static EveryAI.L10n;
// 桌面透明特效：五指时整块屏幕分成五个档位区；底部显示录音 / 处理状态（分层窗口，鼠标可穿透，不抢焦点）
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Windows.Forms;

namespace EveryAI
{
    internal sealed class Overlay : Form
    {
        static readonly Color[] Colors = {
            Color.FromArgb(140, 115, 255), Color.FromArgb(64, 190, 242), Color.FromArgb(77, 217, 153),
            Color.FromArgb(255, 158, 77), Color.FromArgb(255, 107, 158) };
        static readonly string[] Icons = { "✦", "①", "②", "③", "✧" };

        readonly Engine e = Engine.Shared;
        bool shown;
        DateTime lastDraw;
        readonly Timer throttle = new Timer { Interval = 33 };
        bool pending;

        public Overlay()
        {
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            StartPosition = FormStartPosition.Manual;
            e.Changed += () => { if (!IsHandleCreated) return; RequestDraw(); };
            throttle.Tick += (s, a) => { throttle.Stop(); if (pending) { pending = false; Draw(); } };
        }

        protected override CreateParams CreateParams
        {
            get
            {
                var cp = base.CreateParams;
                cp.ExStyle |= Native.WS_EX_LAYERED | Native.WS_EX_TRANSPARENT | Native.WS_EX_TOPMOST | Native.WS_EX_TOOLWINDOW | Native.WS_EX_NOACTIVATE;
                return cp;
            }
        }
        protected override bool ShowWithoutActivation => true;

        void RequestDraw()
        {
            if ((DateTime.Now - lastDraw).TotalMilliseconds > 33) Draw();
            else { pending = true; if (!throttle.Enabled) throttle.Start(); }
        }

        void Draw()
        {
            lastDraw = DateTime.Now;
            if (e.Phase == Phase.Idle)
            {
                if (shown) { Hide(); shown = false; }
                return;
            }
            var screen = Screen.FromPoint(Cursor.Position).Bounds;
            if (!shown) { Bounds = screen; Show(); shown = true; }
            else if (Bounds != screen) Bounds = screen;

            using var bmp = new Bitmap(screen.Width, screen.Height, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.TextRenderingHint = TextRenderingHint.AntiAlias;
                g.Clear(Color.Transparent);
                float scale = DeviceDpi / 96f;
                if (e.Trigger == Trigger.Gesture) DrawSlots(g, screen.Size, scale);
                DrawStatus(g, screen.Size, scale);
            }
            Apply(bmp, screen.Location);
        }

        void DrawSlots(Graphics g, Size sz, float k)
        {
            using (var dim = new SolidBrush(Color.FromArgb(26, 0, 0, 0))) g.FillRectangle(dim, 0, 0, sz.Width, sz.Height);
            float w = sz.Width / (float)Settings.SlotCount;
            var s = Settings.Current;
            for (int i = 0; i < Settings.SlotCount; i++)
            {
                bool on = i == e.Slot;
                var r = new RectangleF(i * w, 0, w, sz.Height);
                var c = Colors[i];
                if (on)
                {
                    using var lg = new LinearGradientBrush(r, Color.FromArgb(0, c), Color.FromArgb(0, c), LinearGradientMode.Vertical);
                    lg.InterpolationColors = new ColorBlend { Colors = new[] { Color.FromArgb(0, c), Color.FromArgb(80, c), Color.FromArgb(0, c) }, Positions = new[] { 0f, 0.5f, 1f } };
                    g.FillRectangle(lg, r);
                }
                if (i < Settings.SlotCount - 1)
                    using (var line = new Pen(Color.FromArgb(28, 255, 255, 255), 1)) g.DrawLine(line, r.Right, 0, r.Right, sz.Height);

                float cy = sz.Height / 2f;
                int alpha = on ? 255 : 130;
                DrawText(g, Icons[i], on ? 34 * k : 20 * k, FontStyle.Regular, r.X + w / 2, cy - 46 * k, alpha);
                DrawText(g, s.SlotName(i), on ? 30 * k : 17 * k, on ? FontStyle.Bold : FontStyle.Regular, r.X + w / 2, cy, alpha);
                if (i == 0 && e.Context != null)
                {
                    DrawText(g, "→ " + e.Context.Pick.Name, on ? 18 * k : 12 * k, FontStyle.Bold, r.X + w / 2, cy + 38 * k, alpha);
                    if (on) DrawText(g, e.Context.Pick.Reason, 12 * k, FontStyle.Regular, r.X + w / 2, cy + 66 * k, 210);
                }
                if (i == 4 && on) DrawText(g, T("说什么就做什么"), 13 * k, FontStyle.Regular, r.X + w / 2, cy + 38 * k, 210);
            }
        }

        static void DrawText(Graphics g, string t, float size, FontStyle st, float cx, float cy, int alpha)
        {
            using var f = new Font("Microsoft YaHei UI", size, st, GraphicsUnit.Pixel);
            var m = g.MeasureString(t, f);
            float x = cx - m.Width / 2, y = cy - m.Height / 2;
            using (var sh = new SolidBrush(Color.FromArgb(alpha * 140 / 255, 0, 0, 0)))
                for (int dx = -1; dx <= 1; dx++) for (int dy = 0; dy <= 2; dy++) g.DrawString(t, f, sh, x + dx, y + dy);
            using var b = new SolidBrush(Color.FromArgb(alpha, 255, 255, 255));
            g.DrawString(t, f, b, x, y);
        }

        void DrawStatus(Graphics g, Size sz, float k)
        {
            string main = "", sub = "";
            Color accent = Colors[Math.Clamp(e.Slot, 0, 4)];
            switch (e.Phase)
            {
                case Phase.Choosing: main = T("转动换档 · 按下说话 · 选中文字后单击直接处理"); break;
                case Phase.Recording:
                    main = e.Partial.Length == 0 ? T("正在听…") : (e.Partial.Length > 40 ? "…" + e.Partial.Substring(e.Partial.Length - 40) : e.Partial);
                    int left = Recorder.MaxSeconds - e.RecordSeconds;
                    string mode = e.Trigger == Trigger.Hotkey ? T("听写 · 松开后原话写进输入框") : ModeLine();
                    sub = mode + "   " + (left <= 10 ? T("还剩 {0} 秒", left) : T("{0} 秒", e.RecordSeconds));
                    if (left <= 10) accent = Color.Orange;
                    break;
                case Phase.Processing: main = "⏳ " + e.Message; break;
                case Phase.Done: main = "✓ " + e.Message; accent = Color.FromArgb(80, 210, 120); break;
                case Phase.Failed: main = "⚠ " + e.Message; accent = Color.Orange; break;
            }
            using var f1 = new Font("Microsoft YaHei UI", 16 * k, FontStyle.Regular, GraphicsUnit.Pixel);
            using var f2 = new Font("Microsoft YaHei UI", 12 * k, FontStyle.Regular, GraphicsUnit.Pixel);
            var m1 = g.MeasureString(main, f1); var m2 = sub.Length > 0 ? g.MeasureString(sub, f2) : SizeF.Empty;
            float barW = e.Phase == Phase.Recording ? 44 * k : 0;
            float w = Math.Min(Math.Max(m1.Width, m2.Width) + barW + 48 * k, sz.Width * 0.8f);
            float h = (sub.Length > 0 ? 64 : 48) * k;
            var rect = new RectangleF((sz.Width - w) / 2, sz.Height * 0.88f - h / 2, w, h);
            using (var path = Round(rect, h / 2))
            {
                using (var bg = new SolidBrush(Color.FromArgb(215, 28, 30, 38))) g.FillPath(bg, path);
                using (var pen = new Pen(Color.FromArgb(170, accent), 1.5f * k)) g.DrawPath(pen, path);
            }
            float x = rect.X + 24 * k;
            if (e.Phase == Phase.Recording)
            {
                float[] kk = { 0.5f, 0.8f, 1f, 0.8f, 0.5f };
                using var lb = new SolidBrush(accent);
                for (int i = 0; i < 5; i++)
                {
                    float bh = Math.Max(4 * k, 24 * k * e.Level * kk[i]);
                    g.FillRectangle(lb, x + i * 7 * k, rect.Y + h / 2 - bh / 2, 4 * k, bh);
                }
                x += barW;
            }
            float ty = sub.Length > 0 ? rect.Y + 9 * k : rect.Y + (h - m1.Height) / 2;
            using (var tb = new SolidBrush(Color.White)) using (var sf = new StringFormat(L10n.IsRTL ? StringFormatFlags.DirectionRightToLeft : 0)) g.DrawString(main, f1, tb, new RectangleF(x, ty, rect.Right - x - 16 * k, m1.Height), sf);
            if (sub.Length > 0) using (var sb = new SolidBrush(Color.FromArgb(180, 255, 255, 255))) g.DrawString(sub, f2, sb, x, ty + m1.Height + 2 * k);
        }

        string ModeLine()
        {
            var n = Settings.Current.SlotName(e.Slot);
            if (e.Slot == 0 && e.Context != null) n += " → " + e.Context.Pick.Name;
            if (e.SelectionCount > 0) n = T("{0} · 将处理选中的 {1} 个字（不说话就按档位处理）", n, e.SelectionCount);
            return n;
        }

        static GraphicsPath Round(RectangleF r, float rad)
        {
            var p = new GraphicsPath(); float d = rad * 2;
            p.AddArc(r.X, r.Y, d, d, 180, 90); p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90); p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure(); return p;
        }

        void Apply(Bitmap bmp, Point at)
        {
            IntPtr screenDc = Native.GetDC(IntPtr.Zero), memDc = Native.CreateCompatibleDC(screenDc);
            IntPtr hBmp = bmp.GetHbitmap(Color.FromArgb(0)), old = Native.SelectObject(memDc, hBmp);
            try
            {
                var size = new Native.SIZE(bmp.Width, bmp.Height);
                var src = new Native.POINT(0, 0); var dst = new Native.POINT(at.X, at.Y);
                var blend = new Native.BLENDFUNCTION { BlendOp = Native.AC_SRC_OVER, SourceConstantAlpha = 255, AlphaFormat = Native.AC_SRC_ALPHA };
                Native.UpdateLayeredWindow(Handle, screenDc, ref dst, ref size, memDc, ref src, 0, ref blend, Native.ULW_ALPHA);
            }
            finally
            {
                Native.SelectObject(memDc, old); Native.DeleteObject(hBmp);
                Native.DeleteDC(memDc); Native.ReleaseDC(IntPtr.Zero, screenDc);
            }
        }
    }
}
