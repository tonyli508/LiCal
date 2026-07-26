//
//  Slot.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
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

    @Option(name: .shortAndLong, help: "Trello card id to assign slot")
    var card: String = ""

    @Option(name: .long, help: "search key word for the card, if only one found will assign that card to the slot")
    var search: String = ""

    func validate() throws {
        guard duration > 0 else {
            throw ValidationError("duration has to be more than 0 minutes")
        }

        guard days > 0 else {
            throw ValidationError("days has to be more than 0")
        }
    }

    func run() throws {
        // Assigning a card is still the findslot service's job, it picks the slot itself.
        if (!card.isEmpty || !search.isEmpty) {
            try findSlotForCard()
            return
        }

        try requireCalendarAccess()

        let searchEnd = startDate.addingTimeInterval(60 * 60 * 24 * Double(days))
        let bookedList: [BookedTime] = eventService.getEvents(from: startDate, to: searchEnd)
            .filter { $0.isAllDay == false }
            .map { BookedEventTime(startTime: $0.startDate, endTime: $0.endDate) }
        let restTimes = RestTimeGenerator().generate(from: startDate, to: searchEnd)

        let found = TimeSlotFinder().find(bookedList: bookedList,
                                          restTimes: restTimes,
                                          startDate: startDate,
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
