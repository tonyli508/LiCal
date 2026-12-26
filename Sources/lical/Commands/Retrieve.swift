//
//  Retrieve.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//

import Foundation
import ArgumentParser
import licalLib


struct Retrieve: ParsableCommand {
    static var configuration = CommandConfiguration(abstract: "Print list of existing Calendar events")
    
    @Option(name: .shortAndLong, help: "start date of the events")
    var startDate: Date = Date()
    
    @Option(name: .shortAndLong, help: "how many days of events from start date")
    var days: Int = 1
    
    @Flag(name: .long, help: "print the events as JSON")
    var json: Bool = false

    // The old name of --json, kept working for scripts that use it.
    @Flag(name: .long, help: ArgumentHelp("same as --json", visibility: .hidden))
    var source: Bool = false
    
    func validate() throws {
        // days <= 0 used to leave endDate nil, which getEvents quietly reads as 30 days.
        guard days > 0 else {
            throw ValidationError("days has to be more than 0")
        }
    }
    
    func run() throws {
        try requireCalendarAccess()

        let endDate = startDate.addingTimeInterval(60 * 60 * 24 * Double(days))
        let events = eventService.getEvents(from: startDate, to: endDate)
            .filter { $0.isAllDay == false }
            .map { CalEvent($0) }

        if (json || source) {
            print(try jsonLine(events))
        } else {
            for event in events {
                print("start: \(formatDate(event.startDate)), end: \(formatDate(event.endDate)), title: \(event.title)")
            }
        }
    }
}
