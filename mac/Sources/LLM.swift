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
    static func chat(system: String, user: String) async throws -> String {
        let s = Store.shared
        if s.provider == .openrouter {
            guard let k = s.orKey, !k.isEmpty else {
                if s.hasKey { lastVia = "DeepSeek"; return try await call(base: s.baseURL, key: s.apiKey!, model: s.model, system: system, user: user, timeout: 40) }
                throw LLMError.noKey
            }
            do {
                let r = try await call(base: Store.openRouterBase, key: k, model: s.orModel, system: system, user: user, timeout: 25)
                lastVia = T("OpenRouter 免费")
                return r
            } catch {
                Log.w("OpenRouter 失败，换 DeepSeek：\(error.localizedDescription)")
                guard s.hasKey, let dk = s.apiKey else { throw error }
                let r = try await call(base: s.baseURL, key: dk, model: s.model, system: system, user: user, timeout: 40)
                lastVia = T("DeepSeek 兜底")
                return r
            }
        }
        guard let key = s.apiKey, !key.isEmpty else { throw LLMError.noKey }
        lastVia = "DeepSeek"
        return try await call(base: s.baseURL, key: key, model: s.model, system: system, user: user, timeout: 40)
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
        if base.contains("deepseek.com") { body["thinking"] = ["type": "disabled"] }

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
