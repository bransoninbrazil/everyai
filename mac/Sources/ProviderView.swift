// 设置首页 › 每一步选「其他服务商」：仿 DeepSeek Harness，两个标签——第三方模型提供商 / 自定义模型 API
import SwiftUI
import AppKit

final class ProviderViewModel: ObservableObject {
    static let shared = ProviderViewModel()
    @Published var tab = Providers.shared.current == "custom" ? 1 : 0
    @Published var keyInput = ""
    @Published var editingKey = false
    @Published var newModel = ""
    @Published var note = ""
    @Published var busy = false
}

struct ProviderView: View {
    @ObservedObject var p = Providers.shared
    @ObservedObject var vm = ProviderViewModel.shared

    /// 正在编辑的服务商：第一个标签是内置服务商，第二个标签固定是 "custom"
    private var editing: String { vm.tab == 1 ? "custom" : (p.current == "custom" ? "deepseek" : p.current) }

    private func bind<T>(_ kp: WritableKeyPath<ProviderConfig, T>) -> Binding<T> {
        Binding(get: { p.config(editing)[keyPath: kp] }, set: { v in p.update(editing) { $0[keyPath: kp] = v } })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("", selection: $vm.tab) {
                Text(T("第三方模型提供商")).tag(0)
                Text(T("自定义模型 API")).tag(1)
            }
            .pickerStyle(.segmented).labelsHidden()
            .onChange(of: vm.tab) { t in
                vm.note = ""; vm.editingKey = false; vm.keyInput = ""
                p.current = t == 1 ? "custom" : (p.current == "custom" ? "deepseek" : p.current)
            }

            if vm.tab == 0 {
                Text(T("从内置目录里选 DeepSeek、OpenAI、Claude、Kimi、千问等服务商，填入它的 API 密钥就能用。"))
                    .font(.caption).foregroundStyle(.secondary)
                Picker(T("提供商"), selection: Binding(get: { editing }, set: { p.current = $0; vm.note = ""; vm.editingKey = false })) {
                    ForEach(Presets.all) { Text($0.name).tag($0.id) }
                }
            } else {
                Text(T("填写任何兼容 OpenAI 或 Anthropic 格式的接口，比如公司内部网关或其他中转站。"))
                    .font(.caption).foregroundStyle(.secondary)
                TextField(T("显示名称"), text: bind(\.name))
                TextField(T("API 地址"), text: bind(\.base), prompt: Text("https://example.com/v1"))
                Picker(T("接口协议"), selection: bind(\.proto)) {
                    ForEach(APIProtocol.allCases) { Text($0.label).tag($0) }
                }
            }

            keySection

            if vm.tab == 0 {
                DisclosureGroup(T("自定义设置")) {
                    TextField(T("API 地址"), text: bind(\.base))
                    Text(T("一般不用改；用自己的网关或代理时再填。")).font(.caption).foregroundStyle(.secondary)
                }
            }

            modelSection

            HStack {
                Button(vm.busy ? T("测试中…") : T("测试一下")) { test() }.disabled(vm.busy || !p.canChat || p.current != editing)
                Text(vm.note).font(.caption).foregroundStyle(.secondary).lineLimit(3)
            }
        }
    }

    // MARK: 密钥

    @ViewBuilder private var keySection: some View {
        let needsKey = Presets.get(editing)?.needsKey ?? true
        if needsKey {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(T("API 密钥")).font(.callout.weight(.medium))
                    if let u = Presets.get(editing)?.keyURL, let url = URL(string: u) {
                        Spacer()
                        Button(T("去哪拿密钥？")) { NSWorkspace.shared.open(url) }.buttonStyle(.link)
                    }
                }
                if p.hasKey(editing) && !vm.editingKey {
                    HStack {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                        Text(SettingsView.mask(p.key(editing))).font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                        Spacer()
                        Button(T("修改")) { vm.keyInput = ""; vm.editingKey = true }
                        Button(T("清除"), role: .destructive) { p.setKey(editing, "") }
                    }
                } else {
                    HStack {
                        SecureField(T("粘贴 API 密钥"), text: $vm.keyInput).textFieldStyle(.roundedBorder)
                        Button(T("保存")) {
                            let k = vm.keyInput.trimmingCharacters(in: .whitespaces)
                            if k.hasPrefix("sk-creaduck") {
                                // CreaDuck 的密钥：交给 CreaDuck 那边
                                Store.shared.provider = .relay
                                CreaDuck.shared.useKey(k)
                            } else {
                                p.setKey(editing, k); p.current = editing
                                if p.config(editing).models.isEmpty { fetch() }
                            }
                            vm.keyInput = ""; vm.editingKey = false
                        }
                        .keyboardShortcut(.defaultAction)
                        .disabled(vm.keyInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        if p.hasKey(editing) { Button(T("取消")) { vm.keyInput = ""; vm.editingKey = false } }
                    }
                }
            }
        }
    }

    // MARK: 模型目录

    @ViewBuilder private var modelSection: some View {
        let c = p.config(editing)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("模型目录")).font(.callout.weight(.medium))
                Spacer()
                Button(T("获取可用模型")) { fetch() }.buttonStyle(.link)
                    .disabled(c.base.isEmpty || ((Presets.get(editing)?.needsKey ?? true) && !p.hasKey(editing)))
            }
            if c.models.isEmpty {
                Text(T("还没有模型：点「获取可用模型」，或在下面手动添加模型名。"))
                    .font(.caption).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity).padding(10)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4])).foregroundStyle(.quaternary))
            } else {
                Picker(T("使用的模型"), selection: bind(\.model)) {
                    ForEach(c.models, id: \.self) { Text($0).tag($0) }
                    if !c.model.isEmpty && !c.models.contains(c.model) { Text(c.model).tag(c.model) }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(c.models, id: \.self) { m in
                            HStack(spacing: 4) {
                                Text(m).font(.caption)
                                Button { p.update(editing) { $0.models.removeAll { $0 == m }; if $0.model == m { $0.model = $0.models.first ?? "" } } } label: {
                                    Image(systemName: "xmark.circle.fill").font(.caption)
                                }.buttonStyle(.plain).foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(.quaternary.opacity(0.5)))
                        }
                    }
                }
            }
            HStack {
                TextField(T("添加模型（填模型 ID）"), text: $vm.newModel).textFieldStyle(.roundedBorder)
                Button(T("添加模型")) {
                    let m = vm.newModel.trimmingCharacters(in: .whitespaces)
                    guard !m.isEmpty else { return }
                    p.update(editing) { if !$0.models.contains(m) { $0.models.append(m) }; $0.model = m }
                    vm.newModel = ""
                }.disabled(vm.newModel.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private func fetch() {
        let id = editing
        vm.note = T("正在获取模型列表…")
        Task { @MainActor in
            do {
                let list = try await p.fetchModels(id)
                p.update(id) { c in
                    c.models = list
                    if !list.contains(c.model) { c.model = list.first ?? "" }
                }
                vm.note = list.isEmpty ? T("这个 Key 没有可用的模型") : T("✓ 拿到 {0} 个模型", list.count)
            } catch { vm.note = CreaDuck.message(error) }
        }
    }

    private func test() {
        vm.busy = true; vm.note = ""
        Task { @MainActor in
            do {
                let r = try await p.chat(system: Prompts.defaultModes[0].prompt + Prompts.outputRule, user: "<text>\n你好，世界\n</text>")
                vm.note = T("✓ 通了（{0}）：{1}", p.active.name, r)
            } catch { vm.note = CreaDuck.message(error) }
            vm.busy = false
        }
    }
}
