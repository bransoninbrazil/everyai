// CreaDuck 账户：EVERYAI 对通用模块 CreaDuckKit（../CreaDuckKit，Sources/CreaDuckKit.swift 是它的副本）的界面适配层。
// 登录、积分、充值、断开、按「解决方案」选模型、识别、语音大模型都交给模块；这里只负责界面状态和 EVERYAI 自己的设置。
import AppKit
import Foundation

/// 密钥仍存在 EVERYAI 原来的位置（App Support/EVERYAI/keys/relay_key），老用户不用重新登录
private final class StoreKeys: CreaDuckKit.KeyStore {
    /// 用户点了断开：本机的密钥马上删掉，这一把只留在内存里，给模块去服务器上作废
    var revoking: String? { get { lock.withLock { _revoking } } set { lock.withLock { _revoking = newValue } } }
    private var _revoking: String?
    private let lock = NSLock()
    func load() -> String? {
        if let k = Store.shared.relayKey, !k.isEmpty { return k }
        return revoking
    }
    func save(_ key: String?) { revoking = nil; Store.shared.setRelayKey(key ?? "") }
}

final class CreaDuck: ObservableObject {
    static let shared = CreaDuck()

    enum State: Equatable { case idle, waiting, error(String) }
    @Published var state: State = .idle
    @Published var userCode = ""
    @Published var verifyURL = ""
    @Published var email = UserDefaults.standard.string(forKey: "relayEmail") ?? ""
    @Published var available: Double?
    @Published var lowBalance = false
    /// gitmefive 订阅状态，设置页显示「订阅中」
    @Published var subscription: CreaDuckKit.Subscription?
    @Published var sttModels: [RelayModel] = []
    @Published var omniModels: [RelayModel] = []
    @Published var accountSupported = true
    /// 装了 CREADUCK-API 时账号由它管：managed / needLogin；没装是 nil
    @Published var hub: CreaDuckKit.HubState?

    let kit: CreaDuckKit
    private let keys = StoreKeys()
    private var pollTask: Task<Void, Never>?
    private var signOutTask: Task<Void, Never>?
    private var s: Store { Store.shared }

    init() {
        kit = CreaDuckKit(config: .init(client: "EVERYAI", scene: T("EVERYAI 输入框助手"), returnURL: "everyai://connected",
                                        base: Store.shared.relayBase,
                                        plans: Tier.allCases.map(\.plan), defaultPlan: Store.shared.tierDefault.rawValue),
                          store: keys)
        // 其他服务商：用「其他服务商」页里当前选中的那家（地址、模型、Key 都在 Providers 里）
        // 模块在后台线程问，Providers 归界面管，所以切回主线程读
        kit.endpointResolver = { id in
            func read() -> (CreaDuckKit.Endpoint, String?) {
                let pv = Providers.shared
                let pid = (id == "current" || id.isEmpty) ? pv.current : id
                let c = pv.config(pid)
                return (CreaDuckKit.Endpoint(id: pid, name: c.name, proto: c.proto == .anthropic ? .anthropic : .openai, base: c.base, model: c.model), pv.key(pid))
            }
            return Thread.isMainThread ? read() : DispatchQueue.main.sync(execute: read)
        }
        // 每次经 CreaDuck 调用完模型，模块会自动刷新积分（后台线程回调），切回主线程再更新界面
        kit.onAccountChange = { [weak self] _ in
            Task { @MainActor in self?.syncAccount() }
        }
        // 积分跌破 5 / 用完：程序坞角标 + 图标上方气泡 + 系统通知（CDK 统一组件）
        kit.onLowBalance = { [weak self] a in
            Task { @MainActor in CDKBalanceAlert.show(a, topup: self?.kit.topupURL, lang: L10n.current) }
        }
        kit.onBalanceRestored = { Task { @MainActor in CDKBalanceAlert.clear() } }
    }

    /// 把模块里最新的账户同步到界面；广告位也重新判断（订阅用户不显示）
    @MainActor private func syncAccount() {
        // 已经断开：晚到的回调不算数
        if s.hasRelayKey, let a = kit.account {
            if !a.email.isEmpty, a.email != email { email = a.email; UserDefaults.standard.set(a.email, forKey: "relayEmail") }
            available = a.available
            lowBalance = a.lowBalance
            subscription = a.subscription
        }
        Adslot.refresh()
    }

    @MainActor private func clearAccount() {
        email = ""; available = nil; lowBalance = false; subscription = nil
        UserDefaults.standard.removeObject(forKey: "relayEmail")
        Adslot.refresh()
    }

