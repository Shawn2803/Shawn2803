import Foundation

/// Estado puro del temporizador de descanso. Se basa en una fecha de fin para sobrevivir
/// a suspensiones de la app (no depende de un contador en memoria).
public struct RestTimerState: Codable, Hashable, Sendable {
    public private(set) var endsAt: Date?
    public private(set) var totalSeconds: Double

    public init() {
        self.endsAt = nil
        self.totalSeconds = 0
    }

    public var isRunning: Bool { endsAt != nil }

    public mutating func start(seconds: Double, now: Date) {
        guard seconds > 0 else {
            stop()
            return
        }
        totalSeconds = seconds
        endsAt = now.addingTimeInterval(seconds)
    }

    public mutating func stop() {
        endsAt = nil
        totalSeconds = 0
    }

    /// Añade (o resta) segundos al descanso en curso.
    public mutating func adjust(by delta: Double, now: Date) {
        guard let endsAt else { return }
        let newEnd = endsAt.addingTimeInterval(delta)
        if newEnd <= now {
            stop()
        } else {
            self.endsAt = newEnd
            totalSeconds = max(1, totalSeconds + delta)
        }
    }

    public func remaining(now: Date) -> Double {
        guard let endsAt else { return 0 }
        return max(0, endsAt.timeIntervalSince(now))
    }

    /// Progreso de 0 a 1.
    public func progress(now: Date) -> Double {
        guard totalSeconds > 0, endsAt != nil else { return 0 }
        return min(1, max(0, 1 - remaining(now: now) / totalSeconds))
    }

    public func isFinished(now: Date) -> Bool {
        guard let endsAt else { return false }
        return now >= endsAt
    }
}
