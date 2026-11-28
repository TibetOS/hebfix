import AppKit
import Carbon
import CoreGraphics
import HebFixCore

/// Listen-only CGEventTap that buffers physical keystrokes for the current/last word.
/// The tap source is installed on the main run loop.
final class KeyboardMonitor: @unchecked Sendable {
    var onDoubleTapShift: (() -> Void)?

    private let lock = NSLock()
    private var _buffer = WordBuffer()
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var shiftDetector = DoubleTapShiftDetector(window: 0.4)
    private var isShiftDown = false
    private var shiftUsedForTyping = false
    private var appSwitchObserver: NSObjectProtocol?
    private var _isEnabled = true

    var isEnabled: Bool {
        get { lock.heb_withLock { _isEnabled } }
        set {
            lock.heb_withLock {
                _isEnabled = newValue
                if !newValue {
                    _buffer.clearAll()
                    shiftDetector.reset()
                }
            }
        }
    }

    var buffer: WordBuffer {
        lock.heb_withLock { _buffer }
    }

    func start() -> Bool {
        if eventTap != nil { return true }

        let mask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.otherMouseDown.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let monitor = Unmanaged<KeyboardMonitor>.fromOpaque(refcon).takeUnretainedValue()
            monitor.process(type: type, event: event)
            return Unmanaged.passUnretained(event)
        }

        let refcon = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: refcon
        ) else {
            return false
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        CGEvent.tapEnable(tap: tap, enable: true)

        appSwitchObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.clearBuffer()
        }

        return true
    }

    func stop() {
        if let observer = appSwitchObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
            appSwitchObserver = nil
        }
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
        clearBuffer()
    }

    func clearBuffer() {
        lock.heb_withLock {
            _buffer.clearAll()
            shiftDetector.reset()
        }
    }

    private func process(type: CGEventType, event: CGEvent) {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }

        if TextInjector.isInjected(event) {
            return
        }

        lock.lock()
        defer { lock.unlock() }

        guard _isEnabled else { return }

        switch type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            _buffer.clearAll()
            shiftDetector.reset()
        case .flagsChanged:
            handleFlagsChanged(event)
        case .keyDown:
            handleKeyDown(event)
        default:
            break
        }
    }

    private func handleFlagsChanged(_ event: CGEvent) {
        let flags = event.flags
        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        let isLeftShift = keyCode == 56
        let isRightShift = keyCode == 60
        guard isLeftShift || isRightShift else { return }

        let shiftNow = flags.contains(.maskShift)
        let otherMods: CGEventFlags = [.maskCommand, .maskAlternate, .maskControl]
        let alone = flags.intersection(otherMods).isEmpty

        if shiftNow && !isShiftDown {
            isShiftDown = true
            shiftUsedForTyping = false
        } else if !shiftNow && isShiftDown {
            isShiftDown = false
            if alone && !shiftUsedForTyping {
                if shiftDetector.registerShiftUp() {
                    let callback = onDoubleTapShift
                    DispatchQueue.main.async { callback?() }
                }
            } else {
                shiftDetector.reset()
            }
        }
    }

    private func handleKeyDown(_ event: CGEvent) {
        if shouldSkipPrivacyUnlocked() {
            _buffer.clearAll()
            return
        }

        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags

        if flags.contains(.maskShift) {
            shiftUsedForTyping = true
            shiftDetector.reset()
        }

        if flags.contains(.maskCommand) || flags.contains(.maskControl) {
            return
        }

        switch WordBoundaryKey.classify(keyCode: keyCode) {
        case .spaceOrTab:
            _buffer.commitWord()
        case .clearAll:
            _buffer.clearAll()
            shiftDetector.reset()
        case .backspace:
            _buffer.backspace()
        case .ignore:
            break
        case .letterLike:
            let key = BufferedKey(
                keyCode: keyCode,
                shift: flags.contains(.maskShift),
                capsLock: flags.contains(.maskAlphaShift),
                option: flags.contains(.maskAlternate)
            )
            _buffer.append(key)
        }
    }

    private func shouldSkipPrivacyUnlocked() -> Bool {
        // Called while lock is held — avoid re-entering Preferences on a path that could deadlock.
        // Preferences is main-actor; read exclusions via UserDefaults directly for the tap path.
        if IsSecureEventInputEnabled() { return true }
        if PrivacyGuard.focusedElementIsSecureTextField() { return true }
        let bundleID = PrivacyGuard.frontmostBundleID()?.lowercased()
        let excluded = (UserDefaults.standard.array(forKey: "excludedBundleIDs") as? [String])
            ?? Preferences.defaultExcludedBundleIDs
        if let bundleID, excluded.map({ $0.lowercased() }).contains(bundleID) {
            return true
        }
        return false
    }
}

private extension NSLock {
    func heb_withLock<T>(_ body: () -> T) -> T {
        lock()
        defer { unlock() }
        return body()
    }
}
