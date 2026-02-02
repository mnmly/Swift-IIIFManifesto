import Foundation

/// Simple struct to hold start/end times for temporal resources
public struct Duration {
    public let start: Double
    public let end: Double

    public init(start: Double, end: Double) {
        self.start = start
        self.end = end
    }
}
