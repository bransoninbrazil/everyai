// 文字处理：OpenAI 兼容的 /chat/completions（默认 DeepSeek）
import Foundation

enum LLMError: LocalizedError {
    case noKey, http(Int, String), empty
    var errorDescription: String? {
        switch self {
        case .noKey: return T("还没填 API Key，去设置里填一下")
        case .http(let c, let m): return T("AI 服务出错（{0}）：{1}", c, m)
        case .empty: return T("AI 没有返回内容")
        }
    }
}

enum LLM {
    /// 最近一次实际用的服务（界面显示用）
    static var lastVia = ""

    /// 按设置选服务；OpenRouter 免费模型失败或限流时自动换 DeepSeek
    static func chat(system: String, user: String, model: String? = nil) async throws -> String {
        let s = Store.shared
        if s.provider == .relay {
            guard let k = s.relayKey, !k.isEmpty else { throw LLMError.http(0, T("请先登录 CreaDuck")) }
            guard !s.relayModel.isEmpty else { throw LLMError.http(0, T("还没选中转站的模型，去设置里点「获取模型列表」")) }
            lastVia = T("中转站")
            return try await CreaDuck.shared.chat(system: system, user: user, via: Selection(model: (model?.isEmpty == false ? model! : s.relayModel)))   // 走通用模块 CreaDuckKit
        }
        let pv = Providers.shared
        guard pv.canChat else { throw LLMError.noKey }
        lastVia = pv.active.name
        return try await pv.chat(system: system, user: user)
    }

    /// 按某个版本的「文本模型」那一步的选择来调用
    static func chat(system: String, user: String, tier: Tier) async throws -> String {
        let sel = Store.shared.selection(tier, .chat)
        if sel.source == .custom {
            guard Providers.shared.canChat else { throw LLMError.noKey }
            lastVia = Providers.shared.active.name
            return try await CreaDuck.shared.chat(system: system, user: user, via: sel)
        }
        guard Store.shared.hasRelayKey else { throw LLMError.http(0, T("还没登录 CreaDuck")) }
        lastVia = "CreaDuck"
        return try await CreaDuck.shared.chat(system: system, user: user, via: sel)
    }

    static func call(base b: String, key: String, model: String, system: String, user: String, timeout: Double) async throws -> String {
        var base = b.trimmingCharacters(in: .whitespaces)
        while base.hasSuffix("/") { base.removeLast() }
        guard let url = URL(string: base + "/chat/completions") else { throw LLMError.http(0, T("接口地址不对")) }

        var body: [String: Any] = [
            "model": model,
            "messages": [["role": "system", "content": system], ["role": "user", "content": user]],
            "stream": false,
        ]
        // DeepSeek 默认开思考模式，关掉换速度
        if base.contains("deepseek.com") || model.lowercased().contains("deepseek") || key.hasPrefix("sk-creaduck-ds") { body["thinking"] = ["type": "disabled"] }

        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        if base.contains("openrouter.ai") { req.setValue("EVERYAI", forHTTPHeaderField: "X-Title") }
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard code == 200, json?["error"] == nil else {
            let msg = ((json?["error"] as? [String: Any])?["message"] as? String)
                ?? String(data: data.prefix(200), encoding: .utf8) ?? ""
            throw LLMError.http(code, msg)
        }
        let content = (((json?["choices"] as? [[String: Any]])?.first?["message"] as? [String: Any])?["content"] as? String) ?? ""
        let out = clean(content)
        if out.isEmpty { throw LLMError.empty }
        return out
    }

    // 去掉模型偶尔加的代码块围栏和思考标签
    static func clean(_ s: String) -> String {
        var t = s
        if let r = t.range(of: "</think>") { t = String(t[r.upperBound...]) }
        t = t.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("```") {
            var lines = t.components(separatedBy: "\n")
            lines.removeFirst()
            if lines.last?.hasPrefix("```") == true { lines.removeLast() }
            t = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return t
    }
}

extension LLM {
    /// 从中转站拿可用的模型列表（OpenAI 兼容的 /models）
    static func fetchModels(base b: String, key: String) async throws -> [String] {
        var base = b.trimmingCharacters(in: .whitespaces)
        while base.hasSuffix("/") { base.removeLast() }
        guard let url = URL(string: base + "/models") else { throw LLMError.http(0, T("接口地址不对")) }
        var req = URLRequest(url: url, timeoutInterval: 20)
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard code == 200 else {
            let msg = ((json?["error"] as? [String: Any])?["message"] as? String) ?? String(data: data.prefix(200), encoding: .utf8) ?? ""
            throw LLMError.http(code, msg)
        }
        return ((json?["data"] as? [[String: Any]]) ?? []).compactMap { $0["id"] as? String }
    }
}

extension LLM {
    /// 中转站模型列表（带厂商、说明、推荐标记）；只要文字对话模型
    static func fetchRelayModels(base b: String, key: String, type: String = "chat") async throws -> [RelayModel] {
        var base = b.trimmingCharacters(in: .whitespaces)
        while base.hasSuffix("/") { base.removeLast() }
        guard let url = URL(string: base + "/models?type=\(type)") else { throw LLMError.http(0, T("接口地址不对")) }
        var req = URLRequest(url: url, timeoutInterval: 20)
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard code == 200 else { throw LLMError.http(code, ((json?["error"] as? [String: Any])?["message"] as? String) ?? "") }
        return ((json?["data"] as? [[String: Any]]) ?? []).compactMap { m in
            guard let id = m["id"] as? String else { return nil }
            if let t = m["type"] as? String, t != type { return nil }
            let g = RelayModel.guessVendor(id)
            return RelayModel(id: id, vendor: (m["vendor"] as? String) ?? g.0, vendorName: (m["vendor_name"] as? String) ?? g.1,
                              description: (m["description"] as? String) ?? "", recommended: (m["recommended"] as? Bool) ?? false)
        }
    }
}
