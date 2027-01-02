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
    static var colors: [Color] { (0..<5).map(Theme.slot) }
    static let icons = ["sparkles", "1.circle", "2.circle", "3.circle", "wand.and.stars"]
}

/// 桌面浮层（设计稿 1.0）：白色档位横条 + 当前档光柱 + 白色状态条；不抢焦点、鼠标穿透
struct OverlayView: View {
    @ObservedObject var e = Engine.shared
    @ObservedObject var s = Store.shared

    private var recording: Bool { e.phase == .recording }

    var body: some View {
        if s.fullScreenOverlay { ClassicOverlayView() } else { modern }
    }

    private var modern: some View {
        GeometryReader { geo in
            let W = geo.size.width, H = geo.size.height
            let railW = min(recording ? 750 : 880, W - 60), railH: CGFloat = recording ? 92 : 124
            let barW = min(626, W - 40)
            ZStack(alignment: .topLeading) {
                Color.clear
                if e.trigger == .gesture && e.phase != .idle {
                    // 当前档光柱：从屏幕顶端到横条，和档位区间对齐
                    let colW = railW / CGFloat(s.slotCount)
                    let x0 = (W - railW) / 2 + colW * CGFloat(e.slot)
                    LinearGradient(colors: [Theme.slot(e.slot).opacity(0), Theme.slot(e.slot).opacity(0.16)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(width: colW, height: H * 0.80 - railH / 2)
                        .offset(x: x0)
                        .animation(.spring(response: Theme.timingTransition, dampingFraction: 0.85), value: e.slot)
                    rail(width: railW, height: railH)
                        .position(x: W / 2, y: H * 0.80)
                }
                statusBar(width: barW)
                    .position(x: W / 2, y: e.trigger == .gesture ? H * 0.80 + railH / 2 + 62 : H * 0.88)
                    .environment(\.layoutDirection, L10n.direction)
            }
            .frame(width: W, height: H)
            .animation(.spring(response: Theme.timingTransition, dampingFraction: 0.86), value: recording)
        }
        .ignoresSafeArea()
    }

    // MARK: 档位横条（上架的档从左到右，不随语言翻转）

    private func rail(width: CGFloat, height: CGFloat) -> some View {
        let small = height < 100
        return HStack(spacing: 0) {
            ForEach(0..<s.slotCount, id: \.self) { i in
                let on = i == e.slot
                VStack(spacing: small ? 2 : 6) {
                    SlotCharacter(slot: i, size: small ? 40 : 54)
                    Text(s.slotName(i))
                        .font(.system(size: small ? 13 : 16, weight: on ? .bold : .medium))
                        .foregroundStyle(on ? Theme.slot(i) : Theme.text)
                        .lineLimit(1).truncationMode(.tail)
                        .accessibilityLabel(s.slotName(i))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RoundedRectangle(cornerRadius: 21).fill(on ? Theme.slotSoft(i) : .clear).padding(6))
                .overlay(alignment: .topTrailing) {
                    if on {
                        Image(systemName: "checkmark").font(.system(size: 10, weight: .heavy)).foregroundStyle(.white)
                            .frame(width: 22, height: 22).background(Circle().fill(Theme.slot(i)))
                            .overlay(Circle().stroke(Theme.paper, lineWidth: 2))
                            .padding(.top, 10).padding(.trailing, 14)
                    }
                }
            }
        }
        .frame(width: width, height: height)
        .background(RoundedRectangle(cornerRadius: 36).fill(Theme.paper))
        .overlay(RoundedRectangle(cornerRadius: 36).stroke(Theme.edge, lineWidth: 1))
        .shadow(color: .black.opacity(0.16), radius: 24, y: 10)
        .environment(\.layoutDirection, .leftToRight)
        .animation(.spring(response: Theme.timingTransition, dampingFraction: 0.85), value: e.slot)
    }

    // MARK: 状态条

    private func statusBar(width: CGFloat) -> some View {
        HStack(spacing: 16) {
            SlotCharacter(slot: e.trigger == .hotkey ? 0 : e.slot, size: 50)
            leading
            Rectangle().fill(Theme.edge).frame(width: 1, height: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 18, weight: .bold)).foregroundStyle(titleColor).lineLimit(1).truncationMode(.head)
                if !subtitle.isEmpty {
                    Text(subtitle).font(.system(size: 14)).foregroundStyle(Theme.muted).lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if recording {
                let left = Int(SpeechRecorder.maxSeconds) - e.recordSeconds
                Text(String(format: "%02d:%02d", e.recordSeconds / 60, e.recordSeconds % 60))
                    .font(.system(size: 18, weight: .semibold).monospacedDigit())
                    .foregroundStyle(left <= 10 ? Theme.amber : Theme.muted)
            }
        }
        .padding(.leading, 20).padding(.trailing, 26)
        .frame(width: width, height: 82)
        .background(Capsule().fill(Theme.paper))
        .overlay(Capsule().stroke(Theme.edge, lineWidth: 1))
        .shadow(color: .black.opacity(0.14), radius: 22, y: 8)
        .opacity(e.phase == .idle ? 0 : 1)
    }

    @ViewBuilder private var leading: some View {
        switch e.phase {
        case .recording:
            Waveform(level: e.level, color: Theme.slot(e.trigger == .hotkey ? 0 : e.slot)).frame(width: 118, height: 40)
        case .processing:
            Spinner().frame(width: 40, height: 40).background(Circle().fill(Theme.tint))
        case .done:
            Image(systemName: "checkmark").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.green)
                .frame(width: 44, height: 44).background(Circle().fill(Theme.mint))
        case .failed:
            Image(systemName: "exclamationmark").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.red)
                .frame(width: 44, height: 44).background(Circle().fill(Theme.rose))
        default:
            HStack(spacing: 6) {
                Image(systemName: "dial.medium").font(.system(size: 22)).foregroundStyle(Theme.slot(e.slot))
                Image(systemName: "arrow.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            }
        }
    }

    private var modeName: String {
        var n = s.slotName(e.slot)
        if s.slotItem(e.slot)?.kind == .smart, let p = e.context?.pick { n += " → \(p.name)" }
        let tier = s.tier(for: e.slot)
        if tier != .basic { n += " · \(tier.label)" }
        return n
    }

    private var parts: [String] {
        switch e.phase {
        case .done(let m), .failed(let m), .processing(let m): return m.components(separatedBy: " · ")
        default: return []
        }
    }

    private var title: String {
        switch e.phase {
        case .choosing:
            return modeName
        case .recording:
            return e.partial.isEmpty ? T("正在听…") : (e.partial.count > 40 ? "…" : "") + String(e.partial.suffix(40))
        case .done:
            return parts.count > 1 ? T("已写入草稿") : (parts.first ?? "")
        default:
            return parts.first ?? ""
        }
    }

    private var subtitle: String {
        switch e.phase {
        case .choosing:
            if !InputTap.shared.active && !Overlay.disabled { return T("还没有辅助功能权限，按下不会录音。去「系统设置 › 隐私与安全性 › 辅助功能」打开 EVERYAI") }
            return T("五指转动换档，按下说话，松开写入。")
        case .recording:
            if e.trigger == .hotkey { return T("听写 · 松开后原话写进输入框") }
            if e.selectionCount > 0 { return T("{0} · 将处理选中的 {1} 个字（不说话就按档位处理）", modeName, e.selectionCount) }
            return modeName + " · " + T("松开写入")
        case .done:
            return parts.count > 1 ? (parts.dropFirst().joined(separator: " · ") + " · " + T("未发送")) : ""
        case .processing:
            return modeName
        default:
            return ""
        }
    }

    private var titleColor: Color {
        if case .failed = e.phase { return Theme.red }
        if case .choosing = e.phase, e.trigger == .gesture { return Theme.ink }
        return Theme.ink
    }
}

/// 收音波形：按电平驱动的竖条
struct Waveform: View {
    var level: Float
    var color: Color
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            HStack(alignment: .center, spacing: 3) {
                ForEach(0..<14, id: \.self) { i in
                    let wobble = 0.45 + 0.55 * abs(sin(t * 7 + Double(i) * 0.9))
                    Capsule().fill(color)
                        .frame(width: 4, height: max(5, 38 * CGFloat(max(level, 0.08)) * CGFloat(wobble)))
                }
            }
        }
    }
}

