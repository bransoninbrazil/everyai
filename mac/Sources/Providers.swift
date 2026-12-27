// 其他 AI 服务商：内置常见服务商（填 Key 就能用），也可以自定义任何 OpenAI / Anthropic 格式的接口
// 每个服务商单独记住自己的地址、模型目录、选中的模型和 Key（Key 存在 ~/Library/Application Support/EVERYAI/keys/，权限 600）
import Foundation

enum APIProtocol: String, Codable, CaseIterable, Identifiable {
    case openai, anthropic
    var id: String { rawValue }
    var label: String { self == .openai ? "OpenAI Chat Completions" : "Anthropic Messages" }
}

struct ProviderPreset: Identifiable {
    var id: String
    var name: String
    var base: String
    var proto: APIProtocol = .openai
    var models: [String] = []
    var needsKey = true
    var keyURL: String? = nil
}

enum Presets {
    static let all: [ProviderPreset] = [
        ProviderPreset(id: "deepseek", name: "DeepSeek", base: "https://api.deepseek.com", models: ["deepseek-flash", "deepseek-v4-pro"], keyURL: "https://platform.deepseek.com/api_keys"),
        ProviderPreset(id: "openai", name: "OpenAI", base: "https://api.openai.com/v1", keyURL: "https://platform.openai.com/api-keys"),
        ProviderPreset(id: "anthropic", name: "Anthropic (Claude)", base: "https://api.anthropic.com", proto: .anthropic, keyURL: "https://console.anthropic.com/settings/keys"),
        ProviderPreset(id: "google", name: "Google Gemini", base: "https://generativelanguage.googleapis.com/v1beta/openai", keyURL: "https://aistudio.google.com/apikey"),
        ProviderPreset(id: "openrouter", name: "OpenRouter", base: "https://openrouter.ai/api/v1", models: ["openrouter/free"], keyURL: "https://openrouter.ai/keys"),
        ProviderPreset(id: "moonshot", name: "Kimi（月之暗面）", base: "https://api.moonshot.cn/v1", keyURL: "https://platform.moonshot.cn/console/api-keys"),
        ProviderPreset(id: "moonshot-intl", name: "Kimi (Moonshot AI, international)", base: "https://api.moonshot.ai/v1", keyURL: "https://platform.moonshot.ai/console/api-keys"),
        ProviderPreset(id: "qwen", name: "通义千问（阿里云百炼）", base: "https://dashscope.aliyuncs.com/compatible-mode/v1", keyURL: "https://bailian.console.aliyun.com/"),
        ProviderPreset(id: "qwen-intl", name: "Qwen (Alibaba Cloud, international)", base: "https://dashscope-intl.aliyuncs.com/compatible-mode/v1"),
        ProviderPreset(id: "doubao", name: "豆包（火山方舟）", base: "https://ark.cn-beijing.volces.com/api/v3", keyURL: "https://console.volcengine.com/ark"),
        ProviderPreset(id: "zhipu", name: "智谱 GLM", base: "https://open.bigmodel.cn/api/paas/v4", keyURL: "https://open.bigmodel.cn/usercenter/apikeys"),
        ProviderPreset(id: "minimax", name: "MiniMax", base: "https://api.minimaxi.com/v1"),
        ProviderPreset(id: "siliconflow", name: "硅基流动 SiliconFlow", base: "https://api.siliconflow.cn/v1", keyURL: "https://cloud.siliconflow.cn/account/ak"),
        ProviderPreset(id: "groq", name: "Groq", base: "https://api.groq.com/openai/v1", keyURL: "https://console.groq.com/keys"),
        ProviderPreset(id: "mistral", name: "Mistral", base: "https://api.mistral.ai/v1", keyURL: "https://console.mistral.ai/api-keys"),
        ProviderPreset(id: "xai", name: "xAI (Grok)", base: "https://api.x.ai/v1", keyURL: "https://console.x.ai/"),
        ProviderPreset(id: "together", name: "Together AI", base: "https://api.together.xyz/v1"),
        ProviderPreset(id: "fireworks", name: "Fireworks", base: "https://api.fireworks.ai/inference/v1"),
        ProviderPreset(id: "cerebras", name: "Cerebras", base: "https://api.cerebras.ai/v1"),
        ProviderPreset(id: "nvidia", name: "NVIDIA NIM", base: "https://integrate.api.nvidia.com/v1"),
        ProviderPreset(id: "huggingface", name: "Hugging Face", base: "https://router.huggingface.co/v1"),
        ProviderPreset(id: "ollama", name: "Ollama（本机）", base: "http://localhost:11434/v1", needsKey: false),
        ProviderPreset(id: "lmstudio", name: "LM Studio（本机）", base: "http://localhost:1234/v1", needsKey: false),
    ]
    static func get(_ id: String) -> ProviderPreset? { all.first { $0.id == id } }
}

/// 一个服务商的设置（内置服务商用 preset id，自定义的用 "custom"）
struct ProviderConfig: Codable, Equatable {
    var base: String
    var proto: APIProtocol
    var models: [String]
    var model: String
    var name: String
}

