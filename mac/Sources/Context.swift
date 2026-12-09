// 读当前输入框：哪个 app、什么类型的框、选中了什么、聊天上文是什么语言；以及把结果写回去
import AppKit
import ApplicationServices
import NaturalLanguage

struct SmartPick {
    var name: String     // 显示在旋钮上，例如「译成葡萄牙语」
    var prompt: String
    var reason: String   // 例如「WhatsApp · 对方在说葡萄牙语」
}

struct FieldContext {
    var appName = ""
    var bundleID = ""
    var pid: pid_t = 0
    var role = ""
    var selectedText = ""
    var pageURL: URL?
    var isAddressBar = false
    var scene = "普通输入框"
    var pick = SmartPick(name: T("润色"), prompt: Prompts.polish, reason: T("普通输入框"))
}

enum AX {
    static func attr(_ e: AXUIElement, _ a: String) -> AnyObject? {
        var v: AnyObject?
        return AXUIElementCopyAttributeValue(e, a as CFString, &v) == .success ? v : nil
    }
    static func str(_ e: AXUIElement, _ a: String) -> String? { attr(e, a) as? String }
    static func elem(_ e: AXUIElement, _ a: String) -> AXUIElement? {
        guard let v = attr(e, a), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
        return (v as! AXUIElement)
    }
    static func children(_ e: AXUIElement) -> [AXUIElement] {
        guard let arr = attr(e, kAXChildrenAttribute) as? [AnyObject] else { return [] }
        return arr.compactMap { CFGetTypeID($0) == AXUIElementGetTypeID() ? ($0 as! AXUIElement) : nil }
    }
}

enum Scenes {
    static let browsers: Set<String> = ["com.apple.Safari", "com.google.Chrome", "company.thebrowser.Browser",
        "com.microsoft.edgemac", "org.mozilla.firefox", "com.brave.Browser", "com.citrolabs.ego.lite",
        "com.operasoftware.Opera", "com.vivaldi.Vivaldi"]
    static let aiApps: Set<String> = ["com.anthropic.claudefordesktop", "com.openai.chat", "com.openai.codex",
        "com.bot.neotix.doubao", "com.deepseek.dsh", "com.anysphere.sand"]
    static let aiHosts = ["claude.ai", "chatgpt.com", "chat.openai.com", "chat.deepseek.com", "doubao.com",
        "gemini.google.com", "aistudio.google.com", "grok.com", "kimi.com", "kimi.moonshot.cn", "yuanbao.tencent.com",
        "tongyi.aliyun.com", "qianwen", "perplexity.ai", "poe.com", "openrouter.ai"]
    static let mailApps: Set<String> = ["com.apple.mail", "com.microsoft.Outlook", "com.alibaba.alimail.store.catalyst2",
        "com.readdle.smartemail-Mac", "com.google.Gmail"]
    static let mailHosts = ["mail.google.com", "outlook.live.com", "outlook.office.com", "outlook.office365.com",
        "mail.qq.com", "exmail.qq.com", "mail.163.com", "mail.126.com", "qiye.aliyun.com", "mail.aliyun.com", "mail.yahoo.com"]
    static let chatApps: Set<String> = ["com.tencent.xinWeChat", "net.whatsapp.WhatsApp", "com.apple.MobileSMS",
        "com.tencent.qq", "com.bytedance.macos.feishu", "com.larksuite.larkApp", "com.electron.lark",
        "com.tinyspeck.slackmacgap", "ru.keepcoder.Telegram", "org.telegram.desktop", "com.microsoft.teams2",
        "com.vng.zalo", "com.huawei.cloud.welink", "com.hnc.Discord", "com.alibaba.DingTalkMac", "jp.naver.line.mac"]
    static let chatHosts = ["web.whatsapp.com", "web.telegram.org", "app.slack.com", "discord.com", "messenger.com",
        "wx.qq.com", "web.wechat.com", "teams.microsoft.com", "feishu.cn/messenger", "larksuite.com/messenger", "chat.zalo.me"]

    static func hostMatch(_ url: URL?, _ list: [String]) -> Bool {
        guard let u = url?.absoluteString.lowercased() else { return false }
        return list.contains { u.contains($0) }
    }
}

