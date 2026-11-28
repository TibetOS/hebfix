import Foundation

/// One physical keystroke remembered for later re-translation across layouts.
public struct BufferedKey: Equatable, Sendable {
    public var keyCode: UInt16
    public var shift: Bool
    public var capsLock: Bool
    public var option: Bool

    public init(keyCode: UInt16, shift: Bool = false, capsLock: Bool = false, option: Bool = false) {
        self.keyCode = keyCode
        self.shift = shift
        self.capsLock = capsLock
        self.option = option
    }
}
