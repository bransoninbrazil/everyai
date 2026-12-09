// 生成 EVERYAI 图标：渐变底 + 白色输入框 + 光标 + 小星光
import AppKit
let out = CommandLine.arguments[1]
func star(_ c: NSPoint, _ r: CGFloat) -> NSBezierPath {
    let p = NSBezierPath()
    for i in 0..<8 {
        let a = CGFloat(i) * .pi / 4 + .pi / 2
        let rr = i % 2 == 0 ? r : r * 0.28
        let pt = NSPoint(x: c.x + cos(a) * rr, y: c.y + sin(a) * rr)
        i == 0 ? p.move(to: pt) : p.line(to: pt)
    }
    p.close(); return p
}
for s in [16, 32, 64, 128, 256, 512, 1024] {
    let img = NSImage(size: NSSize(width: s, height: s))
    img.lockFocus()
    let f = CGFloat(s)
    let bg = NSBezierPath(roundedRect: NSRect(x: f*0.08, y: f*0.08, width: f*0.84, height: f*0.84), xRadius: f*0.2, yRadius: f*0.2)
    NSGradient(colors: [NSColor(calibratedRed: 0.36, green: 0.30, blue: 0.95, alpha: 1),
                        NSColor(calibratedRed: 0.85, green: 0.35, blue: 0.75, alpha: 1)])!.draw(in: bg, angle: -45)
    // 输入框
    let box = NSBezierPath(roundedRect: NSRect(x: f*0.20, y: f*0.36, width: f*0.60, height: f*0.24), xRadius: f*0.12, yRadius: f*0.12)
    NSColor.white.withAlphaComponent(0.95).setFill(); box.fill()
    // 光标
    let caret = NSBezierPath(roundedRect: NSRect(x: f*0.29, y: f*0.405, width: f*0.035, height: f*0.15), xRadius: f*0.017, yRadius: f*0.017)
    NSColor(calibratedRed: 0.45, green: 0.32, blue: 0.92, alpha: 1).setFill(); caret.fill()
    // 星光
    NSColor.white.setFill()
    star(NSPoint(x: f*0.70, y: f*0.72), f*0.10).fill()
    star(NSPoint(x: f*0.56, y: f*0.76), f*0.045).fill()
    img.unlockFocus()
    let png = NSBitmapImageRep(data: img.tiffRepresentation!)!.representation(using: .png, properties: [:])!
    if s <= 512 { try! png.write(to: URL(fileURLWithPath: "\(out)/icon_\(s)x\(s).png")) }
    if s >= 32 { try! png.write(to: URL(fileURLWithPath: "\(out)/icon_\(s/2)x\(s/2)@2x.png")) }
}
