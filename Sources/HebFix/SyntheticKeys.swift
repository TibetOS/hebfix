import CoreGraphics

enum SyntheticKeys {
    private static let modifierMask: CGEventFlags = [.maskCommand, .maskControl, .maskAlternate, .maskShift]

    static func pressWithCommand(_ keyCode: Int) {
        let source = CGEventSource(stateID: .hidSystemState)
        for isKeyDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(keyCode), keyDown: isKeyDown)
            event?.flags = .maskCommand
            event?.post(tap: .cghidEventTap)
        }
    }

    // The hotkey's own modifiers are usually still held; ⌘C on top of ⌃⌥ would arrive as ⌃⌥⌘C.
    static func waitForModifierRelease(timeout: Duration = .seconds(1)) async {
        let deadline = ContinuousClock.now + timeout
        while !CGEventSource.flagsState(.combinedSessionState).isDisjoint(with: modifierMask),
              ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(15))
        }
    }
}
