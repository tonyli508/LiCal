//
//  RestPeriod.swift
//  lical
//
//  Created by Li Jiantang on 25/07/2026.
//

import Foundation


/// A wall clock time of day, no date attached.
public struct TimeOfDay: Equatable {
    public let hour: Int
    public let minute: Int

    public init(_ hour: Int, _ minute: Int = 0) {
        self.hour = hour
        self.minute = minute
    }

    static let midnight = TimeOfDay(0)
}

/// A day of the week, numbered the way Calendar's .weekday component numbers them.
public enum Weekday: Int, CaseIterable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    public static let mondayToFriday: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]
}

/// A rest period that repeats every day, or only on some days, e.g. lunch from 12:00 to 13:00.
public struct RestPeriod {
    public let kind: RestKind
    public let start: TimeOfDay
    public let end: TimeOfDay
    /// The days the period starts on, nil for every day.
    public let weekdays: Set<Weekday>?

    public init(kind: RestKind, start: TimeOfDay, end: TimeOfDay, weekdays: Set<Weekday>? = nil) {
        self.kind = kind
        self.start = start
        self.end = end
        self.weekdays = weekdays
    }

    public static let defaults: [RestPeriod] = [
        RestPeriod(kind: .sleep, start: TimeOfDay(23), end: TimeOfDay(7)),
        RestPeriod(kind: .meal, start: TimeOfDay(12), end: TimeOfDay(13)),
        RestPeriod(kind: .meal, start: TimeOfDay(18, 30), end: TimeOfDay(19, 30)),
    ] + workHours(from: TimeOfDay(9), to: TimeOfDay(17), on: Weekday.mondayToFriday)

    /// The time off work that keeps work events between `start` and `end` on `days`: before and
    /// after those hours on a work day, and the whole of every other day. `start` has to come
    /// before `end` on the same day.
    public static func workHours(from start: TimeOfDay, to end: TimeOfDay, on days: Set<Weekday>) -> [RestPeriod] {
        var periods = [RestPeriod]()

        if (start != .midnight) {
            periods.append(RestPeriod(kind: .offWork, start: .midnight, end: start, weekdays: days))
        }
        // Ending at midnight runs to the start of the next day, see interval(on:calendar:).
        periods.append(RestPeriod(kind: .offWork, start: end, end: .midnight, weekdays: days))

        let daysOff = Set(Weekday.allCases).subtracting(days)
        if (!daysOff.isEmpty) {
            periods.append(RestPeriod(kind: .offWork, start: .midnight, end: .midnight, weekdays: daysOff))
        }

        return periods
    }

    func applies(on day: Date, calendar: Calendar) -> Bool {
        guard let weekdays = weekdays else { return true }
        guard let weekday = Weekday(rawValue: calendar.component(.weekday, from: day)) else { return false }
        return weekdays.contains(weekday)
    }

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
