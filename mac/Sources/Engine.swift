// 主流程：选档 → 按下录音 → 松开识别 → 按规则交给 AI → 写回输入框
import AppKit
import Foundation

enum Trigger { case gesture, hotkey }

final class Engine: ObservableObject {
    static let shared = Engine()

    enum Phase: Equatable { case idle, choosing, recording, processing(String), done(String), failed(String) }

    @Published var phase: Phase = .idle { didSet { Overlay.shared.sync() } }
    @Published var slot: Int = Store.shared.slot
    @Published var partial = ""
    @Published var level: Float = 0
    @Published var context: FieldContext?
    @Published var trigger: Trigger = .gesture
    @Published var selectionCount = 0
    @Published var recordSeconds = 0
    private var recordTimer: Timer?

    private let recorder = SpeechRecorder()
    private var contextTask: Task<FieldContext, Never>?
    private var pressTrigger: Trigger?
    private var targetApp: NSRunningApplication?
    private var hideWork: DispatchWorkItem?
    private var gestureOn = false

    private init() {
        recorder.onPartial = { t in DispatchQueue.main.async { Engine.shared.partial = t } }
        recorder.onLevel = { l in DispatchQueue.main.async { Engine.shared.level = l } }
    }

    private var busy: Bool {
        if case .processing = phase { return true }
        return phase == .recording
    }

    // MARK: 五指手势

    func gestureBegan() {
        gestureOn = true
        guard !busy else { return }
        hideWork?.cancel()
        trigger = .gesture
        slot = Store.shared.slot
        partial = ""
        phase = .choosing
        // 预先判断场景，转到「智能推荐」时就能显示推荐什么
        let app = NSWorkspace.shared.frontmostApplication
        Task.detached(priority: .userInitiated) {
            let c = ContextReader.read(app: app, withSelection: false)
            await MainActor.run { if Engine.shared.phase == .choosing { Engine.shared.context = c } }
        }
    }

