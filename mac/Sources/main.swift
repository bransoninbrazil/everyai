// EVERYAI：让每一个输入框都能和 AI 对话（菜单栏 app）
import AppKit
import SwiftUI
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static var settingsWindow: NSWindow?
    private var statusItem: NSStatusItem!
    private var retry: Timer?
    /// 用户同意法律文件之前，什么都不能打开（浏览器回跳、点程序坞图标也一样）
    private static var consented = false

    func applicationDidFinishLaunching(_ n: Notification) {
        // Charter：核对章程；第一次打开（或法律文件更新后）请用户同意，不同意就退出
        guard Charter.adopt() else { return }
        AppDelegate.consented = true
        // Adslot：广告位，由本机 ads.json 总开关控制，没有这个文件就不联网；订阅用户不显示
        Adslot.start(app: Bundle.main.bundleIdentifier ?? Moved.newID,
                     version: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
                     isSubscriber: { CreaDuck.shared.kit.isSubscriber },
                     isBusy: { Engine.shared.isBusy },
                     sign: { Charter.headers })
        // 登记到 CREADUCK-API，程序坞 / ⌘Tab 归纳交给 Induction：装了 CREADUCK-API 按它的档位，没装按自己的「在 Dock 显示」开关
        Induction.adopt(summary: T("在任何输入框里说话，AI 处理后直接写回：翻译、润色、自由提问"), category: "效率",
                        capabilities: ["voice-input", "translate", "polish", "chat"],
                        fallback: { AppDelegate.ownDockPolicy() })
        Induction.gitmefiveURL = AppDelegate.gitmefiveSite
        // 归纳档位变了，设置页里「在 Dock 显示」那一栏跟着刷新
        Induction.addOnChange { _ in Store.shared.objectWillChange.send() }
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        // 菜单栏用设计稿的模板图标（输入框 + 光标），系统自动适配深浅色
        if let url = Bundle.main.url(forResource: "Template-18", withExtension: "png", subdirectory: "UI"), let img = NSImage(contentsOf: url) {
            if let u2 = Bundle.main.url(forResource: "Template-36", withExtension: "png", subdirectory: "UI"),
               let rep2 = NSImage(contentsOf: u2)?.representations.first { rep2.size = NSSize(width: 18, height: 18); img.addRepresentation(rep2) }
            img.size = NSSize(width: 18, height: 18)
            img.isTemplate = true
            statusItem.button?.image = img
        } else {
            statusItem.button?.image = NSImage(systemSymbolName: "text.bubble", accessibilityDescription: "EVERYAI")
        }
        let menu = NSMenu(); menu.delegate = self
        statusItem.menu = menu

        NotificationCenter.default.addObserver(forName: .everyaiLanguageChanged, object: nil, queue: .main) { _ in
            AppDelegate.settingsWindow?.title = T("EVERYAI 设置")
            AppDelegate.buildMainMenu()
        }
        Log.w("—— EVERYAI 启动，触控板 \(Knob.shared.start()) 个，辅助功能=\(AXIsProcessTrusted())")
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
        SpeechRecorder.requestPermissions {}
        Vocab.shared.load()
        // 装了 CREADUCK-API：账号跟着它走。跟完再刷新，免得两边同时换密钥
        Task { @MainActor in
            await CreaDuck.shared.followHub()
            // 每次启动都刷新：中转站改了模型名也能跟上
            let st = Store.shared
            guard st.provider == .relay, st.hasRelayKey else { return }
            await CreaDuck.shared.refresh()
            Log.w("中转站模型：\(st.relayModels)，选用 \(st.relayModel)")
        }
        // 睡眠唤醒、屏幕唤醒后重新接上触控板，检查事件 tap
        let ws = NSWorkspace.shared.notificationCenter
        for n in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            ws.addObserver(forName: n, object: nil, queue: .main) { note in
                Knob.shared.restart(note.name.rawValue)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { InputTap.shared.ensureEnabled() }
            }
        }
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in InputTap.shared.ensureEnabled() }
        if !InputTap.shared.install() {
            // 用户给完辅助功能权限后自动接上，不用重开
            retry = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { t in
                if InputTap.shared.install() { t.invalidate() }
            }
        }
        if !Store.shared.hasKey || !AXIsProcessTrusted() { AppDelegate.openSettings() }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let s = Store.shared
        s.checkSystemLanguage()
        let head = NSMenuItem(title: T("当前档位：{0}", s.slotName(s.slot)), action: nil, keyEquivalent: "")
        head.isEnabled = false
        menu.addItem(head)
        for i in 0..<s.slotCount {
            let it = NSMenuItem(title: "  \(s.slotName(i))", action: #selector(pickSlot(_:)), keyEquivalent: "")
            it.tag = i; it.target = self; it.state = i == s.slot ? .on : .off
            menu.addItem(it)
        }
        menu.addItem(.separator())
        let th = NSMenuItem(title: T("翻译语气"), action: nil, keyEquivalent: ""); th.isEnabled = false
        menu.addItem(th)
        for (i, t) in Tone.allCases.enumerated() {
            let it = NSMenuItem(title: "  \(t.label)", action: #selector(pickTone(_:)), keyEquivalent: "")
            it.tag = i; it.target = self; it.state = t == s.tone ? .on : .off
            menu.addItem(it)
        }
        menu.addItem(.separator())
        if !History.items.isEmpty {
            let h = NSMenuItem(title: T("最近结果（点一下复制）"), action: nil, keyEquivalent: "")
            h.isEnabled = false
            menu.addItem(h)
            for (i, item) in History.items.prefix(8).enumerated() {
                let t = item.output.replacingOccurrences(of: "\n", with: " ")
                let it = NSMenuItem(title: "  [\(item.mode)] \(String(t.prefix(40)))", action: #selector(copyHistory(_:)), keyEquivalent: "")
                it.tag = i; it.target = self
                menu.addItem(it)
            }
            menu.addItem(.separator())
        }
        if !InputTap.shared.active {
            let w = NSMenuItem(title: T("⚠️ 还没有辅助功能权限（点这里去打开）"), action: #selector(openAXAction), keyEquivalent: "")
            w.target = self; menu.addItem(w)
        }
        let set = NSMenuItem(title: T("设置…"), action: #selector(openSettingsAction), keyEquivalent: ",")
        set.target = self; menu.addItem(set)
        let up = NSMenuItem(title: T("检查更新…"), action: #selector(AppDelegate.checkUpdatesFromMenu), keyEquivalent: "")
        up.target = self; menu.addItem(up)
        let ab = NSMenuItem(title: T("关于 EVERYAI"), action: #selector(AppDelegate.showAboutFromMenu), keyEquivalent: "")
        ab.target = self; menu.addItem(ab)
        menu.addItem(NSMenuItem(title: T("退出 EVERYAI"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc private func pickSlot(_ sender: NSMenuItem) { Store.shared.slot = sender.tag; Engine.shared.slot = sender.tag }
    @objc private func pickTone(_ sender: NSMenuItem) { Store.shared.tone = Tone.allCases[sender.tag] }
    @objc private func copyHistory(_ sender: NSMenuItem) {
        guard sender.tag < History.items.count else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(History.items[sender.tag].output, forType: .string)
    }
    @objc private func openSettingsAction() { AppDelegate.openSettings() }
    @objc func openSettingsFromMenu() { AppDelegate.openSettings() }
    @objc func showAboutFromMenu() { MainActor.assumeIsolated { Charter.showAbout() } }
    @objc private func openAXAction() { AppDelegate.openAccessibility() }

    /// 更新只走 gitmefive 商城：装了 CREADUCK-API 就打开它的商城，否则打开 gitmefive 主站。不再有自带的更新渠道
    static let gitmefiveSite: URL? = nil   // TODO: gitmefive 主站地址定下来后填
    @objc func checkUpdatesFromMenu() { MainActor.assumeIsolated { AppDelegate.checkUpdates() } }
    @MainActor static func checkUpdates() {
        // 装了 CREADUCK-API：打开本软件的商城详情页（Induction 1.1.0 起统一走它）
        if Induction.managed { Induction.openUpdate(); return }
        if let u = gitmefiveSite { NSWorkspace.shared.open(u); return }
        let a = NSAlert()
        a.messageText = T("请从 gitmefive 商城更新")
        a.informativeText = T("EVERYAI 只通过 gitmefive 商城更新。安装 CREADUCK-API 后，可以在它的商城里一键更新。")
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }

    static func buildMainMenu() {
        // 没有主菜单的话，设置页里 ⌘V 粘贴 Key 不起作用
        let mainMenu = NSMenu()
        let appItem = NSMenuItem(); let editItem = NSMenuItem()
        mainMenu.addItem(appItem); mainMenu.addItem(editItem)
        let appMenu = NSMenu(title: "EVERYAI")
        appMenu.addItem(withTitle: T("关于 EVERYAI"), action: #selector(AppDelegate.showAboutFromMenu), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: T("设置…"), action: #selector(AppDelegate.openSettingsFromMenu), keyEquivalent: ",")
        appMenu.addItem(withTitle: T("检查更新…"), action: #selector(AppDelegate.checkUpdatesFromMenu), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: T("退出 EVERYAI"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        edit.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        editItem.submenu = edit
        NSApp.mainMenu = mainMenu
    }

    /// 软件自己的设置（没装 CREADUCK-API 时生效）
    static func ownDockPolicy() -> NSApplication.ActivationPolicy {
        Store.shared.showInDock ? .regular : .accessory
    }

    /// 自己的「在 Dock 显示」开关变了：交给 Induction 重新算
    static func applyDockPolicy() {
        MainActor.assumeIsolated { Induction.refresh() }
    }

    /// 启动前先定好程序坞显示，避免闪一下（adopt 之后由 Induction 管）
    static func initialDockPolicy() {
        MainActor.assumeIsolated {
            let collect = Induction.managed ? Induction.level == .collect : ownDockPolicy() == .accessory
            NSApp.setActivationPolicy(collect ? .accessory : .regular)
        }
    }

    /// 程序坞图标右键：归纳选项（装了 CREADUCK-API 时）
    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let m = NSMenu()
        MainActor.assumeIsolated { Induction.dockMenuItems().forEach(m.addItem) }
        if let last = m.items.last, last.isSeparatorItem { m.removeItem(last) }
        return m.items.isEmpty ? nil : m
    }

    static func openSettings() {
        guard consented else { return }
        if settingsWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 720),
                             styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.title = T("EVERYAI 设置")
            w.contentView = NSHostingView(rootView: SettingsView())
            w.isReleasedWhenClosed = false
            w.center()
            settingsWindow = w
        }
        guard let w = settingsWindow else { return }
        // 菜单栏 app 默认不抢前台：先临时置顶，确保窗口出现在最上面
        // 窗口留在别的桌面（Space）时，被浏览器唤起也看不到：让它跟到当前桌面
        w.collectionBehavior.insert(.moveToActiveSpace)
        if w.isMiniaturized { w.deminiaturize(nil) }
        NSApp.unhide(nil)
        NSApp.activate(ignoringOtherApps: true)   // 从浏览器回来时要强制抢到前台
        w.level = .floating
        let reopened = !w.isVisible
        w.makeKeyAndOrderFront(nil)
        if reopened { Task { @MainActor in Adslot.refresh() } }   // 窗口关掉时广告已收起，再打开是同一个页面，要叫一次才会重新出
        w.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { w.level = .normal }
    }

    /// 打开「辅助功能」设置页，同时在访达里选中 EVERYAI，方便拖进列表
    static func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    /// 浏览器授权页的「打开 EVERYAI」按钮（everyai://connected）
    func application(_ application: NSApplication, open urls: [URL]) {
        guard AppDelegate.consented else { return }
        for u in urls where u.scheme == "everyai" {
            Log.w("从浏览器回到 EVERYAI：\(u.host ?? "")")
            AppDelegate.openSettings()
            CreaDuck.shared.handleReturn()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        AppDelegate.openSettings(); return true
    }
}

Moved.run()   // 旧标识的设置先接过来，再读设置
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
AppDelegate.initialDockPolicy()
AppDelegate.buildMainMenu()
app.run()
