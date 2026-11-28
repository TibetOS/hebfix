import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How to convert")
                .font(.headline)
            Text(
                """
                Select text, then right-click and choose Convert Keyboard Layout \
                (or use the Services keyboard shortcut if you assigned one).

                Optional shortcut: System Settings → Keyboard → Keyboard Shortcuts → Services \
                → Text → Convert Keyboard Layout → assign ⌃⌥H (or another chord).

                When the front app has no Services support, copy the text, choose \
                Convert Clipboard from the HebFix menu-bar icon, then paste.

                Never approve System & App Protection Override. HebFix does not need \
                Accessibility or Input Monitoring.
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
