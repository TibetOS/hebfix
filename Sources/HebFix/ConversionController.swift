import AppKit
import HebFixCore

/// Coordinates buffered-word conversion (double-tap Shift) and selection conversion.
@MainActor
final class ConversionController {
    private let monitor: KeyboardMonitor
    private var lastConversion: BufferedConversion?
    private var lastConvertedWasUndo = false

    init(monitor: KeyboardMonitor) {
        self.monitor = monitor
    }

    func convertLastWord() {
        let prefs = Preferences.shared
        guard !prefs.isPaused else { return }
        if PrivacyGuard.shouldSkip(excludedBundleIDsCheck: { prefs.isExcluded(bundleID: $0) }) {
            return
        }

        // Immediate second double-tap undoes the last conversion.
        if let previous = lastConversion, !lastConvertedWasUndo {
            TextInjector.replaceInPlace(
                deleting: previous.converted.count,
                inserting: previous.original
            )
            lastConvertedWasUndo = true
            // Restore buffer so another convert can redo if desired.
            return
        }

        let keys = monitor.buffer.wordForConversion
        guard !keys.isEmpty else {
            NSSound.beep()
            return
        }

        let pair = LayoutDataProvider.currentPair()
        guard let conversion = BufferedWordConverter.convert(
            keys: keys,
            englishLayoutData: pair.english,
            hebrewLayoutData: pair.hebrew,
            activeIsHebrew: pair.activeIsHebrew
        ) else {
            NSSound.beep()
            return
        }

        TextInjector.replaceInPlace(
            deleting: conversion.original.count,
            inserting: conversion.converted
        )
        lastConversion = conversion
        lastConvertedWasUndo = false

        // After replacing, treat the converted text as the new current word for buffer consistency:
        // clear physical keys (they no longer match the screen).
        monitor.clearBuffer()
    }

    func convertSelection() {
        let prefs = Preferences.shared
        guard !prefs.isPaused else { return }
        if PrivacyGuard.shouldSkip(excludedBundleIDsCheck: { prefs.isExcluded(bundleID: $0) }) {
            return
        }
        TextInjector.waitForModifiersRelease()
        if !SelectionConverter.convertSelection() {
            NSSound.beep()
        }
    }
}
