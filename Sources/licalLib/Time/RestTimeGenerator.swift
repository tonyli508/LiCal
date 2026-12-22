//
//  RestTimeGenerator.swift
//  lical
//
//  Created by Li Jiantang on 24/09/2021.
//

import Foundation


public class RestTimeGenerator {

    private let periods: [RestPeriod]
    private let calendar: Calendar

    public init(periods: [RestPeriod] = RestPeriod.defaults, calendar: Calendar = .current) {
        self.periods = periods
        self.calendar = calendar
    }

    /// Every rest period overlapping the window, earliest first.
    public func generate(from: Date, to: Date) -> [BookedRestTime] {
        guard to > from else { return [] }

        // Start a day early, an overnight period that began yesterday still covers this morning.
        guard let dayBefore = calendar.date(byAdding: .day, value: -1, to: from) else { return [] }
        var day = calendar.startOfDay(for: dayBefore)
        let lastDay = calendar.startOfDay(for: to)

        var rests = [BookedRestTime]()
        while day <= lastDay {
            for period in periods where period.applies(on: day, calendar: calendar) {
                guard let interval = period.interval(on: day, calendar: calendar),
                      interval.end > from, interval.start < to else {
                    continue
                }
                rests.append(BookedRestTime(kind: period.kind, startTime: interval.start, endTime: interval.end))
            }

            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = nextDay
        }

        return rests.sorted { $0.startTime < $1.startTime }
    }
}
