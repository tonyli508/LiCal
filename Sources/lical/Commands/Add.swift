//
//  Add.swift
//  lical
//
//  Created by Li Jiantang on 15/08/2021.
//

import Foundation
import ArgumentParser
import licalLib


struct Add: ParsableCommand {
    static var configuration = CommandConfiguration(abstract: "Add new event to Calendar")
    
    @Option(name: .shortAndLong, help: "start date of the event")
    var startDate: Date = Date()
    
    @Option(name: .shortAndLong, help: "end date of the event")
    var endDate: Date = Date()
    
    @Option(name: .shortAndLong, help: "title of the event")
    var title: String = ""
    
    @Option(name: .shortAndLong, help: "note of the event")
    var note: String = ""
    
    @Option(name: .shortAndLong, help: "url link of the event")
    var url: String = ""

    @Flag(name: .shortAndLong, help: "book the event even when it clashes with an existing one")
    var force: Bool = false

    @Flag(name: .long, help: "print the result as JSON")
    var json: Bool = false

    func validate() throws {
        guard endDate > startDate else {
            throw ValidationError("end date has to be after start date, pass --end-date")
        }
    }

    func run() throws {
        let config = try loadConfig()
        try requireCalendarAccess()
        let calendars = try configuredCalendars(config)
        let target = try configuredNewEventCalendar(config)

        let clashes = eventService.getEvents(from: startDate, to: endDate, calendars: calendars)
            .filter { $0.blocksTime && $0.endDate > startDate && $0.startDate < endDate }
            .map { CalEvent($0) }

        if (!clashes.isEmpty && !force) {
            if (json) {
                print(try jsonLine(BookingResult(event: nil, clashes: clashes)))
            } else {
                print("clashes with:")
                for event in clashes {
                    print("  \(formatDate(event.startDate)) to \(formatDate(event.endDate)), \(event.title)")
                }
                print("run slot to find a free time, or pass --force to book anyway")
            }
            throw ExitCode.failure
        }

        let event = try createEvent(title: title, from: startDate, to: endDate, note: note, url: url, calendar: target)
        if (json) {
            print(try jsonLine(BookingResult(event: event, clashes: clashes)))
        } else {
            print("created")
        }
    }
}
