// 设置页
import SwiftUI
import ApplicationServices

struct SettingsView: View {
    @ObservedObject var s = Store.shared
    @ObservedObject private var m = SettingsModel.shared
    @ObservedObject private var v = Vocab.shared
    @ObservedObject private var cd = CreaDuck.shared

    var body: some View {
        NavigationStack(path: $m.path) {
            HomePage(s: s, perms: m.perms, vocabCount: v.importedCount + v.manualWords.count, ai: { aiSection })
                .navigationDestination(for: SettingsPage.self) { page in
                    Form { pageContent(page) }
                        .formStyle(.grouped)
                        .navigationTitle(page.title)
                }
        }
        .environment(\.layoutDirection, L10n.direction)
        .id(s.uiLanguage)
        .task { if s.hasRelayKey { await cd.refresh() } }   // 换语言时整页重建，所有文字一起换
        .frame(width: 560, height: 720)
        .onReceive(Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()) { _ in m.perms = Perms.now(); s.checkSystemLanguage() }
    }

    @ViewBuilder private func pageContent(_ p: SettingsPage) -> some View {
        switch p {
        case .modes: modesSection; toneSection; mailSection
        case .ai: techSection
        case .trigger: triggerSection
        case .vocab: vocabSection
        case .perms: permSection
        case .lang: langSection; displaySection
        case .help: usageSection
        }
    }

    @ViewBuilder var langSection: some View {
            Section(T("界面语言")) {
                Picker(T("界面语言"), selection: $s.uiLanguage) {
                    Text(T("跟随系统")).tag("system")
                    ForEach(L10n.languages, id: \.code) { Text($0.name).tag($0.code) }
                }
            }
    }

    @ViewBuilder var permSection: some View {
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
    }

