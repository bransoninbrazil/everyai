// 设计稿 1.0 的颜色、尺寸和五个档位角色（Codex 交付的 EVERYAI-UI-Kit / Specs/tokens.json）
import AppKit
import SwiftUI

enum Theme {
    /// 浅色 / 深色自动切换的颜色
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { a in
            let v = a.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
    static let paper = dyn(0xFFFFFF, 0x1C1C26)
    static let ink = dyn(0x1C1C2B, 0xFCFBFF)
    static let text = dyn(0x373749, 0xE1E5EE)
    static let muted = dyn(0x68697C, 0xADB5C8)
    static let edge = dyn(0xE5E6EF, 0x393946)
    static let soft = dyn(0xF6F6FA, 0x272834)
    static let tint = dyn(0xEFEBFF, 0x372E55)
    static let blue = dyn(0x6040D4, 0xBAAEFF)
    static let action = dyn(0x6546E9, 0x7151E4)
    static let red = dyn(0xC63845, 0xFFA0AD)
    static let rose = dyn(0xFFF0F1, 0x482431)
    static let green = dyn(0x007D60, 0x5ADDB6)
    static let mint = dyn(0xE5F8F1, 0x163C37)
    static let amber = dyn(0x9A560C, 0xFFC481)
    static let cream = dyn(0xFFF4E4, 0x3F3028)

    /// 五个档位的主色：智能推荐 / 档 1 / 档 2 / 档 3 / 自由
    static let slotHex: [UInt32] = [0x7959F6, 0x1685FA, 0x08B992, 0xFF9044, 0xF45D96]
    static func slot(_ i: Int) -> Color { Color(hex: slotHex[max(0, min(4, i))]) }
    /// 选中档位的浅底
    static func slotSoft(_ i: Int) -> Color { slot(i).opacity(0.14) }

    static let timingAppear = 0.18, timingHide = 0.25, timingTransition = 0.28

    /// 档位角色（Resources/UI/Slot-N.svg）
    private static var cache: [Int: NSImage] = [:]
    static func character(_ i: Int) -> NSImage {
        let k = max(0, min(4, i))
        if let c = cache[k] { return c }
        let img = Bundle.main.url(forResource: "Slot-\(k)", withExtension: "svg", subdirectory: "UI").flatMap { NSImage(contentsOf: $0) }
            ?? ProcessInfo.processInfo.environment["EVERYAI_UI"].flatMap { NSImage(contentsOfFile: "\($0)/Slot-\(k).svg") }
            ?? NSImage(systemSymbolName: "circle.fill", accessibilityDescription: nil)!
        cache[k] = img
        return img
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// 档位角色图
struct SlotCharacter: View {
    var slot: Int
    var size: CGFloat
    var body: some View {
        Image(nsImage: Theme.character(slot)).resizable().interpolation(.high)
            .aspectRatio(contentMode: .fit).frame(width: size, height: size * 0.88)
            .accessibilityHidden(true)
    }
}
