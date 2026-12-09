// 五指旋钮：用「原始输入」读精确式触控板（Precision Touchpad）每根手指的坐标，算旋转角度换档
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;

namespace EveryAI
{
    internal sealed class Touchpad
    {
        public static readonly Touchpad Shared = new Touchpad();

        public event Action GestureBegan;
        public event Action GestureEnded;
        public event Action<int> SlotChanged;

        // 每个触控板设备的解析信息
        sealed class Dev
        {
            public IntPtr Preparsed;
            public ushort CountPage, CountLink;          // 「触点数量」所在位置
            public bool HasCount;
            public List<ushort> Links = new List<ushort>();   // 每个手指一个 link collection
            public bool HasContactId;
        }
        readonly Dictionary<IntPtr, Dev> devs = new Dictionary<IntPtr, Dev>();

        // 一帧可能分几个报告送来（混合模式）
        int expected, received;
        readonly Dictionary<uint, (double x, double y)> frame = new Dictionary<uint, (double, double)>();

        readonly object lk = new object();
        Dictionary<uint, double> lastAngles = new Dictionary<uint, double>();
        bool inSession, frozen, swallowing;
        DateTime lastFrame = DateTime.MinValue;
        double cumulative; int startSlot, currentSlot;
        public int Devices => devs.Count;

        public bool Register(IntPtr hwnd)
        {
            var d = new[] { new Native.RAWINPUTDEVICE { usUsagePage = 0x0D, usUsage = 0x05, dwFlags = Native.RIDEV_INPUTSINK, hwndTarget = hwnd } };
            bool ok = Native.RegisterRawInputDevices(d, 1, (uint)Marshal.SizeOf<Native.RAWINPUTDEVICE>());
            Log.W("注册精确式触控板原始输入：" + ok + (ok ? "" : " err=" + Marshal.GetLastWin32Error()));
            return ok;
        }

        // ---------- WM_INPUT ----------
        public void OnRawInput(IntPtr lParam)
        {
            uint hsz = (uint)Marshal.SizeOf<Native.RAWINPUTHEADER>();
            uint size = 0;
            Native.GetRawInputData(lParam, Native.RID_INPUT, IntPtr.Zero, ref size, hsz);
            if (size == 0) return;
            IntPtr buf = Marshal.AllocHGlobal((int)size);
            try
            {
                if (Native.GetRawInputData(lParam, Native.RID_INPUT, buf, ref size, hsz) != size) return;
                var h = Marshal.PtrToStructure<Native.RAWINPUTHEADER>(buf);
                if (h.dwType != Native.RIM_TYPEHID) return;
                var dev = GetDev(h.hDevice);
                if (dev == null) return;
                int sizeHid = Marshal.ReadInt32(buf, (int)hsz);
                int count = Marshal.ReadInt32(buf, (int)hsz + 4);
                for (int i = 0; i < count; i++)
                {
                    var report = new byte[sizeHid];
                    Marshal.Copy(buf + (int)hsz + 8 + i * sizeHid, report, 0, sizeHid);
                    Parse(dev, report);
                }
            }
            finally { Marshal.FreeHGlobal(buf); }
        }

        Dev GetDev(IntPtr hDevice)
        {
            if (devs.TryGetValue(hDevice, out var d)) return d;
            uint sz = 0;
            Native.GetRawInputDeviceInfo(hDevice, Native.RIDI_PREPARSEDDATA, IntPtr.Zero, ref sz);
            if (sz == 0) return null;
            var pre = Marshal.AllocHGlobal((int)sz);   // 设备一直在，不释放
            if (Native.GetRawInputDeviceInfo(hDevice, Native.RIDI_PREPARSEDDATA, pre, ref sz) == unchecked((uint)-1)) return null;
            if (Native.HidP_GetCaps(pre, out var caps) != Native.HIDP_STATUS_SUCCESS) return null;
            ushort n = caps.NumberInputValueCaps;
            var vc = new Native.HIDP_VALUE_CAPS[n];
            if (Native.HidP_GetValueCaps(Native.HidP_Input, vc, ref n, pre) != Native.HIDP_STATUS_SUCCESS) return null;
            d = new Dev { Preparsed = pre };
            foreach (var c in vc.Take(n))
            {
                if (c.UsagePage == 0x01 && c.Usage == 0x30 && !d.Links.Contains(c.LinkCollection)) d.Links.Add(c.LinkCollection);
                if (c.UsagePage == 0x0D && c.Usage == 0x54) { d.HasCount = true; d.CountPage = 0x0D; d.CountLink = c.LinkCollection; }
                if (c.UsagePage == 0x0D && c.Usage == 0x51) d.HasContactId = true;
            }
            d.Links.Sort();
            devs[hDevice] = d;
            Log.W($"触控板设备：手指槽 {d.Links.Count} 个，触点数量字段 {d.HasCount}，触点编号 {d.HasContactId}");
            return d;
        }

