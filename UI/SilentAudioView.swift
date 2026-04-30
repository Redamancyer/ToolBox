import SwiftUI

struct SilentAudioView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Toggle("启用音频播放", isOn: $appState.silentAudioEnabled)

            HStack {
                Text("音量")
                    .frame(width: 50, alignment: .leading)
                Slider(value: $appState.audioVolume, in: 0...1)
                Text("\(Int(appState.audioVolume * 100))%")
                    .frame(width: 40, alignment: .trailing)
                    .monospacedDigit()
            }
            .disabled(!appState.silentAudioEnabled)

            Text("音量为 0 时播放无声音频，音量大于 0 时播放测试音（440Hz）")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()
        }
    }
}