    /// 接口地址在设置里改过就告诉模块；没改就不动，免得把刚换的密钥写回旧的
    @MainActor private func syncBase() {
        let b = s.relayBase.hasSuffix("/") ? String(s.relayBase.dropLast()) : s.relayBase
        if !b.isEmpty, b != kit.base { kit.setKey(s.relayKey, base: b) }
    }

    /// 装了 CREADUCK-API：账号跟着它走（它登录就自动换成同一账号的密钥，它退出就断开）
    @MainActor func followHub() async {
        let st = await CreaDuckHub.followAccount(kit: kit) { [weak self] st in
            Task { @MainActor in self?.hubChanged(st) }
        }
        hubChanged(st)
    }

    @MainActor private func hubChanged(_ st: CreaDuckHub.AccountState) {
        hub = st.state == .standalone ? nil : st.state
        if let e = st.email { email = e; UserDefaults.standard.set(e, forKey: "relayEmail") }
        if st.changed {
            if s.hasRelayKey {
                s.provider = .relay
                s.relayBase = kit.base
                Log.w("账号已跟随 CREADUCK-API 切换")
                Task { await refresh() }
            } else {
                clearAccount()
                Log.w("CREADUCK-API 已退出登录，这里一并断开")
            }
            Adslot.refresh()   // 登录变了，广告位重新判断（订阅用户不显示）
        }
    }

    /// everyai://connected：从浏览器授权页回来
    func handleReturn() {
        kit.wake()
        Task { @MainActor in if self.s.hasRelayKey && self.state != .waiting { await self.refresh() } }
    }

    // MARK: 一键获取

    func connect() {
        pollTask?.cancel()
        state = .waiting; userCode = ""; verifyURL = ""
        pollTask = Task { @MainActor in
            await signOutTask?.value   // 刚点过断开：等旧密钥作废完，免得把新密钥一起清掉
            do {
                let acc = try await kit.connect(open: { NSWorkspace.shared.open($0) },
                                                onPending: { p in Task { @MainActor in self.userCode = p.userCode; self.verifyURL = p.verifyURL.absoluteString } })
                s.relayBase = kit.base
                s.provider = .relay
                // 授权页上选了版本和模型：直接用上
                if let g = kit.grant {
                    if let p = g.plan, let t = Tier(rawValue: p) { s.tierDefault = t }
                    let tier = s.tierDefault
                    for (sol, m) in g.models {
                        let step = sol == .translate ? Solution.chat : sol
                        s.setSelection(m.map { Selection(model: $0) } ?? Selection(source: .custom, endpoint: "current"), tier, step)
                    }
                }
                email = acc.email; UserDefaults.standard.set(email, forKey: "relayEmail")
                state = .idle
                Log.w("一键获取密钥成功")
                await refresh()
            } catch {
                if Self.isCancelled(error) { state = .idle; return }
                Log.w("一键获取失败：\(error.localizedDescription)")
                state = .error(Self.message(error))
            }
        }
    }

    func cancel() { pollTask?.cancel(); pollTask = nil; state = .idle }

    // MARK: 账户

    /// 刷新积分和模型目录（文字 / 录完再识别 / 语音大模型）
    @MainActor func refresh() async {
        guard s.hasRelayKey else { return }
        syncBase()
        let acc = try? await kit.refresh([.chat, .sttFile, .omni])
        objectWillChange.send()
        accountSupported = acc != nil
        syncAccount()
        let chat = (kit.catalog[.chat] ?? []).map(Self.relayModel)
        if !chat.isEmpty { s.applyRelayModels(chat) }
        sttModels = (kit.catalog[.sttFile] ?? []).map(Self.relayModel)
        omniModels = (kit.catalog[.omni] ?? []).map(Self.relayModel)
    }

    func openTopup() { if let u = kit.topupURL { NSWorkspace.shared.open(u) } }

    /// 用户自己断开：先记住「是用户退出的」（断网或马上关软件也不会丢），下次启动不自动登录，直到再点登录
    @MainActor func disconnect() { signOut(revoke: true) }

    /// 用户清掉手动填的密钥：同样算自己退出，但只删本机的，不去服务器作废
    @MainActor func forgetKey() { signOut(revoke: false) }