    func setSlot(_ s: Int) {
        guard phase == .choosing, s != slot else { return }
        slot = s
        Store.shared.slot = s
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func gestureEnded() {
        gestureOn = false
        if phase == .choosing { phase = .idle }
    }

    // MARK: 按下 / 松开

    func pressBegan(_ t: Trigger) {
        Log.w("开始录音请求 \(t) 麦克风=\(SpeechRecorder.micOK) 语音识别=\(SpeechRecorder.speechOK) busy=\(busy)")
        guard !busy else { return }
        guard SpeechRecorder.micOK, SpeechRecorder.speechOK else {
            trigger = t; fail(T("还没给麦克风或语音识别权限，去设置里看看")); return
        }
        hideWork?.cancel()
        if t == .gesture { Knob.shared.freeze(true) }
        pressTrigger = t
        trigger = t
        slot = Store.shared.slot
        partial = ""; level = 0; selectionCount = 0
        if t == .hotkey { context = nil }
        let app = NSWorkspace.shared.frontmostApplication
        targetApp = app
        // 快捷键只做听写：不读选区、不判断场景
        let dictation = t == .hotkey
        let task = Task.detached(priority: .userInitiated) {
            dictation ? FieldContext() : ContextReader.read(app: app, withSelection: true)
        }
        contextTask = task
        Task { @MainActor in
            let c = await task.value
            if self.phase == .recording { self.context = c; self.selectionCount = c.selectedText.count }
        }
        phase = .recording
        recordSeconds = 0
        recordTimer?.invalidate()
        recordTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] tm in
            guard let self, self.phase == .recording else { tm.invalidate(); return }
            self.recordSeconds += 1
            if Double(self.recordSeconds) >= SpeechRecorder.maxSeconds, let t = self.pressTrigger {
                tm.invalidate()
                Log.w("录满 60 秒，自动结束")
                self.pressEnded(t)
            }
        }
        do { try recorder.start(locale: Store.shared.speechLocale) }
        catch { Log.w("录音启动失败：\(error)"); pressTrigger = nil; fail(error.localizedDescription) }
    }

    func pressEnded(_ t: Trigger) {
        guard pressTrigger == t, phase == .recording else { return }
        pressTrigger = nil
        phase = .processing(T("正在识别…"))
        Task { @MainActor in
            let raw = await self.recorder.stop()
            let said = Vocab.shared.autocorrect(raw)
            Log.w("识别结果：「\(raw)」" + (said == raw ? "" : " → 「\(said)」"))
            let ctx = await self.contextTask?.value ?? FieldContext()
            self.context = ctx
            await self.run(said: said, ctx: ctx)
        }
    }

    func cancel(_ t: Trigger) {
        guard pressTrigger == t, phase == .recording else { return }
        pressTrigger = nil
        recorder.cancel()
        phase = .idle
    }

    // MARK: 规则

    private func functionPrompt(_ slot: Int, _ ctx: FieldContext) -> (name: String, prompt: String)? {
        switch slot {
        case 0: return withTone(ctx.pick.name, ctx.pick.prompt, ctx)
        case 1...3: let m = Store.shared.modes[slot - 1]; return withTone(m.name, m.prompt, ctx)
        default: return nil
        }
    }

    private func withTone(_ name: String, _ prompt: String, _ ctx: FieldContext) -> (name: String, prompt: String) {
        guard Prompts.isTranslation(name, prompt) else { return (name, prompt) }
        return (name, prompt + Prompts.tone(Store.shared.tone, scene: ctx.scene))
    }

    @MainActor
    private func run(said: String, ctx: FieldContext) async {
        if trigger == .hotkey {
            // 右 ⌘ / 右 ⌥：纯听写，原话直接写进输入框
            guard !said.isEmpty else { fail(T("没听到内容")); return }
            refocusTarget()
            try? await Task.sleep(nanoseconds: 60_000_000)
            ContextReader.insert(said)
            History.add(mode: T("听写"), said: said, selection: "", output: said, app: ctx.appName)
            Log.w("听写写入：\(said.prefix(80))")
            finish(.done(T("已写入 · 听写")), after: 0.8)
            return
        }
        let sel = ctx.selectedText.trimmingCharacters(in: .whitespacesAndNewlines)
        // 没选中文字、这个 app 里刚写过一版：新结果替换那一版，不接在后面
        // 先记下输入框现在的样子；没选中且上一版 AI 文字还在框里，这次结果就替换它
        let pid = ctx.pid
        let hasSel = !sel.isEmpty
        let fieldBefore = await Task.detached(priority: .userInitiated) { ContextReader.readField(keepSelection: hasSel) }.value
        let prev = Versions.shared.before(pid: pid, field: fieldBefore, hasSelection: hasSel)
        let system: String, label: String
        var user: String

        if !sel.isEmpty {
            if said.isEmpty {
                // 选中 + 单击不说话：按当前档位直接处理选中文字
                guard let f = functionPrompt(slot, ctx) else { fail(T("「自由」档要说出你想怎么改")); return }
                system = f.prompt + Prompts.outputRule; user = "<text>\n\(sel)\n</text>"; label = f.name
            } else {
                // 选中 + 说话：说的话就是指令
                system = Prompts.edit
                user = "指令：\(said)\n\n<text>\n\(sel)\n</text>"
                label = T("按你说的改")
            }
        } else {
            guard !said.isEmpty else { fail(T("没听到内容")); return }
            if let f = functionPrompt(slot, ctx) {
                // 功能档：说的整句话都是要处理的内容
                system = f.prompt + Prompts.outputRule; user = "<text>\n\(said)\n</text>"; label = f.name
            } else {
                // 自由档：说的话就是给 AI 的指令
                system = Prompts.free(app: ctx.appName, scene: ctx.scene); user = said; label = T("自由")
                if let p = prev {
                    user = "输入框里现在是上一版内容：\n<text>\n\(p)\n</text>\n\n我的新指令：\(said)\n\n如果新指令是在改上一版，就输出改好后的完整内容；如果是个新问题，就只回答新问题。"
                }
            }
        }

        guard Store.shared.canChat else { fail(T("还没填 API Key")); AppDelegate.openSettings(); return }
        phase = .processing(T("{0} 处理中…", label))
        do {
            Log.w("档位 \(slot)「\(label)」选中 \(sel.count) 字")
            let hint = Vocab.shared.hint(for: said) ?? ""
            if !hint.isEmpty { Log.w("词库提示：\(hint.suffix(120))") }
            let out = try await LLM.chat(system: system + hint, user: user)
            Log.w("输出（\(LLM.lastVia)）：\(out.prefix(80))")
            if !sel.isEmpty && out.trimmingCharacters(in: .whitespacesAndNewlines) == sel {
                fail(T("AI 没改动选中的文字，换个说法再试试")); return
            }
            if refocusTarget() { try? await Task.sleep(nanoseconds: 200_000_000) }
            let fieldAfter: String? = await Task.detached(priority: .userInitiated) { () -> String? in
                if let p = prev, let b = fieldBefore, let r = b.range(of: p, options: .backwards) {
                    // 整框替换：把上一版 AI 文字换成这次的结果，框里其他内容不动
                    let new = b.replacingCharacters(in: r, with: out)
                    ContextReader.writeField(new)
                    Log.w("替换上一版 AI 文字")
                } else {
                    ContextReader.insert(out)   // 有选中就覆盖选中，没有就插在光标处
                }
                usleep(250_000)
                return ContextReader.readField()
            }.value
            if let f = fieldAfter { Versions.shared.after(pid: pid, field: f, piece: out) }
            History.add(mode: label, said: said, selection: sel, output: out, app: ctx.appName)
            finish(.done(T("已写入 · {0} · {1}", label, LLM.lastVia)), after: 1.2)
        } catch {
            Log.w("AI 出错：\(error)")
            fail(error.localizedDescription)
        }
    }

    @discardableResult
    private func refocusTarget() -> Bool {
        guard let app = targetApp, NSWorkspace.shared.frontmostApplication?.processIdentifier != app.processIdentifier else { return false }
        app.activate()
        return true
    }

    /// 版本切换的提示（任意线程）
    func flashAsync(_ msg: String, ok: Bool) {
        DispatchQueue.main.async {
            guard !self.busy else { return }
            self.trigger = .hotkey
            self.finish(ok ? .done(msg) : .failed(msg), after: 1.2)
        }
    }

    private func fail(_ msg: String) { finish(.failed(msg), after: 2.5) }

    private func finish(_ p: Phase, after: Double) {
        Knob.shared.freeze(false)
        phase = p
        hideWork?.cancel()
        let w = DispatchWorkItem { [weak self] in
            guard let self else { return }
            if case .done = self.phase { self.phase = self.gestureOn ? .choosing : .idle }
            else if case .failed = self.phase { self.phase = self.gestureOn ? .choosing : .idle }
        }
        hideWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + after, execute: w)
    }
}

// 最近 20 条，存内存里，菜单栏可以看、可以复制
enum History {
    struct Item { var date = Date(); var mode: String; var said: String; var selection: String; var output: String; var app: String }
    static var items: [Item] = []
    static func add(mode: String, said: String, selection: String, output: String, app: String) {
        items.insert(Item(mode: mode, said: said, selection: selection, output: output, app: app), at: 0)
        if items.count > 20 { items.removeLast() }
    }
}

// 调试日志：~/Library/Logs/EVERYAI.log
enum Log {
    static let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/EVERYAI.log")
    static let q = DispatchQueue(label: "everyai.log")
    static func w(_ s: String) {
        let f = DateFormatter(); f.dateFormat = "MM-dd HH:mm:ss.SSS"
        let line = "\(f.string(from: Date())) \(s)\n"
        q.async {
            if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); try? h.close() }
            else { try? line.write(to: url, atomically: true, encoding: .utf8) }
        }
    }
}
