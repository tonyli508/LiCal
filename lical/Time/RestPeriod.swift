//
//  RestPeriod.swift
//  lical
//
//  Created by Li Jiantang on 25/07/2026.
//

import Foundation


/// A wall clock time of day, no date attached.
public struct TimeOfDay {
    public let hour: Int
    public let minute: Int

    public init(_ hour: Int, _ minute: Int = 0) {
        self.hour = hour
        self.minute = minute
    }
}

/// A rest period that repeats every day, e.g. lunch from 12:00 to 13:00.
public struct RestPeriod {
    public let kind: RestKind
    public let start: TimeOfDay
    public let end: TimeOfDay

    public init(kind: RestKind, start: TimeOfDay, end: TimeOfDay) {
        self.kind = kind
        self.start = start
        self.end = end
    }

    public static let defaults: [RestPeriod] = [
        RestPeriod(kind: .sleep, start: TimeOfDay(23), end: TimeOfDay(7)),
        RestPeriod(kind: .meal, start: TimeOfDay(12), end: TimeOfDay(13)),
        RestPeriod(kind: .meal, start: TimeOfDay(18, 30), end: TimeOfDay(19, 30)),
    ]

    /// This period placed on a given day. Ends on the next day when it runs over midnight.
    func interval(on day: Date, calendar: Calendar) -> DateInterval? {
        guard let from = calendar.date(bySettingHour: start.hour, minute: start.minute, second: 0, of: day),
              let sameDayTo = calendar.date(bySettingHour: end.hour, minute: end.minute, second: 0, of: day) else {
            return nil
        }

        var to = sameDayTo
        if to <= from {
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: to) else { return nil }
            to = nextDay
        }

        return DateInterval(start: from, end: to)
    }
}
