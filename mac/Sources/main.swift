// EVERYAI：让每一个输入框都能和 AI 对话（菜单栏 app）
import AppKit
import SwiftUI
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static var settingsWindow: NSWindow?
    private var statusItem: NSStatusItem!
    private var retry: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = NSImage(systemSymbolName: "text.bubble", accessibilityDescription: "EVERYAI")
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
        let head = NSMenuItem(title: T("当前档位：{0}", s.slotName(s.slot)), action: nil, keyEquivalent: "")
        head.isEnabled = false
        menu.addItem(head)
        for i in 0..<Store.slotCount {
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
    @objc private func openAXAction() { AppDelegate.openAccessibility() }

    static func buildMainMenu() {
        // 没有主菜单的话，设置页里 ⌘V 粘贴 Key 不起作用
        let mainMenu = NSMenu()
        let appItem = NSMenuItem(); let editItem = NSMenuItem()
        mainMenu.addItem(appItem); mainMenu.addItem(editItem)
        let appMenu = NSMenu(title: "EVERYAI")
        appMenu.addItem(withTitle: T("设置…"), action: #selector(AppDelegate.openSettingsFromMenu), keyEquivalent: ",")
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

    static func applyDockPolicy() {
        NSApp.setActivationPolicy(Store.shared.showInDock ? .regular : .accessory)
    }

    static func openSettings() {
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
        if #available(macOS 14.0, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        w.level = .floating
        w.makeKeyAndOrderFront(nil)
        w.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { w.level = .normal }
    }

    /// 打开「辅助功能」设置页，同时在访达里选中 EVERYAI，方便拖进列表
    static func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        AppDelegate.openSettings(); return true
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(Store.shared.showInDock ? .regular : .accessory)
AppDelegate.buildMainMenu()
app.run()
