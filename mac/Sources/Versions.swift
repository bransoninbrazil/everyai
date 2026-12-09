// 输入框的版本历史：记的是「整个输入框」每次被 AI 改完后的样子，只往后加，不删。
// 右 ⌘ + ↑ / ↓ 切换时整框替换，不依赖光标位置；按回车发出后清空。
import AppKit

final class Versions {
    static let shared = Versions()

    struct V { var field: String; var piece: String? }   // piece = 这一版里 AI 写进去的那段

    private let lock = NSLock()
    private var pid: pid_t = 0
    private var items: [V] = []
    private var hasOriginal = false
    private var index = -1

    private func norm(_ s: String) -> String {
        s.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// AI 动手前调用：拿到输入框现在的样子。返回「应该被这次结果替换掉的上一段 AI 文字」（没有就是 nil）
    func before(pid p: pid_t, field: String?, hasSelection: Bool) -> String? {
        lock.withLock {
            guard let f = field else { return nil }
            if p != pid || items.isEmpty {
                pid = p
                items = []
                hasOriginal = !norm(f).isEmpty
                if hasOriginal { items.append(V(field: f, piece: nil)) }
                index = items.count - 1
                return nil
            }
            // 你手动改过：把改过的样子也记成一版，不丢
            if index >= 0, norm(items[index].field) != norm(f) {
                items.append(V(field: f, piece: nil))
                index = items.count - 1
            }
            guard !hasSelection, index >= 0, let piece = items[index].piece,
                  f.range(of: piece, options: .backwards) != nil else { return nil }
            return piece
        }
    }

    /// AI 写完后调用：新的一版接在最后
    func after(pid p: pid_t, field: String, piece: String) {
        lock.withLock {
            if p != pid { pid = p; items = []; hasOriginal = false }
            if let last = items.last, norm(last.field) == norm(field) { index = items.count - 1; return }
            items.append(V(field: field, piece: piece))
            index = items.count - 1
        }
    }

    func reset() { lock.withLock { items = []; index = -1; pid = 0; hasOriginal = false } }

    var frontmostMatches: Bool {
        let fp = NSWorkspace.shared.frontmostApplication?.processIdentifier ?? -1
        return lock.withLock { items.count > 1 && fp == pid }
    }

    func resetIfFrontmost() {
        let fp = NSWorkspace.shared.frontmostApplication?.processIdentifier ?? -1
        if lock.withLock({ fp == pid }) { reset() }
    }

    /// 后台线程：dir = -1 上一版，+1 下一版
    func step(_ dir: Int) {
        let cur = ContextReader.readField()
        let plan: (target: String, label: String)? = lock.withLock {
            guard index >= 0, index < items.count else { return nil }
            // 切换前你手动改过：先把现在的样子存成新的一版
            if let c = cur, norm(c) != norm(items[index].field), !items.contains(where: { norm($0.field) == norm(c) }) {
                items.append(V(field: c, piece: nil))
                index = items.count - 1
            }
            let ni = index + dir
            guard ni >= 0, ni < items.count else { return nil }
            index = ni
            let label = (hasOriginal && ni == 0) ? T("原文") : T("第 {0} 版", ni + 1)
            return (items[ni].field, T("{0} / 共 {1} 版", label, items.count))
        }
        guard let p = plan else {
            Engine.shared.flashAsync(dir < 0 ? T("已到第一条指令") : T("已经是最新一条"), ok: false)
            return
        }
        ContextReader.writeField(p.target)
        Engine.shared.flashAsync(p.label, ok: true)
    }
}