struct LevelBars: View {
    var level: Float
    var body: some View { Waveform(level: level, color: Theme.action) }
}

/// 转圈（不用 ProgressView，录屏 / 截图里也能正常显示）
struct Spinner: View {
    var body: some View {
        TimelineView(.animation) { ctx in
            Circle().trim(from: 0.1, to: 0.8)
                .stroke(Theme.action, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 20, height: 20)
                .rotationEffect(.degrees(ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1) * 360))
        }
    }
}


/// 改版前的样式（设置里「界面全屏模式：是」）：五指时整块屏幕分成几个竖条档位区，当前档发光；底部一条半透明状态胶囊
struct ClassicOverlayView: View {
    @ObservedObject var e = Engine.shared
    @ObservedObject var s = Store.shared

    static let colors: [Color] = [
        Color(red: 0.55, green: 0.45, blue: 1.0),
        Color(red: 0.25, green: 0.75, blue: 0.95),
        Color(red: 0.30, green: 0.85, blue: 0.60),
        Color(red: 1.00, green: 0.62, blue: 0.30),
        Color(red: 1.00, green: 0.42, blue: 0.62),
    ]
    private func color(_ i: Int) -> Color { Self.colors[max(0, min(Self.colors.count - 1, i))] }

    /// 档位图标：智能推荐、自由固定，其余按自定义档的序号
    private func icon(_ i: Int) -> String {
        switch s.slotItem(i)?.kind {
        case .smart: return "sparkles"
        case .free: return "wand.and.stars"
        default:
            let n = (0...i).filter { s.slotItem($0)?.kind == .custom }.count
            return n >= 1 && n <= 50 ? "\(n).circle" : "circle"
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                if e.trigger == .gesture && e.phase != .idle {
                    Color.black.opacity(0.10)
                    slots
                    VStack {
                        Text(T("五指转动选择功能"))
                            .font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(Capsule().fill(.black.opacity(0.45)))
                            .padding(.top, geo.size.height * 0.06)
                        Spacer()
                    }
                    .environment(\.layoutDirection, L10n.direction)
                }
                status
                    .padding(.bottom, geo.size.height * 0.10)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }

    private var slots: some View {
        HStack(spacing: 0) {
            ForEach(0..<s.slotCount, id: \.self) { i in
                let on = i == e.slot
                let c = color(i)
                let kind = s.slotItem(i)?.kind
                ZStack {
                    if on {
                        LinearGradient(colors: [c.opacity(0), c.opacity(0.28), c.opacity(0)], startPoint: .top, endPoint: .bottom)
                        RadialGradient(colors: [c.opacity(0.30), .clear], center: .center, startRadius: 10, endRadius: 360)
                    }
                    VStack(spacing: 10) {
                        Image(systemName: icon(i)).font(.system(size: on ? 40 : 22, weight: .medium))
                        Text(s.slotName(i))
                            .font(.system(size: on ? 34 : 18, weight: on ? .bold : .medium, design: .rounded))
                        if kind == .smart, let ctx = e.context {
                            Text("→ \(ctx.pick.name)").font(.system(size: on ? 20 : 13, weight: .semibold, design: .rounded))
                            if on { Text(ctx.pick.reason).font(.system(size: 13)).opacity(0.8) }
                        }
                        if kind == .free && on {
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
                    if i < s.slotCount - 1 { Rectangle().fill(.white.opacity(0.10)).frame(width: 1) }
                }
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: e.slot)
        .environment(\.layoutDirection, .leftToRight)   // 档位顺序跟旋转方向一致，不随语言翻转
    }

    @ViewBuilder private var status: some View {
        HStack(spacing: 12) {
            switch e.phase {
            case .choosing:
                Image(systemName: "hand.point.up.left").foregroundStyle(.secondary)
                if !InputTap.shared.active && !Overlay.disabled {
                    Text(T("还没有辅助功能权限，按下不会录音。去「系统设置 › 隐私与安全性 › 辅助功能」打开 EVERYAI")).foregroundStyle(.orange)
                } else {
                    Text(e.trigger == .gesture ? T("转动换档 · 按下说话 · 选中文字后单击直接处理") : "")
                }
            case .recording:
                Waveform(level: e.level, color: color(e.trigger == .hotkey ? 0 : e.slot)).frame(width: 60, height: 24)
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
                Spinner().frame(width: 22, height: 22)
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
        .overlay(Capsule().stroke(color(e.slot).opacity(0.6), lineWidth: 1))
        .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
        .opacity(e.phase == .idle ? 0 : 1)
        .environment(\.layoutDirection, L10n.direction)
    }

    private var modeLine: String {
        if e.trigger == .hotkey { return T("听写 · 松开后原话写进输入框") }
        var name = s.slotName(e.slot)
        if s.slotItem(e.slot)?.kind == .smart, let p = e.context?.pick { name += " → \(p.name)" }
        let tier = s.tier(for: e.slot)
        if tier != .basic { name += " · \(tier.label)" }
        if e.selectionCount > 0 { return T("{0} · 将处理选中的 {1} 个字（不说话就按档位处理）", name, e.selectionCount) }
        return name
    }
}
