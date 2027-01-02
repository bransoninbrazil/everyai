import SwiftUI
// EVERYAI 登录、积分、订阅和实时语音的测试：连假中转站，用临时用户目录，不弹窗口、不开浏览器。由 tests/run.sh 编译运行
import AppKit
import Combine
setbuf(stdout, nil)
MainActor.assumeIsolated { _ = NSApplication.shared.setActivationPolicy(.prohibited) }   // 不进程序坞
let home = CommandLine.arguments[1], root = CommandLine.arguments[2]
let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].path
guard support.hasPrefix(home), MainActor.assumeIsolated({ CreaDuckHub.dir.path }).hasPrefix(home), root.hasPrefix("http://127.0.0.1:"),
      Bundle.main.bundleIdentifier != Moved.newID else { print("✗ 没有隔离，停下：\(support)"); exit(2) }
UserDefaults.standard.set(root + "/v1", forKey: "relayBase")
var failed = 0
func check(_ ok: Bool, _ name: String, _ more: Any? = nil) { print((ok ? "✓ " : "✗ ") + name + (ok ? "" : more.map { "：\($0)" } ?? "")); if !ok { failed += 1 } }
final class Box<T>: @unchecked Sendable {
    private let l = NSLock(); private var v: T
    init(_ v: T) { self.v = v }
    func with<R>(_ f: (inout T) -> R) -> R { l.withLock { f(&v) } }
    var get: T { with { $0 } }
}
func nap(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }
@MainActor func until(_ s: Double = 5, _ f: () -> Bool) async -> Bool { let t = Date(); while !f() { if Date().timeIntervalSince(t) > s { return false }; await nap(0.02) }; return true }
func web(_ p: String) async -> [String: Any] { ((try? await URLSession.shared.data(from: URL(string: root + p)!)).flatMap { try? JSONSerialization.jsonObject(with: $0.0) as? [String: Any] }) ?? [:] }
func seen(_ s: String) async -> Int { ((await web("/_seen"))["seen"] as? [String] ?? []).filter { $0 == s }.count }

