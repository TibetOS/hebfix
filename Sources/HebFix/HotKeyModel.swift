import AppKit
import Carbon.HIToolbox

@MainActor
final class HotKeyModel: ObservableObject {
    @Published private(set) var hotKey = HotKey.load()
    @Published private(set) var isRecording = false
    @Published private(set) var errorMessage: String?

    private let registrar: HotKeyRegistrar
    private var keyMonitor: Any?

    init(onPress: @escaping @MainActor () -> Void) {
        registrar = HotKeyRegistrar(onPress: onPress)
    }

    func activate() {
        guard !registrar.register(hotKey) else { return }
        errorMessage = "\(hotKey.displayString) couldn't be registered. Pick another hotkey."
    }

    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    func stopRecording() {
        guard isRecording else { return }
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        keyMonitor = nil
        isRecording = false
        registrar.register(hotKey)
    }

    func resetToDefault() {
        apply(.defaultValue)
    }

    private func startRecording() {
        errorMessage = nil
        isRecording = true
        // Otherwise pressing the current hotkey would trigger a conversion instead of being recorded.
        registrar.unregister()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.record(event)
            }
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        if Int(event.keyCode) == kVK_Escape {
            stopRecording()
            return
        }
        guard let candidate = HotKey(event: event) else {
            errorMessage = "Include ⌘, ⌃ or ⌥ in the hotkey."
            return
        }
        stopRecording()
        apply(candidate)
    }

    private func apply(_ candidate: HotKey) {
        guard registrar.register(candidate) else {
            errorMessage = "\(candidate.displayString) is unavailable. Try another hotkey."
            registrar.register(hotKey)
            return
        }
        errorMessage = nil
        hotKey = candidate
        candidate.save()
    }
}
