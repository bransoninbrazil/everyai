// 设置页
import SwiftUI
import ApplicationServices

struct SettingsView: View {
    @ObservedObject var s = Store.shared
    @ObservedObject private var m = SettingsModel.shared
    @ObservedObject private var v = Vocab.shared

    var body: some View {
        Form {
            Section {
                HStack(spacing: 14) {
                    Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("EVERYAI").font(.title2.bold())
                        Text(T("让每一个输入框，都能和 AI 对话")).foregroundStyle(.secondary)
                    }
                }
            }

            Section(T("界面语言")) {
                Picker(T("界面语言"), selection: $s.uiLanguage) {
                    Text(T("跟随系统")).tag("system")
                    ForEach(L10n.languages, id: \.code) { Text($0.name).tag($0.code) }
                }
            }

            Section(T("权限")) {
                permRow(T("辅助功能"), ok: m.perms.ax, note: m.perms.ax ? T("读选中文字、把结果写进输入框、接管五指按下")
                        : T("列表里有 EVERYAI 但这里还是没打开？先用「−」删掉它，再点「+」从「应用程序」加回来")) {
                    AppDelegate.openAccessibility()
                }
                permRow(T("麦克风"), ok: m.perms.mic, note: T("听你说话")) {
                    open("x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")
                }
                permRow(T("语音识别"), ok: m.perms.speech, note: T("本机把语音转成文字")) {
                    open("x-apple.systempreferences:com.apple.preference.security?Privacy_SpeechRecognition")
                }
            }

            Section(T("AI 服务")) {
                Picker(T("用哪个"), selection: $s.provider) {
                    ForEach(Provider.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                if s.provider == .openrouter {
                    HStack {
                        SecureField(s.hasORKey ? T("OpenRouter Key 已填好，想换就贴新的") : T("粘贴你的 OpenRouter Key"), text: $m.orKeyInput)
                        Button(T("保存")) { s.setORKey(m.orKeyInput); m.orKeyInput = "" }.disabled(m.orKeyInput.isEmpty)
                    }
                    Picker(T("免费模型"), selection: $s.orModel) {
                        ForEach(Store.freeModels, id: \.self) { Text($0).tag($0) }
                        if !Store.freeModels.contains(s.orModel) { Text(s.orModel).tag(s.orModel) }
                    }
                    TextField(T("或者自己填模型名（以 :free 结尾）"), text: $s.orModel)
                    Text(T("免费模型有每日次数限制，高峰期可能慢；出错或限流时自动换 DeepSeek（下面的 Key 要填着）。有些免费模型会记录输入，敏感内容建议切回 DeepSeek。"))
                        .font(.caption).foregroundStyle(.secondary)
                }
                HStack {
                    SecureField(s.hasKey ? T("DeepSeek Key 已填好，想换就贴新的") : T("粘贴你的 DeepSeek API Key"), text: $m.keyInput)
                    Button(T("保存")) { s.setAPIKey(m.keyInput); m.keyInput = "" }.disabled(m.keyInput.isEmpty)
                }
                TextField(T("DeepSeek 接口地址"), text: $s.baseURL)
                TextField(T("DeepSeek 模型"), text: $s.model)
                HStack {
                    Button(m.testing ? T("测试中…") : T("测试一下")) { test() }.disabled(m.testing || !s.canChat)
                    Text(m.testResult).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
            }

            Section(T("旋钮档位（从左到右）")) {
                fixedRow(0, T("智能推荐"), T("按你点进的输入框自动选：聊天看对方语言翻译或润色，AI 对话优化 Prompt，地址栏输入网址，邮件整理格式"))
                ForEach(0..<3, id: \.self) { i in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: SlotStyle.icons[i + 1]).foregroundStyle(SlotStyle.colors[i + 1])
                            TextField(T("档位名称"), text: $s.modes[i].name).textFieldStyle(.roundedBorder).frame(maxWidth: 180)
                        }
                        TextEditor(text: $s.modes[i].prompt)
                            .font(.callout).frame(height: 54)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                    }
                    .padding(.vertical, 4)
                }
                fixedRow(4, T("自由"), T("没选中时，说的话就是给 AI 的指令，生成内容插到光标处"))
                Button(T("恢复默认的 3 个档位")) { s.modes = Prompts.defaultModes(for: L10n.current) }
            }

            Section(T("我的词库（人名、专有词）")) {
                Text(T("让 EVERYAI 认识你常用的人名和词：听错了会按读音纠正。读过一次本机搜狗词库后，每次启动都会自动同步搜狗新学的词。"))
                    .font(.caption).foregroundStyle(.secondary)
                HStack {
                    Button(T("一键读取本机搜狗词库")) { v.importSogouLocal() }
                        .disabled(!Vocab.sogouAvailable)
                    Button(T("从文件导入…")) { pickVocabFile() }
                    Spacer()
                    Text(T("已有 {0} 个词", v.importedCount)).font(.caption).foregroundStyle(.secondary)
                }
                if !Vocab.sogouAvailable {
                    Text(T("这台 Mac 上没找到搜狗输入法。也可以导入词库文件：搜狗偏好设置 › 词库 › 导出备份（.bin），或任意一行一个词的 .txt。"))
                        .font(.caption).foregroundStyle(.secondary)
                }
                if !v.status.isEmpty { Text(v.status).font(.caption) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("手动加词（一行一个，最重要的人名放这里，会优先认、自动改正）")).font(.callout)
                    TextEditor(text: $s.manualWords)
                        .font(.callout).frame(height: 70)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                        .onChange(of: s.manualWords) { _ in v.manualChanged() }
                }
                if v.importedCount > 0 {
                    Button(T("清空导入的词"), role: .destructive) { v.clearImported() }
                }
            }