    @ViewBuilder var aiSection: some View {
            // ① CreaDuck 账号放最上面：先引导登录，一键连接（CreaDuckKit 统一组件）
            CDKAccountSection(email: s.hasRelayKey ? cd.email : nil, credits: cd.available, lowBalance: cd.lowBalance,
                              waiting: cd.state == .waiting, userCode: cd.userCode,
                              error: { if case .error(let e) = cd.state { return e }; return nil }(),
                              t: { T($0) }, connect: { cd.connect() }, cancel: { cd.cancel() }, topup: { cd.openTopup() },
                              refresh: { Task { await cd.refresh() } }, disconnect: { cd.disconnect() },
                              hub: cd.hub, openHub: { CreaDuckHub.openCreaDuckAPI(login: $0) },
                              subscription: cd.subscription) {
                // 已登录时：用另一个账号登录。装了 CREADUCK-API 就到它那里换（所有软件跟着换），没装就退出后重新登录
                if s.hasRelayKey && !cd.email.isEmpty {
                    HStack {
                        Button(T("用另一个账号登录")) {
                            if cd.hub != nil { CreaDuckHub.openCreaDuckAPI(login: true) } else { cd.disconnect(); cd.connect() }
                        }
                        Spacer()
                        if cd.hub != nil {
                            Text(T("在 CREADUCK-API 里换，其他软件也会一起换")).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // ②③ 版本和每一步的模型整块可以收起来；展开后像以前一样全部直接摊开，不再一层层折叠
            // ②③ 首页只放一行，和「旋钮档位」一个样子；点进去是完整的版本和每一步模型选择
            Section {
                Button { m.path.append(SettingsPage.ai) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: SettingsPage.ai.icon).font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.slot(0))
                            .frame(width: 34, height: 34)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.slotSoft(0)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(SettingsPage.ai.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.ink)
                            Text(T("选版本，再选每一步用哪个模型")).font(.system(size: 12)).foregroundStyle(Theme.muted).lineLimit(1)
                        }
                        Spacer()
                        Text(s.tierDefault.label).font(.system(size: 13)).foregroundStyle(Theme.muted)
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                    }
                    .padding(.vertical, 3)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
    }

    /// 「AI 技术方案与模型选择」页：选版本，下面每一步的各家模型和推荐直接摊开（CDK 原样组件）
    @ViewBuilder var techSection: some View {
            CDKPlanSection(plans: Tier.allCases.map(\.plan), plan: Binding(get: { s.tierDefault.rawValue }, set: { s.tierDefault = Tier(rawValue: $0) ?? .basic }),
                           note: s.tierDefault.blurb + " " + T("每个档位也可以单独选版本（在「旋钮档位」里）。"), t: { T($0) })
            ForEach(Array(s.tierDefault.steps.enumerated()), id: \.offset) { i, step in
                StepCard(index: i, tier: s.tierDefault, step: step)
            }
    }

    private func stepRow(_ i: Int, _ step: Step, _ tier: Tier) -> some View {
        HStack(spacing: 10) {
            Text(["①", "②", "③"][min(i, 2)]).font(.callout.weight(.bold)).foregroundStyle(.tint)
            Text(step.title).font(.callout.weight(.medium))
            Spacer()
            Text(s.summary(tier, step)).foregroundStyle(s.ready(tier, step) ? Color.secondary : Color.orange).lineLimit(1).truncationMode(.middle)
        }
    }

    @ViewBuilder var modesSection: some View {
            Section {
                ForEach(s.items) { item in knobRow(item) }
                HStack {
                    Menu {
                        Button(T("空白功能")) { addItem(KnobItem(kind: .custom, customName: T("新功能"))) }
                        Divider()
                        ForEach(0..<3, id: \.self) { j in
                            Button(Prompts.defaultModes(for: L10n.current)[j].name) { addItem(KnobItem(kind: .custom, preset: j)) }
                        }
                    } label: { Label(T("添加功能"), systemImage: "plus") }
                    .menuStyle(.borderlessButton).fixedSize()
                    .disabled(s.items.count >= 10)
                    Spacer()
                    Button(T("恢复默认档位")) { s.items = KnobItem.defaults() }
                }
            } header: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("旋钮档位（从左到右）"))
                    Text(T("拖左边的把手调整顺序，上面的排在旋钮左边。最多上架 {0} 个，下架的保留在这里，随时可以再上架。", Store.maxSlots))
                        .font(.caption).foregroundStyle(.secondary).textCase(nil)
                }
            }
    }

    private func addItem(_ x: KnobItem) {
        var x = x
        x.enabled = s.slots.count < Store.maxSlots   // 档位满了就先放成下架
        s.items.append(x)
    }

    private func knobRow(_ item: KnobItem) -> some View {
        let pos = s.slots.firstIndex { $0.id == item.id }
        let idx = s.items.firstIndex { $0.id == item.id } ?? 0
        let canEnable = item.enabled || s.slots.count < Store.maxSlots
        let canDisable = !item.enabled || s.slots.count > 1
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 14, weight: .semibold)).foregroundStyle(.tertiary)
                .frame(width: 18, height: 34).contentShape(Rectangle())
                .onDrag { m.dragging = item.id; return NSItemProvider(object: item.id.uuidString as NSString) }
                .help(T("拖动调整顺序"))
            SlotCharacter(slot: pos ?? 0, size: 34)
                .grayscale(item.enabled ? 0 : 1).opacity(item.enabled ? 1 : 0.45)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    if item.kind == .custom {
                        TextField("", text: Binding(get: { item.name }, set: { v in s.items[idx].edit(name: v) }), prompt: Text(T("档位名称")))
                            .labelsHidden().textFieldStyle(.roundedBorder).multilineTextAlignment(.leading).frame(maxWidth: 160)
                    } else {
                        Text(item.name).bold()
                    }
                    if !item.enabled {
                        Text(T("已下架")).font(.caption2.weight(.medium)).foregroundStyle(.secondary)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Capsule().fill(.quaternary))
                    }
                    Spacer(minLength: 4)
                    tierPicker(idx)
                    Toggle("", isOn: Binding(get: { item.enabled }, set: { v in s.items[idx].enabled = v }))
                        .toggleStyle(.switch).controlSize(.small).labelsHidden()
                        .disabled(item.enabled ? !canDisable : !canEnable)
                        .help(item.enabled ? T("下架：不出现在旋钮上，设置保留") : (canEnable ? T("上架到旋钮") : T("旋钮最多 {0} 个档，先下架一个", Store.maxSlots)))
                    if item.kind == .custom {
                        Button { s.items.removeAll { $0.id == item.id } } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless).foregroundStyle(.secondary).help(T("删除这个功能"))
                    }
                }
                if item.kind == .custom {
                    TextEditor(text: Binding(get: { item.prompt }, set: { v in s.items[idx].edit(prompt: v) }))
                        .font(.callout).frame(height: 54)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                } else {
                    Text(item.note).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            .opacity(item.enabled ? 1 : 0.6)
        }
        .padding(.vertical, 4)
        .onDrop(of: [.text], delegate: KnobDrop(target: item.id, s: s, m: m))
    }

    @ViewBuilder var vocabSection: some View {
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
    }

    @ViewBuilder var displaySection: some View {
            Section(T("显示")) {
                if Induction.managed {
                    // 装了 CREADUCK-API：程序坞 / ⌘Tab 由它的「归纳」统一管理
                    Toggle(T("在 Dock 和「强制退出」列表里显示 EVERYAI"), isOn: .constant(Induction.level != .collect))
                        .disabled(true)
                    Text(T("由 CREADUCK-API 管理")).font(.caption).foregroundStyle(.secondary)
                } else {
                    Toggle(T("在 Dock 和「强制退出」列表里显示 EVERYAI"), isOn: $s.showInDock)
                    Text(T("关掉后只在菜单栏显示对话气泡图标。")).font(.caption).foregroundStyle(.secondary)
                }
            }
    }

    @ViewBuilder var mailSection: some View {
            Section(T("写邮件")) {
                TextField(T("邮件署名"), text: $s.mailSignature, prompt: Text(NSFullUserName().isEmpty ? T("你的名字") : NSFullUserName()))
                Text(T("在邮件里用润色、翻译或智能推荐时，结果会排成邮件格式：称呼、分段、祝语，最后一行是这个署名。空着就用这台 Mac 的用户名。"))
                    .font(.caption).foregroundStyle(.secondary)
            }
    }

    @ViewBuilder var toneSection: some View {
            Section(T("翻译语气")) {
                Picker(T("语气"), selection: $s.tone) {
                    ForEach(Tone.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                Text(s.tone == .auto ? T("自动：聊天软件里亲切口语，邮件里商务得体，其他地方正常。") : T("所有翻译都按「{0}」的语气。", s.tone.label))
                    .font(.caption).foregroundStyle(.secondary)
            }
    }

    @ViewBuilder var triggerSection: some View {
            Section(T("触发")) {
                Text(T("快捷键只做听写：说什么就写什么，不经过 AI。AI 功能用五指旋钮。")).font(.caption).foregroundStyle(.secondary)
                Picker(T("快捷键"), selection: $s.hotkey) {
                    ForEach(Hotkey.allCases) { Text($0.label).tag($0) }
                }
                if s.hotkey == .rightCommand {
                    Text(T("如果别的软件也用右 ⌘，按下时会一起响应。可以改掉那个软件的快捷键，或这里换成右 ⌥。"))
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
    }

    @ViewBuilder var usageSection: some View {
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

    // MARK: 版本对应的模型

    private func stepLabel(_ n: String, _ title: String, _ value: String?) -> some View {
        HStack {
            Text(n).font(.callout.weight(.bold)).foregroundStyle(.tint)
            Text(title).font(.callout.weight(.medium))
            Spacer()
            if let value { Text(value).foregroundStyle(.secondary) }
        }
    }

    /// 先选厂商、再选模型
    @ViewBuilder private func vendorModelPicker(_ models: [RelayModel], _ sel: Binding<String>) -> some View {
        let vendors: [(id: String, name: String)] = {
            var seen = Set<String>(); var out: [(String, String)] = []
            for m in models where seen.insert(m.vendor).inserted { out.append((m.vendor, m.vendorName)) }
            return out
        }()
        let cur = models.first { $0.id == sel.wrappedValue }?.vendor ?? vendors.first?.id ?? ""
        if vendors.count > 1 {
            Picker(T("厂商"), selection: Binding(get: { cur }, set: { v in
                let ms = models.filter { $0.vendor == v }
                sel.wrappedValue = (ms.first { $0.recommended } ?? ms.first)?.id ?? sel.wrappedValue
            })) { ForEach(vendors, id: \.id) { Text($0.name).tag($0.id) } }
        }
        Picker(T("模型"), selection: sel) {
            if sel.wrappedValue.isEmpty { Text(T("（先获取模型列表）")).tag("") }
            ForEach(models.filter { $0.vendor == cur || vendors.count <= 1 }) { m in
                Text(m.recommended ? m.id + "  " + T("（推荐）") : m.id).tag(m.id)
            }
            if !sel.wrappedValue.isEmpty && !models.contains(where: { $0.id == sel.wrappedValue }) { Text(sel.wrappedValue).tag(sel.wrappedValue) }
        }
        if let d = models.first(where: { $0.id == sel.wrappedValue })?.description, !d.isEmpty {
            Text(d).font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func tierModels(_ tier: Tier) -> some View {
        let text = Binding(get: { s.textModel(for: tier) }, set: { s.setTextModel($0, for: tier) })
        switch tier {
        case .basic:
            stepLabel("①", T("语音识别"), T("本机识别（免费）"))
            stepLabel("②", T("文本模型"), nil)
            vendorModelPicker(s.relayModelInfo, text)
        case .pro:
            stepLabel("①", T("语音识别模型"), nil)
            if cd.sttModels.isEmpty {
                Text(T("中转站还没开通云端识别，暂时先用本机识别。")).font(.caption).foregroundStyle(.orange)
            } else {
                vendorModelPicker(cd.sttModels, Binding(get: { cd.sttModel ?? "" }, set: { s.sttChoice = $0 }))
            }
            stepLabel("②", T("文本模型"), nil)
            vendorModelPicker(s.relayModelInfo, text)
        case .ultra:
            stepLabel("①", T("语音大模型"), nil)
            if cd.omniModels.isEmpty {
                Text(T("中转站还没开通语音大模型，暂时按 Pro 处理。")).font(.caption).foregroundStyle(.orange)
            } else {
                vendorModelPicker(cd.omniModels, Binding(get: { cd.omniModel ?? "" }, set: { s.omniChoice = $0 }))
            }
            Text(T("听完直接出结果，不再单独选文本模型；出错时改用基础版的文本模型。")).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func tierPicker(_ idx: Int) -> some View {
        Picker("", selection: Binding(get: { s.items.indices.contains(idx) ? s.items[idx].tier : "" }, set: { v in if s.items.indices.contains(idx) { s.items[idx].tier = v } })) {
            Text(T("跟随默认")).tag("")
            ForEach(Tier.allCases) { Text($0.label).tag($0.rawValue) }
        }
        .labelsHidden().fixedSize()
    }

    private func pickVocabFile() {
        let p = NSOpenPanel()
        p.title = T("选择词库文件（搜狗备份 .bin 或 .txt）")
        p.allowsMultipleSelection = false
        p.canChooseDirectories = false
        if p.runModal() == .OK, let u = p.url { v.importFile(u) }
    }

    private func refreshRelayModels() {
        guard let k = s.relayKey, !k.isEmpty else { return }
        m.relayNote = T("正在获取模型列表…")
        Task { @MainActor in
            do {
                let list = try await LLM.fetchModels(base: s.relayBase, key: k)
                s.relayModels = list
                s.relayModelInfo = list.map { let g = RelayModel.guessVendor($0); return RelayModel(id: $0, vendor: g.0, vendorName: g.1) }
                if !list.contains(s.relayModel) {
                    s.relayModel = list.first(where: { $0.lowercased().contains("flash") }) ?? list.first ?? ""
                }
                m.relayNote = list.isEmpty ? T("这个 Key 没有可用的模型") : T("✓ 拿到 {0} 个模型", list.count)
            } catch { m.relayNote = CreaDuck.message(error) }
        }
    }


    static func mask(_ k: String?) -> String {
        guard let k, k.count > 8 else { return "••••••••" }
        return String(k.prefix(3)) + String(repeating: "•", count: 10) + String(k.suffix(4))
    }

    private func open(_ s: String) { if let u = URL(string: s) { NSWorkspace.shared.open(u) } }

    private func test() {
        m.testing = true; m.testResult = ""
        Task { @MainActor in
            do {
                let r = try await LLM.chat(system: Prompts.defaultModes[0].prompt + Prompts.outputRule, user: "<text>\n你好，世界\n</text>")
                m.testResult = T("✓ 通了（{0}）：{1}", LLM.lastVia, r)
            } catch { m.testResult = CreaDuck.message(error) }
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
    @Published var path = NavigationPath()
    static let shared = SettingsModel()
    var dragging: UUID?
    @Published var keyInput = ""
    @Published var orKeyInput = ""
    @Published var editDS = false
    @Published var editOR = false
    @Published var relayNote = ""
    @Published var testResult = ""
    @Published var testing = false
    @Published var perms = Perms.now()
}

struct Perms {
    var ax: Bool, mic: Bool, speech: Bool
    static func now() -> Perms { Perms(ax: AXIsProcessTrusted(), mic: SpeechRecorder.micOK, speech: SpeechRecorder.speechOK) }
}


/// 拖把手换顺序：拖到哪一行上就挪到哪
struct KnobDrop: DropDelegate {
    let target: UUID
    let s: Store
    let m: SettingsModel
    func dropEntered(info: DropInfo) {
        guard let d = m.dragging, d != target,
              let from = s.items.firstIndex(where: { $0.id == d }),
              let to = s.items.firstIndex(where: { $0.id == target }) else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            s.items.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to)
        }
    }
    func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }
    func performDrop(info: DropInfo) -> Bool { m.dragging = nil; return true }
}
