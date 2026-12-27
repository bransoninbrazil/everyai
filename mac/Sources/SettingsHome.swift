// 设置首页（设计稿 1.0 画板 02）：顶部介绍卡 + 「输入偏好」「服务与系统」两组，点进二级页面
import SwiftUI
import AppKit

enum SettingsPage: String, Hashable, CaseIterable {
    case modes, trigger, vocab, ai, perms, lang, help
    var title: String {
        switch self {
        case .modes: return T("旋钮档位")
        case .trigger: return T("触发与语音")
        case .vocab: return T("我的词库")
        case .ai: return T("AI 服务")
        case .perms: return T("系统权限")
        case .lang: return T("语言与显示")
        case .help: return T("怎么用")
        }
    }
    var icon: String {
        switch self {
        case .modes: return "dial.medium"
        case .trigger: return "mic"
        case .vocab: return "book"
        case .ai: return "cloud"
        case .perms: return "checkmark.shield"
        case .lang: return "slider.horizontal.3"
        case .help: return "questionmark.circle"
        }
    }
    /// 图标底色（和档位角色同一套颜色）
    var tint: Int {
        switch self {
        case .modes, .ai: return 0
        case .trigger: return 1
        case .vocab: return 2
        case .perms: return 3
        case .lang, .help: return 4
        }
    }
}

struct HomePage: View {
    @ObservedObject var s: Store
    var perms: Perms
    var vocabCount: Int
    var connected: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // 标题
                HStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 40, height: 40)
                    Text("EVERYAI").font(.system(size: 24, weight: .heavy)).foregroundStyle(Theme.ink)
                    Spacer()
                    NavigationLink(value: SettingsPage.help) {
                        Image(systemName: "questionmark.circle").font(.system(size: 20)).foregroundStyle(Theme.muted)
                    }.buttonStyle(.plain).accessibilityLabel(T("怎么用"))
                }

                hero

                Text(T("输入偏好")).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.ink).padding(.top, 4)
                group([
                    row(.modes, T("排顺序、加减功能、上架下架"), s.slotName(s.slot)),
                    row(.trigger, T("听写快捷键、转动角度和识别语言"), s.hotkey == .off ? T("关闭") : (s.hotkey == .rightCommand ? T("右 ⌘") : T("右 ⌥"))),
                    row(.vocab, T("专有名词与识别纠正"), T("{0} 个词", vocabCount)),
                ])
                group([
                    row(.ai, nil, aiSummary),
                    row(.perms, nil, (perms.ax && perms.mic && perms.speech) ? T("已就绪") : T("需处理"), warn: !(perms.ax && perms.mic && perms.speech)),
                    row(.lang, nil, L10n.languages.first { $0.code == L10n.current }?.name ?? ""),
                ])
                // 广告位：设置页最下面。出厂关闭时是空的，不占位置
                AdSlotView(id: "settings.banner", kind: .banner(.small))
            }
            .padding(.horizontal, 24).padding(.vertical, 20)
        }
        .background(Theme.paper)
        .navigationTitle("EVERYAI")
    }

    private var aiSummary: String {
        let svc = s.provider == .relay ? "CreaDuck" : Providers.shared.active.name
        return "\(svc) · \(s.tierDefault.label)"
    }

    private var hero: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("五指转动，按下说话")).font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.ink)
                Text(T("松开后，结果会写进当前输入框。")).font(.system(size: 13)).foregroundStyle(Theme.muted)
                NavigationLink(value: SettingsPage.help) {
                    Label(T("试一试"), systemImage: "play.fill")
                        .font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.action))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            HStack(spacing: -6) {
                ForEach(0..<5, id: \.self) { i in
                    SlotCharacter(slot: [4, 1, 0, 2, 3][i], size: i == 2 ? 50 : 36)
                        .offset(y: i % 2 == 0 ? 6 : -6)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 21).fill(Theme.tint))
    }

    private func group(_ rows: [AnyView]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                r
                if i < rows.count - 1 { Divider().padding(.leading, 60) }
            }
        }
        .background(RoundedRectangle(cornerRadius: 17).fill(Theme.soft))
    }

    private func row(_ p: SettingsPage, _ sub: String?, _ value: String, warn: Bool = false) -> AnyView {
        AnyView(
            NavigationLink(value: p) {
                HStack(spacing: 12) {
                    Image(systemName: p.icon).font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.slot(p.tint))
                        .frame(width: 34, height: 34)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.slotSoft(p.tint)))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(p.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.ink)
                        if let sub { Text(sub).font(.system(size: 12)).foregroundStyle(Theme.muted).lineLimit(1) }
                    }
                    Spacer()
                    Text(value).font(.system(size: 13)).foregroundStyle(warn ? Theme.amber : Theme.muted).lineLimit(1)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, 14).padding(.vertical, 11)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        )
    }
}