Task { @MainActor in
    let s = Store.shared, cd = CreaDuck.shared, kit = cd.kit
    let hubFile = CreaDuckHub.dir.appendingPathComponent("hub.key")
    try! FileManager.default.createDirectory(at: CreaDuckHub.dir, withIntermediateDirectories: true)
    func hub(_ k: String?) { if let k { try! Data(k.utf8).write(to: hubFile, options: .atomic) } else { try? FileManager.default.removeItem(at: hubFile) } }
    do {   // 出厂档位：新用户是中性的，以前用过的人保留原来的葡语档
        let d = UserDefaults(suiteName: home + "/slot-new")!, o = UserDefaults(suiteName: home + "/slot-old")!
        UserDefaults.standard.set("zh-Hans", forKey: "uiLanguage")
        let new = Store.keepOldSecond(Store.loadItems(d), d); o.set(true, forKey: "degMigrated2")
        let old = Store.keepOldSecond(Store.loadItems(o), o), again = Store.keepOldSecond(Store.loadItems(o), o)
        check(new.map(\.name) == ["智能推荐", "中英互译", "译成日语", "润色", "自由"], "新用户出厂五档", new.map(\.name))
        check(old[2].name == "译成葡语" && old[2].prompt.contains("葡萄牙语") && again == old, "以前用过的人：葡语档保留，重开不变", old.map(\.name))
        var mine = KnobItem.defaults(); mine[2].edit(name: "我的"); let e = UserDefaults(suiteName: home + "/slot-mine")!
        e.set(true, forKey: "degMigrated2"); e.set(try! JSONEncoder().encode(mine), forKey: "knobItems")
        check(Store.keepOldSecond(Store.loadItems(e), e) == mine, "自己改过的档不动")
        UserDefaults.standard.removeObject(forKey: "uiLanguage")
    }
    do {   // 0.4.3 换软件标识：旧设置接过来，只做一次，已有的不覆盖
        let A = home + "/moved-old", B = home + "/moved-new", o = UserDefaults(suiteName: A)!, n = UserDefaults(suiteName: B)!
        o.set("pro", forKey: "tierDefault"); o.set(7.0, forKey: "degreesPerSlot"); o.set("old", forKey: "tone"); o.set(Data([1]), forKey: Moved.oldID + ":queue"); n.set("mine", forKey: "tone")
        Moved.settings(from: A, into: B, n)
        check(n.string(forKey: "tierDefault") == "pro" && n.double(forKey: "degreesPerSlot") == 7 && n.string(forKey: "tone") == "mine", "换标识：旧设置接过来，新设置里已有的不覆盖")
        check(n.object(forKey: Moved.oldID + ":queue") == nil && o.string(forKey: "tierDefault") == "pro", "换标识：广告位的旧键不搬，旧设置原样留着")
        o.set("ultra", forKey: "tierDefault"); n.removeObject(forKey: "degreesPerSlot"); Moved.settings(from: A, into: B, n)
        check(n.string(forKey: "tierDefault") == "pro" && n.object(forKey: "degreesPerSlot") == nil, "换标识：只接一次")
        let apps = URL(fileURLWithPath: home + "/moved-apps"), f = apps.appendingPathComponent(Moved.oldID + ".json"), me = URL(fileURLWithPath: "/Applications/Me.app")
        try! FileManager.default.createDirectory(at: apps, withIntermediateDirectories: true)
        func reg(_ p: String) { try! JSONSerialization.data(withJSONObject: ["path": p]).write(to: f) }
        reg(home); Moved.registration(in: apps, app: me); check(FileManager.default.fileExists(atPath: f.path), "换标识：旧登记指着另一个还在的软件，不动")
        reg(me.path); Moved.registration(in: apps, app: me); check(!FileManager.default.fileExists(atPath: f.path), "换标识：旧登记指着自己，清掉")
        o.removePersistentDomain(forName: A); n.removePersistentDomain(forName: B)
    }
    guard kit.base == root + "/v1" else { print("✗ 没连到假中转站：\(kit.base)"); exit(2) }
    CreaDuckHub.hubInstalled = { true }
    kit.onLowBalance = nil; kit.onBalanceRestored = nil     // 不弹积分气泡
    let off = Box(0), ads = Box(0); var bag = Set<AnyCancellable>()
    cd.objectWillChange.sink { if !Thread.isMainThread { off.with { $0 += 1 } } }.store(in: &bag)
    s.objectWillChange.sink { if !Thread.isMainThread { off.with { $0 += 1 } } }.store(in: &bag)
    NotificationCenter.default.addObserver(forName: Adslot.changed, object: nil, queue: nil) { _ in ads.with { $0 += 1 } }

    print("== 账号、积分、订阅")
    await cd.followHub()
    check(!s.hasRelayKey && cd.hub == .needLogin, "没登录：等 CREADUCK-API 登录", cd.hub as Any)
    CreaDuckHub.hubInstalled = { false }; await cd.followHub()
    cd.useKey("sk-test-0000")
    check(await until { cd.available == 12.5 } && cd.email == "tester@example.com", "手动填密钥：看到邮箱和积分", cd.available as Any)
    check(cd.subscription?.active == true && cd.subscription?.plan == "年付" && kit.isSubscriber, "订阅状态传到设置页")
    check(await until { !s.relayModels.isEmpty && !cd.sttModels.isEmpty && !cd.omniModels.isEmpty }, "三类模型目录都有")
    let n0 = ads.get
    let r = try? await cd.chat(system: "s", user: "你好", via: .init(model: "demo-chat-flash"))
    check(r?.contains("你好") == true, "文字处理一句", r as Any)
    check(await until { cd.available == 12 }, "调用后积分自动更新", cd.available as Any)
    _ = await web("/_sub?on=0"); _ = await kit.refreshAccount()
    check(await until { cd.subscription?.active == false } && ads.get > n0, "订阅变了：界面跟着变，广告位收到刷新")
    _ = await web("/_sub?on=1"); await cd.refresh()
    check(cd.subscription?.active == true, "刷新后又是订阅中")

    print("== 取消和超时")
    let t = Task { try await cd.chat(system: "s", user: "stall", via: .init(model: "demo-chat-flash")) }
    await nap(0.3); t.cancel()
    do { _ = try await t.value; check(false, "取消应抛错") } catch { check(CreaDuck.isCancelled(error), "取消认得出来，不当成出错", error) }
    do { _ = try await kit.generateImage(prompt: "slow", model: "demo-seedream-flash", timeout: 0.4); check(false, "应超时") }
    catch { check(CreaDuck.message(error) == T("连接超时了，请稍后再试") && CreaDuck.wrap(error).localizedDescription == T("连接超时了，请稍后再试"), "超时给出明白的提示", error) }

    print("== 断线和连不上")
    let lost = T("网络断了或连不上服务器，请再试一次"), chats = await seen("POST /v1/chat/completions")
    do { _ = try await cd.chat(system: "s", user: "drop", via: .init(model: "demo-chat-flash")); check(false, "应断线") }
    catch { check(error.localizedDescription == lost && CreaDuck.message(error) == lost, "中途断线：给出明白的提示", error) }
    check(await seen("POST /v1/chat/completions") == chats + 1, "断线后没有自动重发")
    let nobody = CreaDuckKit(config: .init(client: "T", scene: "t", base: "http://127.0.0.1:1/v1"), store: Mem("sk-x"))
    do { _ = try await nobody.chat(system: "s", user: "x", model: "m"); check(false, "应连不上") }
    catch { check(CreaDuck.message(error) == lost, "连不上服务器：给出明白的提示", error) }
    for c in [URLError.Code.notConnectedToInternet, .cannotFindHost, .dnsLookupFailed] where CreaDuck.message(URLError(c)) != lost { check(false, "断网提示 \(c.rawValue)") }
    check(CreaDuck.netMessage(URLError(.badServerResponse)) == nil && CreaDuck.netMessage(LLMError.empty) == nil, "别的错误不当成断网")
    let tables = (try? JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: "Resources/l10n.json")))) as? [String: [String: String]]
    let miss = L10n.languages.map(\.code).filter { $0 != "zh-Hans" && (tables?["网络断了或连不上服务器，请再试一次"]?[$0] ?? "").isEmpty }
    check(tables != nil && miss.isEmpty, "提示有 11 种语言", miss)

    print("== 其他服务商")
    Providers.shared.update("custom") { $0.base = root + "/custom"; $0.model = "c-1"; $0.models = ["c-1"] }
    Providers.shared.setKey("custom", "custom-key"); Providers.shared.current = "custom"
    let c = try? await cd.chat(system: "s", user: "自配", via: .init(source: .custom, endpoint: "current"))
    check(c == "custom:c-1:自配", "走自己配的那家", c as Any)
    do { _ = try await Providers.shared.chat(system: "s", user: "drop"); check(false, "应断线") }
    catch { check(CreaDuck.message(error) == lost, "自己配的服务断线：同样的提示", error) }

    print("== 自己断开")
    CreaDuckHub.hubInstalled = { true }; hub("sk-hub-a")
    let rv = await seen("POST /v1/account/revoke")
    cd.disconnect()
    check(!s.hasRelayKey && (s.relayKey ?? "").isEmpty && cd.email.isEmpty && cd.available == nil && cd.subscription == nil, "点断开：本机密钥马上删掉，界面马上清空")
    let gone = await until { kit.account == nil }
    let rv2 = await seen("POST /v1/account/revoke")
    check(gone && rv2 == rv + 1, "旧密钥在服务器上作废", [rv, rv2])
    let issued = await seen("POST /v1/account/app-key")
    await cd.followHub(); await nap(0.3)
    let issued2 = await seen("POST /v1/account/app-key")
    check(!s.hasRelayKey && issued2 == issued && cd.hub == nil, "再次启动：CREADUCK-API 登着，也不自动登录")
    cd.connect()
    check(await until { cd.state == .idle && s.hasRelayKey && cd.email == "a@example.com" }, "点登录：跟随 CREADUCK-API 恢复", cd.email)
    check(await seen("POST /device/start") == 0, "没有开浏览器授权")
    check(cd.hub == .managed && s.relayKey != "sk-hub-a", "账号由 CREADUCK-API 管理，用的是软件自己的密钥")
    let before = await seen("POST /v1/account/revoke")
    cd.disconnect(); cd.connect()
    let ok = await until { cd.state == .idle && s.hasRelayKey }; await nap(0.3)
    let after = await seen("POST /v1/account/revoke")
    check(ok && s.hasRelayKey && after == before + 1, "刚断开马上登录：新密钥没有被一起清掉")
    hub(nil); await cd.followHub()
    check(await until { !s.hasRelayKey && cd.email.isEmpty && cd.subscription == nil }, "CREADUCK-API 退出：这里一并断开")
    hub("sk-hub-b"); async let a1: Void = cd.followHub(); async let a2: Void = cd.followHub(); _ = await (a1, a2)
    check(await until { cd.email == "b@example.com" }, "CREADUCK-API 换账号登录：自动跟上", cd.email)
    let rv3 = await seen("POST /v1/account/revoke")
    cd.forgetKey(); await nap(0.3); await cd.followHub(); await nap(0.2)
    let rv4 = await seen("POST /v1/account/revoke")
    check(!s.hasRelayKey && rv4 == rv3, "清除密钥：只删本机的，算自己退出，之后也不自动登录", [rv3, rv4])

    print("== 并发：刷新积分、生图、实时语音一起跑")
    CreaDuckHub.hubInstalled = { false }
    cd.useKey("sk-voice"); _ = await until { cd.available == 7 }
    let errs = Box([String]()), done = Box(0), got = Box(0)
    await withTaskGroup(of: Void.self) { g in
        for i in 0..<12 {
            g.addTask { for _ in 0..<5 { _ = await kit.refreshAccount(); _ = kit.account?.available; _ = kit.isSubscriber } }
            g.addTask { for _ in 0..<3 { do { _ = try await kit.generateImage(prompt: "鸭子\(i)", n: 1); done.with { $0 += 1 } } catch { errs.with { $0.append("生图 \(error)") } } } }
            g.addTask { await cd.refresh() }
            g.addTask { do { _ = try await cd.chat(system: "s", user: "自配", via: .init(source: .custom, endpoint: "current")) } catch { errs.with { $0.append("自配 \(error)") } } }
            g.addTask {
                do {
                    let v = try kit.voiceChat(instructions: "短")
                    v.onAudio = { _ in got.with { $0 += 1 } }; v.onText = { _, _ in }; v.onUserText = { _, _ in }
                    v.onError = { c, m in errs.with { $0.append("语音 \(c) \(m)") } }
                    try await v.waitReady(); v.sendAudio(Data(count: 640)); v.sendText("你好"); await nap(0.15)
                    v.onAudio = { _ in got.with { $0 += 1 } }       // 说话途中换回调
                    v.commit(); await nap(0.15); _ = await v.close(); done.with { $0 += 1 }
                } catch { errs.with { $0.append("语音 \(error)") } }
            }
        }
    }
    check(errs.get.isEmpty && done.get == 48 && got.get >= 12, "36 次生图、12 路实时语音、几十次刷新都完成", (errs.get.prefix(3), done.get, got.get))

    print("== 晚设回调")
    let bad = CreaDuckKit(config: .init(client: "T", scene: "t", base: root + "/v1"), store: Mem("sk-wrong"))
    var hits = 0, viaStart = 0
    for i in 0..<20 {
        let v = try! bad.voiceChat(); await nap(i % 2 == 0 ? 0.15 : 0.02)
        let e = Box([String]()); v.onError = { c, _ in e.with { $0.append(c) } }
        if i < 14 { do { try await v.waitReady(timeout: 5) } catch {}; if e.get.first == "invalid_api_key" { hits += 1 } }
        else { v.start(); if await until(3, { e.get.first == "invalid_api_key" }) { viaStart += 1 } }
    }
    check(hits == 14, "连上就报的错，晚设回调也收到，并且在 waitReady 报错之前", hits)
    check(viaStart == 6, "只收不发时用 start()，也收到", viaStart)

    print("== 广告位（真的设置页，默认不显示窗口；假广告服务器）")
    let conf = URLSessionConfiguration.ephemeral; conf.protocolClasses = [FakeAds.self]; Adslot.session = URLSession(configuration: conf)
    let suite = CommandLine.arguments[1] + "/ads-prefs", d = UserDefaults(suiteName: suite)!
    check(Adslot.switchFile.path.hasPrefix(CommandLine.arguments[1]), "（前提）总开关文件在临时文件夹里", Adslot.switchFile.path)
    func open() -> NSWindow {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 720), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.isReleasedWhenClosed = false; w.contentView = NSHostingView(rootView: SettingsView()); w.contentView?.layoutSubtreeIfNeeded(); return w
    }
    try? FileManager.default.createDirectory(at: Adslot.switchFile.deletingLastPathComponent(), withIntermediateDirectories: true)
    Adslot.start(app: Moved.newID, version: "0", isSubscriber: { false }, defaults: d)
    var ev = [String](); Adslot.onEvent = { ev.append($0.event) }
    let w0 = open(); await nap(0.6); check(FakeAds.count("") == 0, "没有 ads.json：打开设置页一个请求都没有", FakeAds.count("")); w0.contentView = nil; w0.close(); await nap(0.5)
    try? Data(#"{"schema":1,"enabled":true}"#.utf8).write(to: Adslot.switchFile, options: .atomic); Adslot.loadSwitch(); await nap(0.5)
    let show = ProcessInfo.processInfo.environment["ADS_WINDOW"] == "1"   // =1：真的把窗口显示出来（电脑没人用时再跑）
    ev = []; let w = open(); if show { NSApp.setActivationPolicy(.accessory); w.orderFrontRegardless() }
    check(await until { ev.contains("impression") }, "开着时新打开设置页：直接出广告", ev)
    SettingsModel.shared.path.append(SettingsPage.lang); await nap(1.5); let inner = ev
    SettingsModel.shared.path.removeLast(); await nap(1.5)
    check(ev.last == "impression", "进里面的页面再退回首页：广告还在，或者重新出来", ev); print("  进里面的页面时：\(inner)，退回后：\(ev)")
    w.close(); check(await until { ev.last == "close" }, "关掉设置窗口：广告收起，记一次离开", ev)
    let c2 = ev.filter { $0 == "impression" }.count; await nap(0.5); Adslot.refresh()   // openSettings 重新显示窗口时会调
    check(await until { ev.filter { $0 == "impression" }.count == c2 + 1 }, "再打开设置窗口：广告重新出来", ev)
    try? FileManager.default.removeItem(at: Adslot.switchFile); Adslot.loadSwitch(); check(await until { ev.last == "close" }, "删掉 ads.json：立刻收起", ev)
    print("  事件：\(ev)"); Adslot.onEvent = nil; d.removePersistentDomain(forName: suite)

    await nap(0.5)
    check(off.get == 0, "界面状态全部在主线程上改", off.get)
    print(failed == 0 ? "EVERYAI 全部通过" : "失败 \(failed) 项"); exit(failed == 0 ? 0 : 1)
}
final class FakeAds: URLProtocol, @unchecked Sendable {
    static let seen = Box([String]())
    static func count(_ s: String) -> Int { seen.get.filter { s.isEmpty || $0 == s }.count }
    static let png = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")!
    override class func canInit(with r: URLRequest) -> Bool { true }
    override class func canonicalRequest(for r: URLRequest) -> URLRequest { r }
    override func startLoading() {
        let u = request.url!; Self.seen.with { $0.append(u.path) }
        let body = u.path == "/v1/config" ? #"{"enabled":true,"app":{"enabled":true,"slots":{"settings.banner":{"enabled":true}}}}"#
            : #"{"token":"t","title":"示例广告","image":"https://ads.gitmefive.com/m/a.png","url":"https://example.com"}"#
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: u, statusCode: 200, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: u.path.hasSuffix(".png") ? Self.png : Data(body.utf8)); client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
final class Mem: CreaDuckKit.KeyStore, @unchecked Sendable { let k: String; init(_ k: String) { self.k = k }; func load() -> String? { k }; func save(_ key: String?) {} }
RunLoop.main.run()
