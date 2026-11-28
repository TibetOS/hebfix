import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Convert selection")
                .font(.headline)
            Text(
                """
                Select text in any app, then use the system Services shortcut.

                Enable it once: System Settings → Keyboard → Keyboard Shortcuts → Services \
                → Text → Convert Keyboard Layout. Assign ⌃⌥H (or another shortcut).

                Launch HebFix at least once so the service registers. Launch at Login keeps \
                it available after restart.
                """
            )
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 420)
    }
}
