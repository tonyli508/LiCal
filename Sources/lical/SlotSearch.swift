//
//  SlotSearch.swift
//  lical
//
//  Created by Li Jiantang on 25/12/2026.
//

import Foundation
import ArgumentParser
import EventKit
import licalLib

/// The search `slot` and `book` share, so book takes exactly the slot that slot would offer.
struct SlotSearch: ParsableArguments {
    @Option(name: .shortAndLong, help: "earliest possible start date of time slot")
    var startDate: Date = Date()

    @Option(name: .shortAndLong, help: "what the event is for, work or meal")
    var kind: EventKind = .work

    @Option(name: .long, help: "how many days ahead to search")
    var days: Int = 7

    @Option(name: .long, help: "round the earliest start up to a multiple of this many minutes")
    var align: Int = 5

    func validate() throws {
        guard days > 0 else {
            throw ValidationError("days has to be more than 0")
        }

        guard align >= 0 else {
            throw ValidationError("align cannot be negative")
        }
    }

    /// The earliest free slot. Says so and exits when there is none.
    func find(_ duration: EventDuration, config: LicalConfig, calendars: [EKCalendar]?) throws -> DateInterval {
        // Without this a search from "now" offers 14:23:41, and an event booked from it keeps
        // the seconds. Only the earliest start is aligned, a slot that lands right after a
        // meeting still begins when that meeting ends.
        let searchStart = startDate.alignedUp(toMinutes: align)
        let searchEnd = searchStart.addingTimeInterval(60 * 60 * 24 * Double(days))
        let bookedList: [BookedTime] = eventService.getEvents(from: searchStart, to: searchEnd, calendars: calendars)
            .filter { $0.blocksTime }
            .map { BookedEventTime(startTime: $0.startDate, endTime: $0.endDate) }
        let restTimes = RestTimeGenerator(periods: config.restPeriods).generate(from: searchStart, to: searchEnd)

        let found = TimeSlotFinder().find(bookedList: bookedList,
                                          restTimes: restTimes,
                                          startDate: searchStart,
                                          duration: duration.seconds,
                                          kind: kind)

        // Past the search window the calendar was never read, so anything out there is not a slot we can trust.
        guard let slot = found, slot.end <= searchEnd else {
            printError("no free \(duration) slot for a \(kind.rawValue) event in the next \(days) days")
            throw ExitCode.failure
        }

        return slot
    }
}