enum ContextReader {
    /// 读取当前焦点输入框的上下文（可在后台线程调用）
    static func read(app: NSRunningApplication?, withSelection: Bool, withChatLanguage: Bool = true) -> FieldContext {
        var c = FieldContext()
        guard let app else { return c }
        c.appName = app.localizedName ?? ""
        c.bundleID = app.bundleIdentifier ?? ""
        c.pid = app.processIdentifier

        let appEl = AXUIElementCreateApplication(c.pid)
        AXUIElementSetMessagingTimeout(appEl, 0.4)
        var focused = AX.elem(appEl, kAXFocusedUIElementAttribute)
        if focused == nil {
            // Electron 类应用要先打开无障碍树
            AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)
            focused = AX.elem(appEl, kAXFocusedUIElementAttribute)
        }

        if let f = focused {
            c.role = AX.str(f, kAXRoleAttribute) ?? ""
            // 往上找网页区域：拿网址，也顺便判断是不是地址栏
            var node: AXUIElement? = f
            var inWeb = false
            for _ in 0..<40 {
                guard let n = node else { break }
                if AX.str(n, kAXRoleAttribute) == "AXWebArea" {
                    inWeb = true
                    c.pageURL = AX.attr(n, kAXURLAttribute) as? URL
                    break
                }
                node = AX.elem(n, kAXParentAttribute)
            }
            if Scenes.browsers.contains(c.bundleID) {
                if !inWeb && ["AXTextField", "AXComboBox", "AXSearchField"].contains(c.role) {
                    c.isAddressBar = true
                }
                if c.pageURL == nil, let win = AX.elem(appEl, kAXFocusedWindowAttribute) {
                    c.pageURL = findWebURL(win)
                }
            }
            if withSelection {
                if let s = AX.str(f, kAXSelectedTextAttribute) {
                    c.selectedText = s
                } else if let s = copySelection() {
                    c.selectedText = s
                }
            }
        } else if withSelection, let s = copySelection() {
            c.selectedText = s
        }

