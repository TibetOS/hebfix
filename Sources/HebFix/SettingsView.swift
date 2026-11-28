import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: HotKeyModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Hotkey")
                Spacer()
                HotKeyRecorder(model: model)
                Button("Reset") { model.resetToDefault() }
                    .disabled(model.hotKey == .defaultValue)
            }
            Text(model.errorMessage ?? "Select text in any app and press the hotkey to switch it between English and Hebrew.")
                .font(.callout)
                .foregroundStyle(model.errorMessage == nil ? Color.secondary : Color.red)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 400)
    }
}

private struct HotKeyRecorder: View {
    @ObservedObject var model: HotKeyModel

    var body: some View {
        Button {
            model.toggleRecording()
        } label: {
            Text(model.isRecording ? "Type shortcut…" : model.hotKey.displayString)
                .frame(minWidth: 120)
        }
        .tint(model.isRecording ? .accentColor : nil)
        .help(model.isRecording ? "Press a key combination, or Esc to cancel" : "Click to record a new hotkey")
    }
}
