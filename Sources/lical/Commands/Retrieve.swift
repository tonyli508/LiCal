//
//  Retrieve.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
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
    
    @Flag(name: .long, help: "if going to show json source or formated string")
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
        let events = eventService.getEvents(from: startDate, to: endDate).filter { $0.isAllDay == false }
        
        let codableEvents = events.map { event in
            return CalEvent(id: event.eventIdentifier, title: event.title, startDate: event.startDate, endDate: event.endDate)
        }
        
        if (!source) {
            for event in codableEvents {
                print("start: \(formatDate(event.startDate)), end: \(formatDate(event.endDate)), title: \(event.title)")
            }
        } else {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .millisecondsSince1970
            if let data = try? encoder.encode(codableEvents),
               let output = String(data: data, encoding: String.Encoding.utf8) {
               print(output)
            }
        }
    }
}
