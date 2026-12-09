using static EveryAI.L10n;
// 输入框的版本历史：记整个输入框每次被 AI 改完后的样子，只往后加；右 Ctrl + ↑/↓ 整框切换；回车发出后清空
using System;
using System.Collections.Generic;
using System.Linq;

namespace EveryAI
{
    internal sealed class Versions
    {
        public static readonly Versions Shared = new Versions();
        class V { public string Field; public string Piece; }

        readonly object lk = new object();
        IntPtr hwnd;
        List<V> items = new List<V>();
        bool hasOriginal;
        int index = -1;

        static string N(string s) => (s ?? "").Replace("\r\n", "\n").Replace("\r", "\n").Trim();

        /// AI 动手前：返回应该被这次结果替换掉的上一段 AI 文字（没有就是 null）
        public string Before(IntPtr h, string field, bool hasSelection)
        {
            lock (lk)
            {
                if (field == null) return null;
                if (h != hwnd || items.Count == 0)
                {
                    hwnd = h; items = new List<V>();
                    hasOriginal = N(field).Length > 0;
                    if (hasOriginal) items.Add(new V { Field = field });
                    index = items.Count - 1;
                    return null;
                }
                if (index >= 0 && N(items[index].Field) != N(field)) { items.Add(new V { Field = field }); index = items.Count - 1; }   // 你手动改过
                if (hasSelection || index < 0) return null;
                var piece = items[index].Piece;
                return piece != null && field.LastIndexOf(piece, StringComparison.Ordinal) >= 0 ? piece : null;
            }
        }

        public void After(IntPtr h, string field, string piece)
        {
            lock (lk)
            {
                if (h != hwnd) { hwnd = h; items = new List<V>(); hasOriginal = false; }
                if (items.Count > 0 && N(items[^1].Field) == N(field)) { index = items.Count - 1; return; }
                items.Add(new V { Field = field, Piece = piece });
                index = items.Count - 1;
            }
        }

        public void Reset() { lock (lk) { items.Clear(); index = -1; hwnd = IntPtr.Zero; hasOriginal = false; } }

        public bool ForegroundMatches { get { var f = Native.GetForegroundWindow(); lock (lk) return items.Count > 1 && f == hwnd; } }
        public void ResetIfForeground() { var f = Native.GetForegroundWindow(); bool m; lock (lk) m = f == hwnd; if (m) Reset(); }

        /// 后台调用：dir = -1 上一版，+1 下一版
        public async void Step(int dir)
        {
            try
            {
                var cur = await TextIO.ReadField(false);
                string target = null, label = null;
                lock (lk)
                {
                    if (index < 0 || index >= items.Count) { }
                    else
                    {
                        if (cur != null && N(cur) != N(items[index].Field) && !items.Any(v => N(v.Field) == N(cur)))
                        { items.Add(new V { Field = cur }); index = items.Count - 1; }
                        int ni = index + dir;
                        if (ni >= 0 && ni < items.Count)
                        {
                            index = ni;
                            target = items[ni].Field;
                            label = T("{0} / 共 {1} 版", hasOriginal && ni == 0 ? T("原文") : T("第 {0} 版", ni + 1), items.Count);
                        }
                    }
                }
                if (target == null) { Engine.Shared.Flash(dir < 0 ? T("已到第一条指令") : T("已经是最新一条"), false); return; }
                await TextIO.WriteField(target);
                Engine.Shared.Flash(label, true);
            }
            catch (Exception e) { Log.W("切换版本出错：" + e.Message); }
        }
    }
}