    @MainActor private func signOut(revoke: Bool) {
        pollTask?.cancel(); pollTask = nil; state = .idle
        kit.onUserSignOut?()
        let old = s.relayKey, before = signOutTask
        s.setRelayKey("")
        clearAccount()
        signOutTask = Task { @MainActor in
            await before?.value
            if revoke, let old, !old.isEmpty { keys.revoking = old }
            await kit.disconnect()
            Adslot.refresh()
        }
    }

    /// 手动填密钥
    @MainActor func useKey(_ k: String) {
        guard !k.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { forgetKey(); return }
        Task { @MainActor in
            await signOutTask?.value
            s.setRelayKey(k)
            await refresh()
        }
    }

    // MARK: Pro / Ultra

    var sttModel: String? { kit.choices[.sttFile] = s.sttChoice; return kit.model(for: .sttFile) }
    var omniModel: String? { kit.choices[.omni] = s.omniChoice; return kit.model(for: .omni) }

    /// Pro：云端语音转文字
    func transcribe(_ wav: Data, language: String, via: Selection) async throws -> String {
        do { return try await kit.transcribe(wav, via: via, language: language) }
        catch { throw Self.wrap(error) }
    }

    /// Ultra：把录音直接交给语音大模型，一步出结果
    func chatAudio(system: String, text: String, wav: Data, via: Selection) async throws -> String {
        do { return LLM.clean(try await kit.chatAudio(via: via, system: system, text: text, audio: wav)) }
        catch { throw Self.wrap(error) }
    }

    /// 文字模型（CreaDuck 或其他服务商）
    func chat(system: String, user: String, via: Selection) async throws -> String {
        await syncBase()
        do { return LLM.clean(try await kit.chat(.chat, via: via, system: system, user: user)) }
        catch { throw Self.wrap(error) }
    }

    // MARK: 转换

    static func relayModel(_ m: CreaDuckKit.Model) -> RelayModel {
        let g = RelayModel.guessVendor(m.id)
        let known = m.vendor != "other"
        return RelayModel(id: m.id, vendor: known ? m.vendor : g.0, vendorName: known ? m.vendorName : g.1,
                          description: m.description, recommended: m.recommended)
    }

    /// 超时、断网、断线、连不上服务器：换成界面语言的提示；别的错误返回 nil。
    /// 只提示，不自动重发：这时分不清请求到没到，重发可能重复扣积分
    static func netMessage(_ e: Error) -> String? {
        switch (e as? URLError)?.code {
        case .timedOut?: return T("连接超时了，请稍后再试")
        case .notConnectedToInternet?, .networkConnectionLost?, .cannotConnectToHost?, .cannotFindHost?, .dnsLookupFailed?,
             .dataNotAllowed?, .internationalRoamingOff?: return T("网络断了或连不上服务器，请再试一次")
        default: return nil
        }
    }

    /// 模块的报错换成界面语言
    static func message(_ e: Error) -> String {
        if let m = netMessage(e) { return m }
        guard let k = e as? CreaDuckKit.KitError else { return e.localizedDescription }
        switch k {
        case .notConnected: return T("还没填中转站的 Key")
        case .notAvailable(.omni): return T("中转站还没开放语音大模型")
        case .notAvailable: return T("中转站还没开放云端识别")
        case .denied: return T("你在浏览器里取消了授权")
        case .expired: return T("授权超时了，再点一次「一键获取」")
        case .claimed: return T("这次授权的密钥已经被取走了，再点一次「一键获取」")
        case .server(404, _): return T("服务器还没开通一键获取，先用「手动填写密钥」")
        case .server(_, let m): return m
        case .empty: return T("AI 没有返回内容")
        case .badURL: return T("接口地址不对")
        case .hubLogin: return T("请在 CREADUCK-API 登录，登录后这里会自动同步")
        }
    }

    /// 取消（用户取消或任务被取消）不算出错，不提示。Swift 版模块的取消和超时是 URLError.cancelled / .timedOut
    static func isCancelled(_ e: Error) -> Bool { e is CancellationError || (e as? URLError)?.code == .cancelled }

    static func wrap(_ e: Error) -> Error {
        if isCancelled(e) { return CancellationError() }
        guard let k = e as? CreaDuckKit.KitError else {
            if let m = netMessage(e) { return NSError(domain: "EVERYAI", code: 3, userInfo: [NSLocalizedDescriptionKey: m]) }
            return e
        }
        switch k {
        case .server(let c, let m): return LLMError.http(c, m)
        case .empty: return LLMError.empty
        default: return NSError(domain: "EVERYAI", code: 3, userInfo: [NSLocalizedDescriptionKey: message(e)])
        }
    }
}
