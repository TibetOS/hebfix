import Carbon.HIToolbox
import SwiftUI

struct SettingsView: View {
    var onHotkeyChanged: () -> Void

    @State private var excludedText: String = ""
    @State private var hotkeyDisplay: String = ""
    @State private var isRecordingHotkey = false

    var body: some View {
        Form {
            Section("Convert Selection shortcut") {
                HStack {
                    Text(hotkeyDisplay.isEmpty ? "⌃⌥H" : hotkeyDisplay)
                        .font(.body.monospaced())
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(isRecordingHotkey ? "Press keys…" : "Change…") {
                        isRecordingHotkey.toggle()
                    }
                }
                Text("Default is Control-Option-H. Applies globally while HebFix runs.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Section("Excluded apps (bundle IDs)") {
                TextEditor(text: $excludedText)
                    .font(.system(.caption, design: .monospaced))
                    .frame(minHeight: 120)
                HStack {
                    Button("Save exclusions") {
                        saveExclusions()
                    }
                    Button("Reset defaults") {
                        Preferences.shared.resetExclusionsToDefaults()
                        load()
                    }
                }
                Text("HebFix does not buffer or convert in these apps (terminals, password managers).")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Section("Privacy") {
                Text(
                    """
                    Accessibility (and sometimes Input Monitoring) is required so HebFix can \
                    remember physical keys of the current word in RAM and replace selected text \
                    via Accessibility. The buffer is never written to disk; there is no network \
                    or telemetry; typed text is not logged. Secure fields and excluded apps are skipped.

                    HebFix does not switch your keyboard input language.
                    """
                )
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }

            Section("Services (bonus)") {
                Text(
                    """
                    Right-click → Convert Keyboard Layout still works via macOS Services \
                    (no global hotkey required). Optional: System Settings → Keyboard → \
                    Keyboard Shortcuts → Services → assign a shortcut.
                    """
                )
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(width: 480, height: 520)
        .onAppear(perform: load)
        .background(HotkeyRecorderRepresentable(isRecording: $isRecordingHotkey) { keyCode, modifiers in
            Preferences.shared.hotkeyKeyCode = keyCode
            Preferences.shared.hotkeyModifiers = modifiers
            hotkeyDisplay = HotkeyFormatter.display(keyCode: keyCode, modifiers: modifiers)
            isRecordingHotkey = false
            onHotkeyChanged()
        })
    }

    private func load() {
        excludedText = Preferences.shared.excludedBundleIDs.joined(separator: "\n")
        hotkeyDisplay = HotkeyFormatter.display(
            keyCode: Preferences.shared.hotkeyKeyCode,
            modifiers: Preferences.shared.hotkeyModifiers
        )
    }

    private func saveExclusions() {
        let ids = excludedText
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        Preferences.shared.excludedBundleIDs = ids
    }
}

enum HotkeyFormatter {
    static func display(keyCode: UInt32, modifiers: UInt32) -> String {
        var parts: [String] = []
        if modifiers & UInt32(controlKey) != 0 { parts.append("⌃") }
        if modifiers & UInt32(optionKey) != 0 { parts.append("⌥") }
        if modifiers & UInt32(shiftKey) != 0 { parts.append("⇧") }
        if modifiers & UInt32(cmdKey) != 0 { parts.append("⌘") }
        parts.append(keyCodeGlyph(keyCode))
        return parts.joined()
    }

    private static func keyCodeGlyph(_ keyCode: UInt32) -> String {
        let map: [UInt32: String] = [
            0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V",
            11: "B", 12: "Q", 13: "W", 14: "E", 15: "R", 16: "Y", 17: "T",
            31: "O", 32: "U", 34: "I", 35: "P", 37: "L", 38: "J", 40: "K", 45: "N", 46: "M",
        ]
        return map[keyCode] ?? "Key\(keyCode)"
    }
}

/// Invisible view that captures the next key combo while recording.
struct HotkeyRecorderRepresentable: NSViewRepresentable {
    @Binding var isRecording: Bool
    var onRecord: (UInt32, UInt32) -> Void

    func makeNSView(context: Context) -> HotkeyRecorderView {
        let view = HotkeyRecorderView()
        view.onRecord = onRecord
        return view
    }

    func updateNSView(_ nsView: HotkeyRecorderView, context: Context) {
        nsView.onRecord = onRecord
        nsView.isRecording = isRecording
        if isRecording {
            DispatchQueue.main.async {
                nsView.window?.makeFirstResponder(nsView)
            }
        }
    }
}

final class HotkeyRecorderView: NSView {
    var isRecording = false
    var onRecord: ((UInt32, UInt32) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }
        var mods: UInt32 = 0
        if event.modifierFlags.contains(.control) { mods |= UInt32(controlKey) }
        if event.modifierFlags.contains(.option) { mods |= UInt32(optionKey) }
        if event.modifierFlags.contains(.shift) { mods |= UInt32(shiftKey) }
        if event.modifierFlags.contains(.command) { mods |= UInt32(cmdKey) }
        // Require at least one modifier for a global hotkey.
        guard mods != 0 else { return }
        onRecord?(UInt32(event.keyCode), mods)
    }
}
