// 0.4.3 起软件标识从 local.everyai 改为 com.creaduck.everyai：第一次打开时把旧标识下的设置接过来，只做一次
// 词库、密钥放在 ~/Library/Application Support/EVERYAI/，和标识无关，不用搬。旧设置原样留着，不删
import Foundation

enum Moved {
    static let oldID = "local.everyai", newID = "com.creaduck.everyai", doneKey = "movedFromOldID"

    /// 要赶在任何设置被读取之前调用（main.swift 第一行）
    static func run() {
        guard Bundle.main.bundleIdentifier == newID else { return }   // 测试副本不碰真实设置
        settings(from: oldID, into: newID, .standard)
        let apps = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("CreaDuck/apps", isDirectory: true)
        registration(in: apps, app: Bundle.main.bundleURL)
    }

    /// 新标识下已经有的设置不覆盖；广告位的键带着旧标识，不搬
    static func settings(from old: String, into new: String, _ d: UserDefaults) {
        guard !d.bool(forKey: doneKey) else { return }
        d.set(true, forKey: doneKey)
        let mine = d.persistentDomain(forName: new) ?? [:]
        for (k, v) in d.persistentDomain(forName: old) ?? [:] where mine[k] == nil && !k.hasPrefix(oldID + ":") { d.set(v, forKey: k) }
    }

    /// 旧标识留在 CREADUCK-API 里的登记：指着这个软件自己，或指着的软件已经不在了，就清掉，免得列表里出现两个 EVERYAI
    static func registration(in apps: URL, app: URL) {
        let f = apps.appendingPathComponent(oldID + ".json")
        guard let data = try? Data(contentsOf: f), let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let p = j["path"] as? String, p == app.path || !FileManager.default.fileExists(atPath: p) else { return }
        for n in [oldID + ".json", oldID + ".charter.json"] { try? FileManager.default.removeItem(at: apps.appendingPathComponent(n)) }
    }
}
