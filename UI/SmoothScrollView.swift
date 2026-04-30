import SwiftUI

struct SmoothScrollView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Toggle("启用平滑滚动", isOn: $appState.smoothScrollEnabled)
                .disabled(!appState.accessibilityGranted)

            if !appState.accessibilityGranted {
                Label("需要辅助功能权限才能使用平滑滚动", systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.orange)
                    .font(.caption)
            }

            HStack {
                Text("平滑度")
                    .frame(width: 50, alignment: .leading)
                Slider(value: $appState.smoothness, in: 0...1)
                Text("\(Int(appState.smoothness * 100))%")
                    .frame(width: 40, alignment: .trailing)
                    .monospacedDigit()
            }
            .disabled(!appState.smoothScrollEnabled)

            HStack {
                Text("速度")
                    .frame(width: 50, alignment: .leading)
                Slider(value: $appState.speed, in: 0.5...5.0, step: 0.1)
                Text(String(format: "%.1fx", appState.speed))
                    .frame(width: 40, alignment: .trailing)
                    .monospacedDigit()
            }
            .disabled(!appState.smoothScrollEnabled)

            Spacer()
        }
    }
}
