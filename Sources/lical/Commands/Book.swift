//
//  Book.swift
//  lical
//
//  Created by Li Jiantang on 25/12/2026.
//

import Foundation
import ArgumentParser
import licalLib

struct Book: ParsableCommand {
    static var configuration = CommandConfiguration(
        abstract: "Find the next free slot and book it",
        discussion: "Books the slot that lical slot would offer, e.g. lical book \"Deep work\" 90m")

    @Argument(help: "title of the event")
    var title: String

    @Argument(help: "how long the event needs, e.g. 90m, 1h30m, or 90")
    var duration: EventDuration = EventDuration("30m")!

    @OptionGroup var search: SlotSearch

    @Option(name: .shortAndLong, help: "note of the event")
    var note: String = ""

    @Option(name: .shortAndLong, help: "url link of the event")
    var url: String = ""

    @Flag(name: .long, help: "print the result as JSON")
    var json: Bool = false

    func validate() throws {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ValidationError("title cannot be empty")
        }
    }

    func run() throws {
        let config = try loadConfig()
        try requireCalendarAccess()
        let calendars = try configuredCalendars(config)
        let target = try configuredNewEventCalendar(config)

        let slot = try search.find(duration, config: config, calendars: calendars)
        let event = try createEvent(title: title, from: slot.start, to: slot.end, note: note, url: url, calendar: target)

        if (json) {
            print(try jsonLine(BookingResult(event: event, clashes: [])))
        } else {
            print("booked: \(formatDate(event.startDate)) to \(formatDate(event.endDate)), \(event.title)")
        }
    }
}
