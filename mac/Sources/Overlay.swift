// 桌面透明特效：五指时整块屏幕分成五个档位区，按住说话时底部显示状态
import AppKit
import SwiftUI

final class Overlay {
    static let shared = Overlay()
    private var panel: NSPanel?
    private var visible = false

    static var disabled = false
    func sync() {
        if Overlay.disabled { return }
        let show = Engine.shared.phase != .idle
        if show == visible { return }
        visible = show
        show ? present() : dismiss()
    }

    private func present() {
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) } ?? NSScreen.main
        guard let screen else { return }
        if panel == nil {
            let p = NSPanel(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = false
            p.level = .screenSaver
            p.ignoresMouseEvents = true
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            p.contentView = NSHostingView(rootView: OverlayView())
            panel = p
        }
        guard let p = panel else { return }
        p.setFrame(screen.frame, display: true)
        p.alphaValue = 0
        p.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { ctx in ctx.duration = 0.18; p.animator().alphaValue = 1 }
    }

    private func dismiss() {
        guard let p = panel else { return }
        NSAnimationContext.runAnimationGroup({ ctx in ctx.duration = 0.25; p.animator().alphaValue = 0 },
                                             completionHandler: { if !self.visible { p.orderOut(nil) } })
    }
}

enum SlotStyle {
    static let colors: [Color] = [
        Color(red: 0.55, green: 0.45, blue: 1.0),   // 智能推荐
        Color(red: 0.25, green: 0.75, blue: 0.95),
        Color(red: 0.30, green: 0.85, blue: 0.60),
        Color(red: 1.00, green: 0.62, blue: 0.30),
        Color(red: 1.00, green: 0.42, blue: 0.62),   // 自由
    ]
    static let icons = ["sparkles", "1.circle", "2.circle", "3.circle", "wand.and.stars"]
}

struct OverlayView: View {
    @ObservedObject var e = Engine.shared
    @ObservedObject var s = Store.shared

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                if e.trigger == .gesture {
                    Color.black.opacity(0.10)
                    slots
                }
                status
                    .padding(.bottom, geo.size.height * 0.10)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    // MARK: 五个档位区
    private var slots: some View {
        HStack(spacing: 0) {
            ForEach(0..<Store.slotCount, id: \.self) { i in
                let on = i == e.slot
                let c = SlotStyle.colors[i]
                ZStack {
                    if on {
                        LinearGradient(colors: [c.opacity(0), c.opacity(0.28), c.opacity(0)],
                                       startPoint: .top, endPoint: .bottom)
                        RadialGradient(colors: [c.opacity(0.30), .clear], center: .center, startRadius: 10, endRadius: 360)
                    }
                    VStack(spacing: 10) {
                        Image(systemName: SlotStyle.icons[i])
                            .font(.system(size: on ? 40 : 22, weight: .medium))
                        Text(s.slotName(i))
                            .font(.system(size: on ? 34 : 18, weight: on ? .bold : .medium, design: .rounded))
                        if i == 0, let ctx = e.context {
                            Text("→ \(ctx.pick.name)")
                                .font(.system(size: on ? 20 : 13, weight: .semibold, design: .rounded))
                            if on {
                                Text(ctx.pick.reason).font(.system(size: 13)).opacity(0.8)
                            }
                        }
                        if i == 4 && on {
                            Text(T("说什么就做什么")).font(.system(size: 14)).opacity(0.8)
                        }
                    }
                    .foregroundStyle(.white)
                    .opacity(on ? 1 : 0.5)
                    .shadow(color: .black.opacity(0.55), radius: 10)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .trailing) {
                    if i < Store.slotCount - 1 { Rectangle().fill(.white.opacity(0.10)).frame(width: 1) }
                }
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: e.slot)
        .environment(\.layoutDirection, .leftToRight)   // 档位顺序跟旋转方向一致，不随语言翻转
    }

    // MARK: 底部状态
    @ViewBuilder private var status: some View {
        HStack(spacing: 12) {
            switch e.phase {
            case .choosing:
                Image(systemName: "hand.point.up.left").foregroundStyle(.secondary)
                if !InputTap.shared.active {
                    Text(T("还没有辅助功能权限，按下不会录音。去「系统设置 › 隐私与安全性 › 辅助功能」打开 EVERYAI"))
                        .foregroundStyle(.orange)
                } else {
                    Text(e.trigger == .gesture ? T("转动换档 · 按下说话 · 选中文字后单击直接处理") : "")
                }
            case .recording:
                LevelBars(level: e.level).frame(width: 38, height: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(e.partial.isEmpty ? T("正在听…") : (e.partial.count > 60 ? "…" : "") + String(e.partial.suffix(60)))
                        .lineLimit(2)
                    HStack(spacing: 6) {
                        Text(modeLine)
                        let left = Int(SpeechRecorder.maxSeconds) - e.recordSeconds
                        Text(left <= 10 ? T("还剩 {0} 秒", left) : T("{0} 秒", e.recordSeconds))
                            .foregroundStyle(left <= 10 ? .orange : .secondary)
                    }
                    .font(.caption).foregroundStyle(.secondary)
                }
            case .processing(let m):
                ProgressView().controlSize(.small)
                Text(m)
            case .done(let m):
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text(m)
            case .failed(let m):
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                Text(m)
            case .idle:
                EmptyView()
            }
        }
        .font(.system(size: 16, weight: .medium))
        .padding(.horizontal, 22).padding(.vertical, 14)
        .frame(maxWidth: 640)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(SlotStyle.colors[e.slot].opacity(0.6), lineWidth: 1))
        .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
        .opacity(e.phase == .idle ? 0 : 1)
        .environment(\.layoutDirection, L10n.direction)
    }

    private var modeLine: String {
        if e.trigger == .hotkey { return T("听写 · 松开后原话写进输入框") }
        var name = s.slotName(e.slot)
        if e.slot == 0, let p = e.context?.pick { name += " → \(p.name)" }
        if e.selectionCount > 0 { return T("{0} · 将处理选中的 {1} 个字（不说话就按档位处理）", name, e.selectionCount) }
        return name
    }
}

struct LevelBars: View {
    var level: Float
    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                let k: [CGFloat] = [0.5, 0.8, 1.0, 0.8, 0.5]
                Capsule().fill(Color.accentColor)
                    .frame(width: 4, height: max(4, 22 * CGFloat(level) * k[i]))
            }
        }
        .animation(.easeOut(duration: 0.08), value: level)
    }
}
