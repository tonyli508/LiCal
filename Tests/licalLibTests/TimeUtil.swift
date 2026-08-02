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

    /// The default rest time over a window, as the command layer would generate it.
    public static func createRestTimes(_ from: String, _ to: String) -> [BookedRestTime] {
        return RestTimeGenerator().generate(from: createDate(from), to: createDate(to))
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
