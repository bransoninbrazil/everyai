// 我的词库：从搜狗用户词库 / 文件 / 手动添加的人名和常用词。
// 用法：1) 交给语音识别优先认  2) 按拼音找出被听错的同音词，提示给 AI 纠正  3) 听写时只对把握大的词自动替换
import Foundation

final class Vocab: ObservableObject {
    static let shared = Vocab()

    @Published private(set) var importedCount = 0
    @Published private(set) var status = ""

    private let lock = NSLock()
    private var imported: [String] = []
    private var all = Set<String>()
    private var index: [String: [String]] = [:]     // 无声调拼音 → 词
    private var manualSet = Set<String>()

    static let sogouUserDict = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/Sogou/InputMethod/SogouPY/sgim_gd_usr.bin")
    static var sogouAvailable: Bool { FileManager.default.fileExists(atPath: sogouUserDict.path) }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EVERYAI", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("vocab.txt")
    }

    var manualWords: [String] {
        Store.shared.manualWords.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { $0.count >= 2 }
    }

    /// 给系统语音识别的优先词（苹果建议不超过 100 个）：手动加的词优先
    var contextual: [String] { Array(manualWords.prefix(100)) }

    // MARK: 加载 / 导入

    func load() {
        DispatchQueue.global(qos: .utility).async {
            let words = (try? String(contentsOf: self.fileURL, encoding: .utf8))?
                .components(separatedBy: "\n").filter { !$0.isEmpty } ?? []
            self.rebuild(imported: words)
            // 导入过本机搜狗词库的话，每次启动顺便同步一次（搜狗会不断学新词）
            if Vocab.sogouAvailable && UserDefaults.standard.bool(forKey: "sogouAutoSync") {
                self.importSogouLocal()
            }
        }
    }

    func importSogouLocal() {
        UserDefaults.standard.set(true, forKey: "sogouAutoSync")
        importFile(Vocab.sogouUserDict, label: T("本机搜狗词库"))
    }

    func importFile(_ url: URL, label: String? = nil) {
        DispatchQueue.main.async { self.status = T("正在读取…") }
        DispatchQueue.global(qos: .userInitiated).async {
            guard let data = try? Data(contentsOf: url) else {
                DispatchQueue.main.async { self.status = T("读不到这个文件") }; return
            }
            var words = Vocab.parseSogouBin(data)
            if words.count < 20 { words = Vocab.parseText(data) }
            guard words.count >= 5 else {
                DispatchQueue.main.async { self.status = T("这个文件里没找到能用的词。支持搜狗词库备份（.bin）和文本词库（.txt）") }
                return
            }
            let merged = Array(NSOrderedSet(array: self.lock.withLock { self.imported } + words)) as! [String]
            try? merged.joined(separator: "\n").write(to: self.fileURL, atomically: true, encoding: .utf8)
            self.rebuild(imported: merged)
            Log.w("词库导入：\(label ?? url.lastPathComponent) \(words.count) 个词，合计 \(merged.count)")
            DispatchQueue.main.async { self.status = T("✓ 从「{0}」读到 {1} 个词", label ?? url.lastPathComponent, words.count) }
        }
    }

    func clearImported() {
        try? FileManager.default.removeItem(at: fileURL)
        rebuild(imported: [])
        status = T("已清空导入的词库")
    }

    /// 手动词改了之后调用
    func manualChanged() { DispatchQueue.global(qos: .utility).async { self.rebuild(imported: self.lock.withLock { self.imported }) } }

    private func rebuild(imported words: [String]) {
        let manual = manualWords
        var idx: [String: [String]] = [:]
        for w in Set(words + manual) where w.count >= 2 && w.count <= 6 {
            let k = Vocab.pinyin(w)
            if !k.isEmpty { idx[k, default: []].append(w) }
        }
        lock.withLock {
            imported = words
            all = Set(words + manual)
            index = idx
            manualSet = Set(manual)
        }
        DispatchQueue.main.async { self.importedCount = words.count }
    }

    // MARK: 拼音与纠错

    static func pinyin(_ s: String) -> String {
        let m = NSMutableString(string: s)
        CFStringTransform(m, nil, kCFStringTransformMandarinLatin, false)
        CFStringTransform(m, nil, kCFStringTransformStripDiacritics, false)
        return (m as String).lowercased()
    }

    private static func isCJK(_ c: Character) -> Bool {
        c.unicodeScalars.allSatisfy { (0x4E00...0x9FFF).contains($0.value) }
    }

    /// 找出读音和词库里某个词一样、字却不一样的片段
    func candidates(in text: String) -> [(from: String, to: String, sure: Bool)] {
        let chars = Array(text)
        var out: [(String, String, Bool)] = []
        var used = Set<Int>()
        let (idx, allW, manual) = lock.withLock { (index, all, manualSet) }
        guard !idx.isEmpty else { return [] }
        for len in stride(from: 4, through: 2, by: -1) where chars.count >= len {
            for i in 0...(chars.count - len) {
                let r = Set(i..<(i + len))
                if !used.isDisjoint(with: r) { continue }
                let seg = chars[i..<(i + len)]
                guard seg.allSatisfy(Vocab.isCJK) else { continue }
                let s = String(seg)
                if allW.contains(s) { continue }           // 本来就是你常用的词，不动
                guard let ws = idx[Vocab.pinyin(s)], ws.count == 1, let w = ws.first, w != s else { continue }
                // 有把握：只有你手动加的词（导入的词太多，只交给 AI 按语境判断）
                out.append((s, w, manual.contains(w)))
                used.formUnion(r)
            }
        }
        return out
    }

    /// 听写用：只替换有把握的
    func autocorrect(_ text: String) -> String {
        var t = text
        for c in candidates(in: text) where c.sure {
            t = t.replacingOccurrences(of: c.from, with: c.to)
            Log.w("词库纠正：\(c.from) → \(c.to)")
        }
        return t
    }

    /// AI 模式用：把可能听错的词告诉 AI，让它按语境决定
    func hint(for text: String) -> String? {
        let cs = candidates(in: text).prefix(12)
        guard !cs.isEmpty else { return nil }
        let pairs = cs.map { "「\($0.from)」可能是「\($0.to)」" }.joined(separator: "、")
        return "\n\n注意：文字来自语音识别，可能把用户常用的人名或专有词听成了同音字。按用户的个人词库，\(pairs)。如果放在语境里说得通，就用后者。"
    }

    // MARK: 解析

    /// 搜狗用户词库 / 备份（.bin）：每条是「拼音长度 + 拼音编号 + ? + 词长度 + 词（UTF-16）」
    static func parseSogouBin(_ d: Data) -> [String] {
        let b = [UInt8](d)
        let n = b.count
        var seen = Set<String>(); var out: [String] = []
        var i = 0
        while i < n - 8 {
            let L = Int(b[i]) | Int(b[i + 1]) << 8
            if L >= 4 && L <= 24 && L % 2 == 0 && i + 2 + L + 4 + L <= n {
                var ok = true
                var k = i + 2
                while k < i + 2 + L { if (Int(b[k]) | Int(b[k + 1]) << 8) >= 600 { ok = false; break }; k += 2 }
                if ok {
                    let j = i + 2 + L + 2
                    let L2 = Int(b[j]) | Int(b[j + 1]) << 8
                    if L2 == L, let w = String(bytes: b[(j + 2)..<(j + 2 + L)], encoding: .utf16LittleEndian),
                       w.count == L / 2, w.allSatisfy(isCJK) {
                        if seen.insert(w).inserted { out.append(w) }
                        i = j + 2 + L
                        continue
                    }
                }
            }
            i += 1
        }
        return out
    }

    /// 文本词库：每行取其中的中文词（去掉拼音、词频），也收英文专有名词
    static func parseText(_ d: Data) -> [String] {
        let encs: [String.Encoding] = [.utf8, .utf16, String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))]
        guard let s = encs.lazy.compactMap({ String(data: d, encoding: $0) }).first else { return [] }
        var seen = Set<String>(); var out: [String] = []
        for line in s.components(separatedBy: .newlines) {
            let l = line.trimmingCharacters(in: .whitespaces)
            if l.isEmpty || l.hasPrefix("#") { continue }
            let cjk = l.split(whereSeparator: { !isCJK($0) }).map(String.init).filter { $0.count >= 2 && $0.count <= 10 }
            let words = cjk.isEmpty && l.count <= 30 && !l.contains("'") ? [l] : cjk
            for w in words where seen.insert(w).inserted { out.append(w) }
        }
        return out
    }
}
