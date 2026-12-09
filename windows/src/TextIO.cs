// 读选中文字、读/写整个输入框、把结果写进去（剪贴板 + Ctrl+V，用完还原剪贴板）
// 所有操作都在一个专用 STA 线程上做：剪贴板需要 STA，而且不能卡住主线程（钩子在主线程上）
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Automation;
using System.Windows.Forms;

namespace EveryAI
{
    internal static class TextIO
    {
        static readonly BlockingCollection<Action> queue = new BlockingCollection<Action>();
        static TextIO()
        {
            var t = new Thread(() => { foreach (var a in queue.GetConsumingEnumerable()) { try { a(); } catch (Exception e) { Log.W("TextIO 出错：" + e.Message); } } })
            { IsBackground = true, Name = "EVERYAI-TextIO" };
            t.SetApartmentState(ApartmentState.STA);
            t.Start();
        }

        /// 在 STA 线程上跑，返回结果
        public static Task<T> Run<T>(Func<T> f)
        {
            var tcs = new TaskCompletionSource<T>(TaskCreationOptions.RunContinuationsAsynchronously);
            queue.Add(() => { try { tcs.SetResult(f()); } catch (Exception e) { tcs.SetException(e); } });
            return tcs.Task;
        }
        public static Task Run(Action f) => Run<bool>(() => { f(); return true; });

        // ---------- 按键 ----------
        const ushort VK_CONTROL = 0x11, VK_RIGHT = 0x27, VK_BACK = 0x08, VK_A = 0x41, VK_C = 0x43, VK_V = 0x56;

        static Native.INPUT Key(ushort vk, bool up) => new Native.INPUT
        {
            type = Native.INPUT_KEYBOARD,
            u = new Native.InputUnion { ki = new Native.KEYBDINPUT { wVk = vk, dwFlags = up ? Native.KEYEVENTF_KEYUP : 0, dwExtraInfo = Native.OurMark } }
        };
        static void Send(params Native.INPUT[] i) => Native.SendInput((uint)i.Length, i, Marshal.SizeOf<Native.INPUT>());
        public static void CtrlKey(ushort vk) => Send(Key(VK_CONTROL, false), Key(vk, false), Key(vk, true), Key(VK_CONTROL, true));
        public static void Tap(ushort vk) => Send(Key(vk, false), Key(vk, true));

        // ---------- 剪贴板借用：连续操作只记一份用户原来的剪贴板，最后一次操作 0.8 秒后还原 ----------
        static Dictionary<string, object> saved;
        static int gen;
        static uint expectedSeq;

        static Dictionary<string, object> Snapshot()
        {
            var d = new Dictionary<string, object>();
            for (int tries = 0; tries < 5; tries++)
            {
                try
                {
                    var o = Clipboard.GetDataObject();
                    if (o == null) return d;
                    foreach (var f in new[] { DataFormats.UnicodeText, DataFormats.Rtf, DataFormats.Html, DataFormats.FileDrop, DataFormats.Bitmap })
                        if (o.GetDataPresent(f)) { var v = o.GetData(f); if (v != null) d[f] = v; }
                    return d;
                }
                catch { Thread.Sleep(30); }
            }
            return d;
        }
        static void Restore(Dictionary<string, object> d)
        {
            for (int tries = 0; tries < 5; tries++)
            {
                try
                {
                    if (d.Count == 0) { Clipboard.Clear(); return; }
                    var o = new DataObject();
                    foreach (var kv in d) o.SetData(kv.Key, kv.Value);
                    Clipboard.SetDataObject(o, true);
                    return;
                }
                catch { Thread.Sleep(30); }
            }
        }
        static int Borrow() { if (saved == null) saved = Snapshot(); return ++gen; }
        static void GiveBack(int g)
        {
            expectedSeq = Native.GetClipboardSequenceNumber();
            Task.Delay(800).ContinueWith(_ => Run(() =>
            {
                if (g != gen || saved == null) return;
                if (Native.GetClipboardSequenceNumber() == expectedSeq) Restore(saved);   // 中途用户自己复制了别的就不动
                saved = null;
            }));
        }
        static void SetText(string t)
        {
            for (int tries = 0; tries < 8; tries++)
            {
                try { Clipboard.SetDataObject(new DataObject(DataFormats.UnicodeText, t), true); return; }
                catch { Thread.Sleep(30); }
            }
        }

        // ---------- 只在 STA 线程上调用的同步方法 ----------

        /// 模拟 Ctrl+C 读出选中的文字（没选中返回 null）
        public static string CopySelectionSync()
        {
            int g = Borrow();
            uint before = Native.GetClipboardSequenceNumber();
            CtrlKey(VK_C);
            string got = null;
            for (int i = 0; i < 14; i++)
            {
                Thread.Sleep(25);
                if (Native.GetClipboardSequenceNumber() != before)
                {
                    Thread.Sleep(20);
                    try { got = Clipboard.ContainsText() ? Clipboard.GetText() : ""; } catch { }
                    break;
                }
            }
            GiveBack(g);
            return got;
        }

        /// 写进当前输入框：有选中就覆盖选中，没有就插在光标处
        public static void InsertSync(string text)
        {
            int g = Borrow();
            SetText(text);
            Thread.Sleep(30);
            CtrlKey(VK_V);
            Thread.Sleep(60);
            GiveBack(g);
        }

        static AutomationElement Focused()
        {
            try { return AutomationElement.FocusedElement; } catch { return null; }
        }

        /// 读选中的文字：先用 UI 自动化，读不到再用 Ctrl+C
        public static string ReadSelectionSync()
        {
            var f = Focused();
            try
            {
                if (f != null && f.TryGetCurrentPattern(TextPattern.Pattern, out var p))
                {
                    var sel = ((TextPattern)p).GetSelection();
                    if (sel != null && sel.Length > 0)
                    {
                        var s = sel[0].GetText(-1);
                        if (!string.IsNullOrEmpty(s)) return s;
                        return "";   // 读得到但没选中
                    }
                }
            }
            catch { }
            return CopySelectionSync() ?? "";
        }

        /// 读整个输入框：先 UI 自动化，读不到用 Ctrl+A Ctrl+C 再把光标放回末尾
        public static string ReadFieldSync(bool keepSelection)
        {
            var f = Focused();
            try
            {
                if (f != null)
                {
                    if (f.TryGetCurrentPattern(ValuePattern.Pattern, out var vp)) return ((ValuePattern)vp).Current.Value ?? "";
                    if (f.TryGetCurrentPattern(TextPattern.Pattern, out var tp)) return ((TextPattern)tp).DocumentRange.GetText(-1) ?? "";
                }
            }
            catch { }
            if (keepSelection) return null;   // Ctrl+A 会弄丢用户的选区
            CtrlKey(VK_A);
            Thread.Sleep(60);
            var s = CopySelectionSync();
            Tap(VK_RIGHT);
            Thread.Sleep(30);
            return s ?? "";
        }

        /// 把整个输入框换成这段文字
        public static void WriteFieldSync(string text)
        {
            CtrlKey(VK_A);
            Thread.Sleep(60);
            if (string.IsNullOrEmpty(text)) Tap(VK_BACK); else InsertSync(text);
        }

        // ---------- 异步包装 ----------
        public static Task<string> ReadSelection() => Run(ReadSelectionSync);
        public static Task<string> ReadField(bool keepSelection) => Run(() => ReadFieldSync(keepSelection));
        public static Task Insert(string t) => Run(() => InsertSync(t));
        public static Task WriteField(string t) => Run(() => WriteFieldSync(t));
    }
}
