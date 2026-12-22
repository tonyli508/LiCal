//
//  TimeUtil.swift
//  licalLibTests
//
//  Created by Li Jiantang on 28/12/2021.
//

import Foundation
@testable import licalLib

public class TestUtil {
    
    /// Booked events from alternating start and end times, e.g. ("07-12 09:00", "07-12 10:00").
    public static func createBookTimes(_ times: String...) -> [BookedTime] {
        precondition(times.count % 2 == 0, "expects a start and an end for every booking")

        let bookings: [BookedTime] = stride(from: 0, to: times.count, by: 2).map { index in
            BookedEventTime(startTime: createDate(times[index]), endTime: createDate(times[index + 1]))
        }

        return bookings
    }

    public static func createInterval(_ start: String, _ end: String) -> DateInterval {
        return DateInterval(start: createDate(start), end: createDate(end))
    }

    /// A fixed schedule for tests about how slots are found, so changing the defaults that users
    /// get does not rewrite them: sleep 23:00-07:00, meals 12:00-13:00 and 18:30-19:30, no work hours.
    public static let restPeriods: [RestPeriod] = [
        RestPeriod(kind: .sleep, start: TimeOfDay(23), end: TimeOfDay(7)),
        RestPeriod(kind: .meal, start: TimeOfDay(12), end: TimeOfDay(13)),
        RestPeriod(kind: .meal, start: TimeOfDay(18, 30), end: TimeOfDay(19, 30)),
    ]

    /// The `restPeriods` rest time over a window, as the command layer would generate it.
    public static func createRestTimes(_ from: String, _ to: String,
                                       periods: [RestPeriod] = restPeriods) -> [BookedRestTime] {
        return RestTimeGenerator(periods: periods).generate(from: createDate(from), to: createDate(to))
    }

    /// The slot the finder picks when nothing is booked, so only rest time from `periods` counts.
    public static func findSlot(from start: String, minutes: Int, kind: EventKind = .work,
                                periods: [RestPeriod] = restPeriods) -> DateInterval? {
        let restTimes = createRestTimes("07-01 00:00", "08-01 00:00", periods: periods)
        return TimeSlotFinder().find(bookedList: [], restTimes: restTimes, startDate: createDate(start),
                                     duration: TimeInterval(minutes * 60), kind: kind)
    }

    public static func createDate(_ format: String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        let date = dateFormatter.date(from: "2021-\(format)")
        if date == nil {
            fatalError("Invalid date string format")
        }
        
        return date!
    }
}
