import Foundation

/// Detects two Shift key-up events (left or right, alone) within a short window.
public struct DoubleTapShiftDetector: Sendable {
    public var window: TimeInterval

    private var lastShiftUp: Date?

    public init(window: TimeInterval = 0.4) {
        self.window = window
    }

    /// Call on flagsChanged / key-up style Shift release with no other modifiers held.
    /// Returns true when this release completes a double-tap.
    public mutating func registerShiftUp(at date: Date = Date()) -> Bool {
        defer { lastShiftUp = date }
        guard let previous = lastShiftUp else { return false }
        let dt = date.timeIntervalSince(previous)
        if dt > 0, dt <= window {
            lastShiftUp = nil
            return true
        }
        return false
    }

    public mutating func reset() {
        lastShiftUp = nil
    }
}
