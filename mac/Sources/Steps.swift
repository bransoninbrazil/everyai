// 每个版本要哪几步模型、每一步用哪个（CreaDuck 的哪个模型，或其他服务商）
// 选择用 CreaDuckKit.Selection 存在 UserDefaults 的 sel.<版本>.<步骤>，老设置第一次读时自动换算过来
import Foundation

typealias Solution = CreaDuckKit.Solution
typealias Selection = CreaDuckKit.Selection

/// 版本里的一步
struct Step: Hashable {
    var solution: Solution
    var local: Bool = false          // 本机完成，不用选模型
    var title: String {
        switch solution {
        case .sttFile, .sttRealtime: return T("语音识别")
        case .omni: return T("语音大模型")
        case .tts: return T("朗读")
        default: return T("文本模型")
        }
    }
    /// 其他服务商能不能做这一步（OpenAI 格式的 /audio/transcriptions、input_audio 也算）
    var allowsCustom: Bool { ![.sttRealtime, .voiceChat, .image, .video].contains(solution) }
}

extension Tier {
    var steps: [Step] {
        switch self {
        case .basic: return [Step(solution: .sttFile, local: true), Step(solution: .chat)]
        case .pro: return [Step(solution: .sttFile), Step(solution: .chat)]
        case .ultra: return [Step(solution: .omni)]
        }
    }
    /// 授权页上的版本说明（CreaDuck 授权时一起发过去）
    var plan: CreaDuckKit.Plan { .init(id: rawValue, name: label, needs: steps.filter { !$0.local }.map(\.solution)) }
}

extension Store {
    private func selKey(_ t: Tier, _ s: Solution) -> String { "sel.\(t.rawValue).\(s.rawValue)" }

    func selection(_ tier: Tier, _ s: Solution) -> Selection {
        if let d = UserDefaults.standard.data(forKey: selKey(tier, s)), let v = try? JSONDecoder().decode(Selection.self, from: d) { return v }
        // 老设置：全局「用哪个」+ 各版本模型
        switch s {
        case .chat: return provider == .custom ? Selection(source: .custom) : Selection(model: textModel(for: tier).isEmpty ? nil : textModel(for: tier))
        case .sttFile: return Selection(model: sttChoice.isEmpty ? nil : sttChoice)
        case .omni: return Selection(model: omniChoice.isEmpty ? nil : omniChoice)
        default: return .recommended
        }
    }

    func setSelection(_ v: Selection, _ tier: Tier, _ s: Solution) {
        if let d = try? JSONEncoder().encode(v) { UserDefaults.standard.set(d, forKey: selKey(tier, s)) }
        // 同步老字段，老代码和界面摘要还能用
        if v.source == .creaduck, let m = v.model {
            switch s {
            case .chat: setTextModel(m, for: tier)
            case .sttFile: sttChoice = m
            case .omni: omniChoice = m
            default: break
            }
        }
        objectWillChange.send()
    }

    /// 这一步现在能不能用
    func ready(_ tier: Tier, _ step: Step) -> Bool {
        if step.local { return true }
        let sel = selection(tier, step.solution)
        if sel.source == .custom { return Providers.shared.canChat }
        return hasRelayKey && CreaDuck.shared.kit.modelFor(step.solution, via: sel) != nil
    }
    func ready(_ tier: Tier) -> Bool { tier.steps.allSatisfy { ready(tier, $0) } }

    /// 界面上的摘要：「DeepSeek · deepseek-flash」或「其他服务商 · Kimi」
    func summary(_ tier: Tier, _ step: Step) -> String {
        if step.local { return T("本机识别（免费）") }
        let sel = selection(tier, step.solution)
        if sel.source == .custom { return T("其他服务商") + " · " + Providers.shared.active.name }
        let kit = CreaDuck.shared.kit
        guard let id = kit.modelFor(step.solution, via: sel) else { return hasRelayKey ? T("暂无可用模型") : T("未登录 CreaDuck") }
        let m = kit.catalog[step.solution]?.first { $0.id == id }
        let kind = kit.picks(for: step.solution).flatMap(\.options).first { $0.model.id == id }.map { " · " + T($0.kind.label) } ?? ""
        return (m.map { RelayModel.guessVendorName($0) + " · " } ?? "") + id + kind
    }
}

extension RelayModel {
    static func guessVendorName(_ m: CreaDuckKit.Model) -> String { m.vendor != "other" ? m.vendorName : guessVendor(m.id).1 }
}

extension CreaDuckKit {
    /// CreaDuck 这一步会用哪个模型（不可用时为 nil）
    func modelFor(_ s: Solution, via: Selection) -> String? {
        let list = catalog[s] ?? []
        if let m = via.model, list.contains(where: { $0.id == m }) { return m }
        return model(for: s)
    }
}