            Section(T("显示")) {
                Toggle(T("在 Dock 和「强制退出」列表里显示 EVERYAI"), isOn: $s.showInDock)
                Text(T("关掉后只在菜单栏显示对话气泡图标。")).font(.caption).foregroundStyle(.secondary)
            }

            Section(T("翻译语气")) {
                Picker(T("语气"), selection: $s.tone) {
                    ForEach(Tone.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                Text(s.tone == .auto ? T("自动：聊天软件里亲切口语，邮件里商务得体，其他地方正常。") : T("所有翻译都按「{0}」的语气。", s.tone.label))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(T("触发")) {
                Text(T("快捷键只做听写：说什么就写什么，不经过 AI。AI 功能用五指旋钮。")).font(.caption).foregroundStyle(.secondary)
                Picker(T("快捷键"), selection: $s.hotkey) {
                    ForEach(Hotkey.allCases) { Text($0.label).tag($0) }
                }
                if s.hotkey == .rightCommand {
                    Text(T("PressTalk 也用右 ⌘，两个同时开会一起响应。可以把 PressTalk 的快捷键改掉，或这里换成右 ⌥。"))
                        .font(.caption).foregroundStyle(.orange)
                }
                VStack(alignment: .leading) {
                    Text(T("五指转 {0}° 换一档", Int(s.degreesPerSlot))).font(.callout)
                    Slider(value: $s.degreesPerSlot, in: 3...30, step: 1)
                }
                Picker(T("说话的语言"), selection: $s.speechLocale) {
                    ForEach(SettingsView.speechChoices, id: \.0) { Text($0.1).tag($0.0) }
                }
                Text(T("识别语言默认跟着界面语言走，也可以单独改。"))
                    .font(.caption).foregroundStyle(.secondary)
                Text(T("五指手势和系统的「四指/五指捏合、轻扫」会冲突，到「系统设置 › 触控板 › 更多手势」里关掉即可。"))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(T("怎么用")) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("• 没选中文字：转到某档，按住说话，松开 → 结果插到光标处"))
                    Text(T("• 选中一段文字：单击不说话 → 按当前档位处理并覆盖；按住说一句要求（如「变成日文」）→ 按你说的处理并覆盖"))
                    Text(T("• 「自由」档：说的话就是给 AI 的指令"))
                    Text(T("• 按住右 ⌘：纯听写，原话直接写进输入框"))
                    Text(T("• 右 ⌘ + ↑ / ↓：在 AI 给过的几版之间切换，回车发出后清空"))
                }.font(.callout)
            }
        }
        .formStyle(.grouped)
        .environment(\.layoutDirection, L10n.direction)
        .id(s.uiLanguage)   // 换语言时整页重建，所有文字一起换
        .frame(width: 560, height: 720)
        .onReceive(Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()) { _ in m.perms = Perms.now() }
    }

    private func permRow(_ name: String, ok: Bool, note: String, action: @escaping () -> Void) -> some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(ok ? .green : .orange)
            VStack(alignment: .leading) {
                Text(name)
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if !ok { Button(T("去打开"), action: action) }
        }
    }

    private func fixedRow(_ i: Int, _ name: String, _ note: String) -> some View {
        HStack(alignment: .top) {
            Image(systemName: SlotStyle.icons[i]).foregroundStyle(SlotStyle.colors[i])
            VStack(alignment: .leading, spacing: 2) {
                Text(name).bold()
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func pickVocabFile() {
        let p = NSOpenPanel()
        p.title = T("选择词库文件（搜狗备份 .bin 或 .txt）")
        p.allowsMultipleSelection = false
        p.canChooseDirectories = false
        if p.runModal() == .OK, let u = p.url { v.importFile(u) }
    }

    private func open(_ s: String) { if let u = URL(string: s) { NSWorkspace.shared.open(u) } }

    private func test() {
        m.testing = true; m.testResult = ""
        Task { @MainActor in
            do {
                let r = try await LLM.chat(system: Prompts.defaultModes[0].prompt + Prompts.outputRule, user: "<text>\n你好，世界\n</text>")
                m.testResult = T("✓ 通了（{0}）：{1}", LLM.lastVia, r)
            } catch { m.testResult = error.localizedDescription }
            m.testing = false
        }
    }
}

extension SettingsView {
    static let speechChoices: [(String, String)] = [
        ("zh-CN", "中文（普通话）"), ("zh-TW", "中文（台灣）"), ("yue-CN", "粵語"), ("en-US", "English (US)"), ("en-GB", "English (UK)"),
        ("es-ES", "Español (España)"), ("es-MX", "Español (México)"), ("pt-BR", "Português (Brasil)"), ("pt-PT", "Português (Portugal)"),
        ("fr-FR", "Français"), ("de-DE", "Deutsch"), ("it-IT", "Italiano"), ("ja-JP", "日本語"), ("ko-KR", "한국어"), ("ar-SA", "العربية"),
    ]
}

final class SettingsModel: ObservableObject {
    static let shared = SettingsModel()
    @Published var keyInput = ""
    @Published var orKeyInput = ""
    @Published var testResult = ""
    @Published var testing = false
    @Published var perms = Perms.now()
}

struct Perms {
    var ax: Bool, mic: Bool, speech: Bool
    static func now() -> Perms { Perms(ax: AXIsProcessTrusted(), mic: SpeechRecorder.micOK, speech: SpeechRecorder.speechOK) }
}