        classify(&c, appEl: appEl, focused: focused, withChatLanguage: withChatLanguage)
        return c
    }

    private static func findWebURL(_ root: AXUIElement) -> URL? {
        var queue = [root]; var seen = 0
        while !queue.isEmpty && seen < 300 {
            let n = queue.removeFirst(); seen += 1
            if AX.str(n, kAXRoleAttribute) == "AXWebArea" { return AX.attr(n, kAXURLAttribute) as? URL }
            queue.append(contentsOf: AX.children(n))
        }
        return nil
    }

    private static func classify(_ c: inout FieldContext, appEl: AXUIElement, focused: AXUIElement?, withChatLanguage: Bool) {
        let name = c.appName
        if c.isAddressBar {
            c.scene = "浏览器地址栏"
            c.pick = SmartPick(name: T("输入网址"), prompt: Prompts.url, reason: T("{0} · 地址栏", name))
            return
        }
        let host = c.pageURL?.host ?? ""
        let where_ = host.isEmpty ? name : "\(name) · \(host)"
        if Scenes.aiApps.contains(c.bundleID) || Scenes.hostMatch(c.pageURL, Scenes.aiHosts) {
            c.scene = "和 AI 对话的输入框"
            c.pick = SmartPick(name: T("优化 Prompt"), prompt: Prompts.prompt, reason: T("{0} · AI 对话", where_))
            return
        }
        if Scenes.mailApps.contains(c.bundleID) || Scenes.hostMatch(c.pageURL, Scenes.mailHosts) {
            c.scene = "写邮件"
            c.pick = SmartPick(name: T("写成邮件"), prompt: Prompts.email, reason: T("{0} · 邮件", where_))
            return
        }
        if Scenes.chatApps.contains(c.bundleID) || Scenes.hostMatch(c.pageURL, Scenes.chatHosts) {
            c.scene = "聊天窗口"
            guard withChatLanguage, let win = AX.elem(appEl, kAXFocusedWindowAttribute),
                  let lang = chatLanguage(win, exclude: focused) else {
                c.pick = SmartPick(name: T("润色"), prompt: Prompts.polish, reason: T("{0} · 聊天", where_))
                return
            }
            // 对方说的就是你的母语 → 润色；否则译成对方的语言
            if lang == L10n.nativeName(forSpeech: Store.shared.speechLocale) {
                c.pick = SmartPick(name: T("润色"), prompt: Prompts.polish, reason: T("{0} · 对方说{1}", where_, T(lang)))
            } else {
                c.pick = SmartPick(name: T("译成{0}", T(lang)), prompt: Prompts.translate(to: lang), reason: T("{0} · 对方在说{1}", where_, T(lang)))
            }
            return
        }
        c.scene = "普通输入框"
        c.pick = SmartPick(name: T("润色"), prompt: Prompts.polish, reason: where_)
    }

    static let langNames: [NLLanguage: String] = [
        .simplifiedChinese: "中文", .traditionalChinese: "中文", .english: "英语", .portuguese: "葡萄牙语",
        .spanish: "西班牙语", .japanese: "日语", .korean: "韩语", .french: "法语", .german: "德语",
        .italian: "意大利语", .russian: "俄语", .vietnamese: "越南语", .thai: "泰语", .indonesian: "印尼语",
        .arabic: "阿拉伯语", .dutch: "荷兰语", .turkish: "土耳其语",
    ]

    /// 读窗口里最近的聊天文字，判断主要语言（全在本机完成）
    static func chatLanguage(_ win: AXUIElement, exclude: AXUIElement?) -> String? {
        var texts: [String] = []
        var stack: [AXUIElement] = [win]
        var visited = 0
        let deadline = Date().addingTimeInterval(0.5)
        while let n = stack.popLast(), visited < 2500, Date() < deadline {
            visited += 1
            if let ex = exclude, CFEqual(n, ex) { continue }
            let role = AX.str(n, kAXRoleAttribute) ?? ""
            if role == "AXStaticText" || role == "AXTextArea" || role == "AXCell" || role == "AXGroup" {
                for a in [kAXValueAttribute, kAXDescriptionAttribute] {
                    if let s = AX.str(n, a)?.trimmingCharacters(in: .whitespacesAndNewlines), s.count >= 4 {
                        texts.append(s); break
                    }
                }
            }
            // 倒序压栈，保证按界面顺序遍历
            stack.append(contentsOf: AX.children(n).reversed())
        }
        // 只看最近的 30 段
        var weights: [String: Double] = [:]
        for t in texts.suffix(30) {
            let r = NLLanguageRecognizer(); r.processString(t)
            guard let (lang, p) = r.languageHypotheses(withMaximum: 1).first, p > 0.6,
                  let name = langNames[lang] else { continue }
            weights[name, default: 0] += Double(min(t.count, 200)) * p
        }
        guard let best = weights.max(by: { $0.value < $1.value }), best.value >= 12 else { return nil }
        return best.key
    }

    // MARK: 剪贴板

    static func snapshot() -> [[NSPasteboard.PasteboardType: Data]] {
        (NSPasteboard.general.pasteboardItems ?? []).map { item in
            var d: [NSPasteboard.PasteboardType: Data] = [:]
            for t in item.types { if let v = item.data(forType: t) { d[t] = v } }
            return d
        }
    }
    static func restore(_ snap: [[NSPasteboard.PasteboardType: Data]]) {
        let pb = NSPasteboard.general
        pb.clearContents()
        let items = snap.map { d -> NSPasteboardItem in
            let it = NSPasteboardItem()
            for (t, v) in d { it.setData(v, forType: t) }
            return it
        }
        if !items.isEmpty { pb.writeObjects(items) }
    }

    static func postKey(_ code: CGKeyCode, cmd: Bool = true) {
        postKey(code, flags: cmd ? .maskCommand : [])
    }

    static func postKey(_ code: CGKeyCode, flags: CGEventFlags) {
        // privateState：不叠加用户此刻按着的修饰键（比如按着右 ⌘ 时模拟 ⇧←）
        let src = CGEventSource(stateID: .privateState)
        let down = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: true)
        let up = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: false)
        down?.flags = flags; up?.flags = flags
        // 打标记，让自己的事件 tap 认出来跳过
        down?.setIntegerValueField(.eventSourceUserData, value: 0x45564149)
        up?.setIntegerValueField(.eventSourceUserData, value: 0x45564149)
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    static func focusedElement() -> AXUIElement? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        let el = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(el, 0.4)
        return AX.elem(el, kAXFocusedUIElementAttribute)
    }

    private static func norm(_ s: String) -> String {
        s.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 把光标前面刚写进去的这段文字选中（为了替换它）。必须在后台线程调用。
    static func selectBack(_ text: String) -> Bool {
        // 1. 无障碍接口：直接设选区，不动键盘
        if let f = focusedElement(), let rv = AX.attr(f, kAXSelectedTextRangeAttribute),
           CFGetTypeID(rv) == AXValueGetTypeID() {
            var r = CFRange()
            AXValueGetValue(rv as! AXValue, .cfRange, &r)
            let n = text.utf16.count
            if r.length == 0 && r.location >= n {
                var nr = CFRange(location: r.location - n, length: n)
                if let v = AXValueCreate(.cfRange, &nr) {
                    var out: AnyObject?
                    if AXUIElementCopyParameterizedAttributeValue(f, kAXStringForRangeParameterizedAttribute as CFString, v, &out) == .success,
                       let str = out as? String, norm(str) == norm(text),
                       AXUIElementSetAttributeValue(f, kAXSelectedTextRangeAttribute as CFString, v) == .success {
                        usleep(40_000)
                        if let sel = AX.str(f, kAXSelectedTextAttribute), norm(sel) == norm(text) { return true }
                    }
                }
            }
        }
        // 2. 退路：模拟 ⇧← 一个字一个字往回选，再核对选中的是不是这段
        let n = text.count
        guard n > 0, n <= 3000 else { return false }
        for _ in 0..<n { postKey(123, flags: .maskShift) }
        usleep(UInt32(min(600_000, 60_000 + n * 1_500)))
        var got: String?
        if let f = focusedElement(), let sel = AX.str(f, kAXSelectedTextAttribute), !sel.isEmpty { got = sel }
        if got == nil { got = copySelection() }
        if let g = got, norm(g) == norm(text) { return true }
        postKey(124, flags: [])   // → 取消选择，光标回到原处
        return false
    }

    // MARK: 剪贴板借用：连续操作只记一份用户原来的剪贴板，最后一次操作 0.8 秒后再还原

    private static let pbLock = NSLock()
    private static var savedClipboard: [[NSPasteboard.PasteboardType: Data]]?
    private static var pbGen = 0
    private static var expectedCount = 0

    private static func borrowPB() -> Int {
        pbLock.withLock {
            if savedClipboard == nil { savedClipboard = snapshot() }
            pbGen += 1
            return pbGen
        }
    }
    private static func returnPB(_ gen: Int) {
        let pb = NSPasteboard.general
        pbLock.withLock { expectedCount = pb.changeCount }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            pbLock.withLock {
                guard gen == pbGen, let snap = savedClipboard else { return }
                if pb.changeCount == expectedCount { restore(snap) }   // 中途用户自己复制了别的就不动
                savedClipboard = nil
            }
        }
    }

    /// 读不到选区时的退路：模拟 ⌘C 读出来（剪贴板稍后还原）
    static func copySelection() -> String? {
        let pb = NSPasteboard.general
        let gen = borrowPB()
        let before = pb.changeCount
        postKey(8)   // C
        var got: String?
        for _ in 0..<12 {
            usleep(25_000)
            if pb.changeCount != before { got = pb.string(forType: .string); break }
        }
        returnPB(gen)
        return got
    }

    /// 写进当前输入框：放进剪贴板再 ⌘V（有选中就会覆盖选中）
    static func insert(_ text: String) {
        let pb = NSPasteboard.general
        let gen = borrowPB()
        pb.clearContents()
        pb.setString(text, forType: .string)
        pb.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.TransientType"))
        postKey(9)   // V
        returnPB(gen)
    }

    /// 读整个输入框的文字（后台线程）：优先无障碍接口，读不到就 ⌘A ⌘C 再把光标放回末尾
    static func readField(keepSelection: Bool = false) -> String? {
        if let f = focusedElement() {
            let role = AX.str(f, kAXRoleAttribute) ?? ""
            if role != "AXWebArea", let v = AX.str(f, kAXValueAttribute) { return v }
        }
        if keepSelection { return nil }   // ⌘A 会弄丢用户的选区
        postKey(0)   // ⌘A
        usleep(60_000)
        let s = copySelection()
        postKey(124, flags: [])   // →
        usleep(30_000)
        return s ?? ""
    }

    /// 把整个输入框换成这段文字（后台线程）
    static func writeField(_ text: String) {
        postKey(0)   // ⌘A
        usleep(60_000)
        if text.isEmpty { postKey(51, flags: []) } else { insert(text) }
    }
}
