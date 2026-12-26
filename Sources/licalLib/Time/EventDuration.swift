//
//  EventDuration.swift
//  lical
//
//  Created by Li Jiantang on 25/12/2026.
//

import Foundation


/// How long an event takes, typed as "90m", "1h", "1h30m", or a bare number of minutes.
public struct EventDuration: Equatable, CustomStringConvertible {
    public let minutes: Int

    public var seconds: TimeInterval { return TimeInterval(minutes * 60) }

    public var description: String {
        let (hours, rest) = minutes.quotientAndRemainder(dividingBy: 60)
        if (hours == 0) { return "\(rest)m" }
        return rest == 0 ? "\(hours)h" : "\(hours)h\(rest)m"
    }

    /// Nil when `text` is not a duration, or is zero.
    public init?(_ text: String) {
        let typed = text.lowercased().filter { !$0.isWhitespace }
        let parts = typed.split(separator: "h", maxSplits: 1, omittingEmptySubsequences: false)

        var total = 0
        if (parts.count == 2) {
            guard let hours = Self.number(parts[0]) else { return nil }
            total = hours * 60
        }

        // "1h" has nothing after the hours, anything else has to end in minutes.
        if (parts.count == 1 || !parts[1].isEmpty) {
            var rest = parts[parts.count - 1]
            if let unit = ["mins", "min", "m"].first(where: { rest.hasSuffix($0) }) {
                rest = rest.dropLast(unit.count)
            }
            guard let minutes = Self.number(rest) else { return nil }
            total += minutes
        }

        guard total > 0 else { return nil }
        self.minutes = total
    }

    /// Four digits is already days, and the limit keeps the arithmetic from overflowing.
    private static func number(_ text: Substring) -> Int? {
        guard (1...4).contains(text.count), text.allSatisfy({ ("0"..."9").contains($0) }) else { return nil }
        return Int(text)
    }
}
