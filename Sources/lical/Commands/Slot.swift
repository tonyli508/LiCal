//
//  Slot.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//

import Foundation
import ArgumentParser
import licalLib

struct Slot: ParsableCommand {
    static var configuration = CommandConfiguration(abstract: "Find a time slot to work on something")

    @Option(name: .shortAndLong, help: "earliest possible start date of time slot")
    var startDate: Date = Date()

    @Option(name: .shortAndLong, help: "how long the event needs, in minutes")
    var duration: Int = 30

    @Option(name: .shortAndLong, help: "what the event is for, work or meal")
    var kind: EventKind = .work

    @Option(name: .long, help: "how many days ahead to search")
    var days: Int = 7

    @Option(name: .long, help: "round the earliest start up to a multiple of this many minutes")
    var align: Int = 5

    // Hidden: these hand the work to a private findslot service (LICAL_SERVICE_URL) that is not part of
    // this repository.
    @Option(name: .shortAndLong, help: ArgumentHelp("Trello card id to assign slot", visibility: .hidden))
    var card: String = ""

    @Option(name: .long, help: ArgumentHelp("search key word for the card, if only one found will assign that card to the slot",
                                            visibility: .hidden))
    var search: String = ""

    func validate() throws {
        guard duration > 0 else {
            throw ValidationError("duration has to be more than 0 minutes")
        }

        guard days > 0 else {
            throw ValidationError("days has to be more than 0")
        }

        guard align >= 0 else {
            throw ValidationError("align cannot be negative")
        }
    }

    func run() throws {
        // Assigning a card is still the findslot service's job, it picks the slot itself.
        if (!card.isEmpty || !search.isEmpty) {
            try findSlotForCard()
            return
        }

        let config = try loadConfig()
        try requireCalendarAccess()
        let calendars = try configuredCalendars(config)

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
                                          duration: TimeInterval(duration * 60),
                                          kind: kind)

        // Past the search window the calendar was never read, so anything out there is not a slot we can trust.
        guard let slot = found, slot.end <= searchEnd else {
            print("no free \(duration) minute slot for a \(kind.rawValue) event in the next \(days) days")
            throw ExitCode.failure
        }

        print("slot: \(formatDate(slot.start)) to \(formatDate(slot.end))")
    }

    private func findSlotForCard() throws {
        let timestamp = Int64(startDate.timeIntervalSince1970 * 1000)
        try syncRequest(path: "findslot?startDate=\(timestamp)&card=\(card)&search=\(encodeUrlQuery(search))") { data in
            if let responseString = String(data: data, encoding: .utf8) {
                print("time slot: \(responseString)")
            }
        }
    }
}
