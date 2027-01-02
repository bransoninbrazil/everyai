// 设置首页「账号与 AI 模型」里的一步：用 CreaDuckKit 的统一组件 CDKStepCard，EVERYAI 只负责选择的保存和「其他服务商」界面
import SwiftUI

struct StepCard: View {
    var index: Int
    var tier: Tier
    var step: Step
    @ObservedObject var s = Store.shared
    @ObservedObject var cd = CreaDuck.shared

    var body: some View {
        CDKStepCard(index: index, title: step.title, solution: step.solution, kit: cd.kit, connected: s.hasRelayKey,
                    local: step.local ? T("本机识别（免费）") : nil,
                    selection: Binding(get: { s.selection(tier, step.solution) }, set: { s.setSelection($0, tier, step.solution) }),
                    t: { T($0) }) {
            ProviderView()
        }
    }
}