        void Parse(Dev d, byte[] r)
        {
            uint len = (uint)r.Length;
            uint cnt = 0;
            if (d.HasCount) Native.HidP_GetUsageValue(Native.HidP_Input, 0x0D, d.CountLink, 0x54, out cnt, d.Preparsed, r, len);
            if (cnt > 0) { expected = (int)cnt; received = 0; frame.Clear(); }
            if (expected == 0) return;

            int valid = Math.Min(d.Links.Count, expected - received);
            var usages = new ushort[16];
            for (int i = 0; i < valid; i++)
            {
                ushort lc = d.Links[i];
                uint n = (uint)usages.Length;
                bool tip = false;
                if (Native.HidP_GetUsages(Native.HidP_Input, 0x0D, lc, usages, ref n, d.Preparsed, r, len) == Native.HIDP_STATUS_SUCCESS)
                    for (int k = 0; k < n; k++) if (usages[k] == 0x42) tip = true;
                if (!tip) continue;
                Native.HidP_GetUsageValue(Native.HidP_Input, 0x01, lc, 0x30, out uint x, d.Preparsed, r, len);
                Native.HidP_GetUsageValue(Native.HidP_Input, 0x01, lc, 0x31, out uint y, d.Preparsed, r, len);
                uint id = lc;
                if (d.HasContactId) Native.HidP_GetUsageValue(Native.HidP_Input, 0x0D, lc, 0x51, out id, d.Preparsed, r, len);
                frame[id] = (x, y);
            }
            received += valid;
            if (received >= expected)
            {
                OnFrame(frame.Select(kv => (kv.Key, kv.Value.x, kv.Value.y)).ToList());
                expected = 0; received = 0;
            }
        }

        // 主线程每 100 ms 检查：好久没收到帧 = 手都抬起来了
        public void Tick()
        {
            bool end = false;
            lock (lk) { if (inSession && (DateTime.Now - lastFrame).TotalMilliseconds > 250) end = true; }
            if (end) OnFrame(new List<(uint, double, double)>());
        }

        // ---------- 旋钮逻辑（和 Mac 版一致） ----------
        void OnFrame(List<(uint id, double x, double y)> pts)
        {
            bool began = false, ended = false; int? changed = null;
            lock (lk)
            {
                lastFrame = DateTime.Now;
                if (pts.Count == 0)
                {
                    if (inSession) { inSession = false; frozen = false; lastAngles.Clear(); ended = true; }
                }
                else if (pts.Count != 5) { lastAngles.Clear(); }
                else
                {
                    if (!inSession)
                    {
                        inSession = true; began = true; cumulative = 0;
                        startSlot = Settings.Current.Slot; currentSlot = startSlot;
                    }
                    double cx = pts.Average(p => p.x), cy = pts.Average(p => p.y);
                    var angles = new Dictionary<uint, double>();
                    double sum = 0; int matched = 0;
                    foreach (var p in pts)
                    {
                        double a = Math.Atan2(p.y - cy, p.x - cx);
                        angles[p.id] = a;
                        if (lastAngles.TryGetValue(p.id, out var prev))
                        {
                            double dd = a - prev;
                            if (dd > Math.PI) dd -= 2 * Math.PI; else if (dd < -Math.PI) dd += 2 * Math.PI;
                            sum += dd; matched++;
                        }
                    }
                    lastAngles = angles;
                    if (matched == 5 && !frozen)
                    {
                        double deg = sum / 5 * 180 / Math.PI;     // Windows 的 y 朝下：顺时针角度变大
                        if (Math.Abs(deg) >= 0.05)
                        {
                            cumulative += deg;
                            double per = Settings.Current.DegreesPerSlot;
                            int slot = Math.Clamp(startSlot + (int)Math.Round(cumulative / per), 0, Settings.SlotCount - 1);
                            double lo = (0 - startSlot) * per - per * 0.49, hi = (Settings.SlotCount - 1 - startSlot) * per + per * 0.49;
                            cumulative = Math.Clamp(cumulative, lo, hi);
                            if (slot != currentSlot) { currentSlot = slot; changed = slot; }
                        }
                    }
                }
            }
            if (began) { Log.W("五指放下"); GestureBegan?.Invoke(); }
            if (changed.HasValue) SlotChanged?.Invoke(changed.Value);
            if (ended) GestureEnded?.Invoke();
        }

        public void Freeze(bool f) { lock (lk) frozen = f; }

        /// 鼠标钩子用：五指在板上时吞掉点按 / 移动
        public bool ShouldSwallow(bool isDown, bool isUp)
        {
            lock (lk)
            {
                bool live = inSession && (DateTime.Now - lastFrame).TotalMilliseconds < 300;
                if (isDown) { swallowing = live; return live; }
                if (isUp) { bool s = swallowing; swallowing = false; return s || live; }
                return live || swallowing;
            }
        }
    }
}
