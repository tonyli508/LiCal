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

        if (!clashes.isEmpty && !force) {
            print("clashes with:")
            for event in clashes {
                let clashTitle: String = event.title
                print("  \(formatDate(event.startDate)) to \(formatDate(event.endDate)), \(clashTitle)")
            }
            print("run slot to find a free time, or pass --force to book anyway")
            throw ExitCode.failure
        }

        let result = eventService.createEvent(title: title, from: startDate, to: endDate, note: note, url: url,
                                              calendar: target)
        if (result) {
            print("created")
        } else {
            print("failed")
            throw ExitCode.failure
        }
    }
}