final class Providers: ObservableObject {
    static let shared = Providers()
    private let d = UserDefaults.standard

    /// 当前用的服务商 id
    @Published var current: String { didSet { d.set(current, forKey: "customProvider") } }
    @Published private(set) var configs: [String: ProviderConfig] { didSet { save() } }
    @Published private(set) var keyVersion = 0   // Key 变了刷新界面

    private init() {
        current = d.string(forKey: "customProvider") ?? "deepseek"
        if let data = d.data(forKey: "providerConfigs"), let c = try? JSONDecoder().decode([String: ProviderConfig].self, from: data) {
            configs = c
        } else { configs = [:] }
        migrateOldKeys()
    }

    private func save() { if let data = try? JSONEncoder().encode(configs) { d.set(data, forKey: "providerConfigs") } }

    func config(_ id: String) -> ProviderConfig {
        if let c = configs[id] { return c }
        if let p = Presets.get(id) { return ProviderConfig(base: p.base, proto: p.proto, models: p.models, model: p.models.first ?? "", name: p.name) }
        return ProviderConfig(base: "", proto: .openai, models: [], model: "", name: T("自定义"))
    }
    func update(_ id: String, _ f: (inout ProviderConfig) -> Void) {
        var c = config(id); f(&c); configs[id] = c
    }
    var active: ProviderConfig { config(current) }

    // MARK: Key

    private var keyDir: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EVERYAI/keys", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        return dir
    }
    func key(_ id: String) -> String? {
        (try? String(contentsOf: keyDir.appendingPathComponent(id), encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    func setKey(_ id: String, _ k: String) {
        let u = keyDir.appendingPathComponent(id)
        let v = k.trimmingCharacters(in: .whitespacesAndNewlines)
        if v.isEmpty { try? FileManager.default.removeItem(at: u) }
        else {
            try? v.write(to: u, atomically: true, encoding: .utf8)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: u.path)
        }
        keyVersion += 1
    }
    func hasKey(_ id: String) -> Bool { !(key(id) ?? "").isEmpty }

    var canChat: Bool {
        let c = active
        let needsKey = Presets.get(current)?.needsKey ?? true
        return !c.base.isEmpty && !c.model.isEmpty && (!needsKey || hasKey(current))
    }

    /// 旧版的 DeepSeek / OpenRouter Key 挪进来
    private func migrateOldKeys() {
        let s = Store.shared
        if let k = s.apiKey, !k.isEmpty, !hasKey("deepseek") {
            setKey("deepseek", k)
            update("deepseek") { $0.base = s.baseURL; if !s.model.isEmpty { $0.model = s.model } }
        }
        if let k = s.orKey, !k.isEmpty, !hasKey("openrouter") {
            setKey("openrouter", k)
            update("openrouter") { $0.model = s.orModel; if !$0.models.contains(s.orModel) { $0.models.append(s.orModel) } }
        }
    }

    // MARK: 调用

    func chat(system: String, user: String) async throws -> String {
        let c = active
        let k = key(current) ?? ""
        if c.proto == .anthropic { return try await anthropicChat(base: c.base, key: k, model: c.model, system: system, user: user) }
        return try await LLM.call(base: c.base, key: k, model: c.model, system: system, user: user, timeout: 40)
    }

    func fetchModels(_ id: String) async throws -> [String] {
        let c = config(id)
        let k = key(id) ?? ""
        if c.proto == .anthropic {
            var req = URLRequest(url: try url(c.base, "/v1/models"), timeoutInterval: 20)
            req.setValue(k, forHTTPHeaderField: "x-api-key")
            req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
            let j = try await send(req)
            return ((j["data"] as? [[String: Any]]) ?? []).compactMap { $0["id"] as? String }
        }
        return try await LLM.fetchModels(base: c.base, key: k)
    }

    private func url(_ base: String, _ path: String) throws -> URL {
        var b = base.trimmingCharacters(in: .whitespaces)
        while b.hasSuffix("/") { b.removeLast() }
        if path.hasPrefix("/v1/") && b.hasSuffix("/v1") { b.removeLast(3) }
        guard let u = URL(string: b + path) else { throw LLMError.http(0, T("接口地址不对")) }
        return u
    }

    private func anthropicChat(base: String, key: String, model: String, system: String, user: String) async throws -> String {
        var req = URLRequest(url: try url(base, "/v1/messages"), timeoutInterval: 40)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "model": model, "max_tokens": 2048, "system": system,
            "messages": [["role": "user", "content": user]],
        ] as [String: Any])
        let j = try await send(req)
        let text = ((j["content"] as? [[String: Any]]) ?? []).compactMap { $0["type"] as? String == "text" ? $0["text"] as? String : nil }.joined()
        let out = LLM.clean(text)
        if out.isEmpty { throw LLMError.empty }
        return out
    }

    private func send(_ req: URLRequest) async throws -> [String: Any] {
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let j = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
        guard code == 200 else {
            let m = ((j["error"] as? [String: Any])?["message"] as? String) ?? String(data: data.prefix(200), encoding: .utf8) ?? ""
            throw LLMError.http(code, m)
        }
        return j
    }
}
