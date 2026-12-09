using static EveryAI.L10n;
// 主流程：选档 → 按下录音 → 松开识别 → 按规则交给 AI → 写回输入框（和 Mac 版同一套规则）
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace EveryAI
{
    public enum Trigger { Gesture, Hotkey }
    public enum Phase { Idle, Choosing, Recording, Processing, Done, Failed }

    internal sealed class Engine
    {
        public static readonly Engine Shared = new Engine();

        public Phase Phase { get; private set; } = Phase.Idle;
        public string Message = "";
        public int Slot = Settings.Current.Slot;
        public string Partial = "";
        public float Level;
        public FieldContext Context;
        public Trigger Trigger = Trigger.Gesture;
        public int SelectionCount;
        public int RecordSeconds;

        public event Action Changed;   // 界面刷新

        readonly Recorder recorder = new Recorder();
        Task<FieldContext> contextTask;
        Trigger? pressTrigger;
        IntPtr targetHwnd;
        Timer hideTimer, recTimer;
        bool gestureOn;
        Control ui;   // 主线程

        public static readonly List<(string mode, string output)> History = new List<(string, string)>();

        public void Attach(Control uiThread)
        {
            ui = uiThread;
            recorder.Partial += t => Post(() => { Partial = t; Changed?.Invoke(); });
            recorder.Level += l => Post(() => { Level = l; Changed?.Invoke(); });
            hideTimer = new Timer();
            hideTimer.Tick += (s, e) => { hideTimer.Stop(); if (Phase == Phase.Done || Phase == Phase.Failed) SetPhase(gestureOn ? Phase.Choosing : Phase.Idle); };
            recTimer = new Timer { Interval = 1000 };
            recTimer.Tick += (s, e) =>
            {
                if (Phase != Phase.Recording) { recTimer.Stop(); return; }
                RecordSeconds++; Changed?.Invoke();
                if (RecordSeconds >= Recorder.MaxSeconds && pressTrigger.HasValue) { recTimer.Stop(); Log.W("录满 60 秒，自动结束"); PressEnded(pressTrigger.Value); }
            };
            Touchpad.Shared.GestureBegan += () => Post(GestureBegan);
            Touchpad.Shared.GestureEnded += () => Post(GestureEnded);
            Touchpad.Shared.SlotChanged += s => Post(() => SetSlot(s));
        }

        void Post(Action a) { if (ui != null && ui.IsHandleCreated) ui.BeginInvoke(a); }

        bool Busy => Phase == Phase.Recording || Phase == Phase.Processing;
        void SetPhase(Phase p) { Phase = p; Changed?.Invoke(); }

        // ---------- 五指 ----------
        void GestureBegan()
        {
            gestureOn = true;
            if (Busy) return;
            hideTimer.Stop();
            Trigger = Trigger.Gesture; Slot = Settings.Current.Slot; Partial = "";
            SetPhase(Phase.Choosing);
            var h = Native.GetForegroundWindow();
            TextIO.Run(() => ContextReader.Read(h, false)).ContinueWith(t => { if (t.IsCompletedSuccessfully) Post(() => { if (Phase == Phase.Choosing) { Context = t.Result; Changed?.Invoke(); } }); });
        }

        void SetSlot(int s)
        {
            if (Phase != Phase.Choosing || s == Slot) return;
            Slot = s; Settings.Current.Slot = s; Settings.Current.Save();
            Changed?.Invoke();
        }

        void GestureEnded() { gestureOn = false; if (Phase == Phase.Choosing) SetPhase(Phase.Idle); }

        // ---------- 按下 / 松开（钩子里调用，要快） ----------
        public void PressBegan(Trigger t)
        {
            if (Busy) return;
            hideTimer.Stop();
            if (t == Trigger.Gesture) Touchpad.Shared.Freeze(true);
            pressTrigger = t; Trigger = t;
            Slot = Settings.Current.Slot; Partial = ""; Level = 0; SelectionCount = 0; RecordSeconds = 0;
            if (t == Trigger.Hotkey) Context = null;
            targetHwnd = Native.GetForegroundWindow();
            var h = targetHwnd;
            contextTask = t == Trigger.Hotkey ? Task.FromResult(new FieldContext { Hwnd = h }) : TextIO.Run(() => ContextReader.Read(h, true));
            contextTask.ContinueWith(x => { if (x.IsCompletedSuccessfully) Post(() => { if (Phase == Phase.Recording) { Context = x.Result; SelectionCount = x.Result.SelectedText.Length; Changed?.Invoke(); } }); });
            SetPhase(Phase.Recording);
            recTimer.Start();
            recorder.Start().ContinueWith(x =>
            {
                if (x.IsFaulted) Post(() => { Log.W("录音启动失败：" + x.Exception?.InnerException?.Message); pressTrigger = null; recorder.Cancel(); Fail(x.Exception?.InnerException?.Message ?? "录音失败"); });
            });
        }

        public void PressEnded(Trigger t)
        {
            if (pressTrigger != t || Phase != Phase.Recording) return;
            pressTrigger = null; recTimer.Stop();
            Message = T("正在识别…"); SetPhase(Phase.Processing);
            _ = Finish();
        }

        public void Cancel(Trigger t)
        {
            if (pressTrigger != t || Phase != Phase.Recording) return;
            pressTrigger = null; recTimer.Stop();
            recorder.Cancel();
            SetPhase(Phase.Idle);
        }

        async Task Finish()
        {
            string said;
            try { said = await recorder.Stop(); }
            catch (Exception e) { Log.W("识别出错：" + e.Message); Fail(e.Message); return; }
            Log.W($"识别结果：「{said}」");
            FieldContext ctx;
            try { ctx = await contextTask; } catch { ctx = new FieldContext { Hwnd = targetHwnd }; }
            Context = ctx;
            await Run(said, ctx);
        }

        (string name, string prompt)? FunctionPrompt(int slot, FieldContext ctx)
        {
            if (slot == 0) return WithTone(ctx.Pick.Name, ctx.Pick.Prompt, ctx);
            if (slot >= 1 && slot <= 3) { var m = Settings.Current.Modes[slot - 1]; return WithTone(m.Name, m.Prompt, ctx); }
            return null;
        }
        static (string, string) WithTone(string name, string prompt, FieldContext ctx) =>
            Prompts.IsTranslation(name, prompt) ? (name, prompt + Prompts.ToneText(Settings.Current.Tone, ctx.Scene)) : (name, prompt);

        string Hint()
        {
            var w = Settings.Current.ManualWordList();
            if (w.Count == 0) return "";
            return "\n\n注意：文字来自语音识别，可能把用户常用的人名或专有词听成了同音字。用户常用的词有：" + string.Join("、", w.GetRange(0, Math.Min(w.Count, 80))) + T("。如果原文里有读音相近的词，放在语境里说得通，就改成这些词。");
        }

        async Task Run(string said, FieldContext ctx)
        {
            // 右 Ctrl：纯听写
            if (Trigger == Trigger.Hotkey)
            {
                if (said.Length == 0) { Fail(T("没听到内容")); return; }
                Native.SetForegroundWindow(targetHwnd);
                await TextIO.Insert(said);
                Remember(T("听写"), said);
                Done(T("已写入 · 听写"));
                return;
            }

            string sel = (ctx.SelectedText ?? "").Trim();
            bool hasSel = sel.Length > 0;
            var fieldBefore = await TextIO.ReadField(hasSel);
            var prev = Versions.Shared.Before(targetHwnd, fieldBefore, hasSel);

            string system, user, label;
            if (hasSel)
            {
                if (said.Length == 0)
                {
                    var f = FunctionPrompt(Slot, ctx);
                    if (f == null) { Fail(T("「自由」档要说出你想怎么改")); return; }
                    system = f.Value.prompt + Prompts.OutputRule; user = $"<text>\n{sel}\n</text>"; label = f.Value.name;
                }
                else { system = Prompts.Edit; user = $"指令：{said}\n\n<text>\n{sel}\n</text>"; label = T("按你说的改"); }
            }
            else
            {
                if (said.Length == 0) { Fail(T("没听到内容")); return; }
                var f = FunctionPrompt(Slot, ctx);
                if (f != null) { system = f.Value.prompt + Prompts.OutputRule; user = $"<text>\n{said}\n</text>"; label = f.Value.name; }
                else
                {
                    system = Prompts.Free(ctx.AppName, ctx.Scene); user = said; label = T("自由");
                    if (prev != null) user = $"输入框里现在是上一版内容：\n<text>\n{prev}\n</text>\n\n我的新指令：{said}\n\n如果新指令是在改上一版，就输出改好后的完整内容；如果是个新问题，就只回答新问题。";
                }
            }
            if (!Settings.Current.CanChat) { Fail(T("还没填 AI 的 Key")); Program.OpenSettings(); return; }

            Message = T("{0} 处理中…", label); Changed?.Invoke();
            Log.W($"档位 {Slot}「{label}」选中 {sel.Length} 字");
            try
            {
                var outText = await LLM.Chat(system + Hint(), user);
                Log.W($"输出（{LLM.LastVia}）：{(outText.Length > 80 ? outText.Substring(0, 80) : outText)}");
                if (hasSel && outText.Trim() == sel) { Fail(T("AI 没改动选中的文字，换个说法再试试")); return; }
                Native.SetForegroundWindow(targetHwnd);
                string fieldAfter = await TextIO.Run(() =>
                {
                    int i = (prev != null && fieldBefore != null) ? fieldBefore.LastIndexOf(prev, StringComparison.Ordinal) : -1;
                    if (i >= 0) TextIO.WriteFieldSync(fieldBefore.Substring(0, i) + outText + fieldBefore.Substring(i + prev.Length));
                    else TextIO.InsertSync(outText);
                    System.Threading.Thread.Sleep(250);
                    return TextIO.ReadFieldSync(false);
                });
                if (fieldAfter != null) Versions.Shared.After(targetHwnd, fieldAfter, outText);
                Remember(label, outText);
                Done(T("已写入 · {0} · {1}", label, LLM.LastVia));
            }
            catch (Exception e) { Log.W("AI 出错：" + e.Message); Fail(e.Message); }
        }

        void Remember(string mode, string output)
        {
            History.Insert(0, (mode, output));
            if (History.Count > 20) History.RemoveAt(History.Count - 1);
        }

        void Done(string m) => Show(Phase.Done, m, 1200);
        void Fail(string m) => Show(Phase.Failed, m, 2500);
        void Show(Phase p, string m, int ms)
        {
            Post(() =>
            {
                Touchpad.Shared.Freeze(false);
                Message = m; SetPhase(p);
                hideTimer.Stop(); hideTimer.Interval = ms; hideTimer.Start();
            });
        }

        /// 版本切换的提示（任意线程）
        public void Flash(string m, bool ok) => Post(() => { if (Busy) return; Trigger = Trigger.Hotkey; Show(ok ? Phase.Done : Phase.Failed, m, 1200); });
    }
}
