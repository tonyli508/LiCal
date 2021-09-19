//
//  Retrieve.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
//

import Foundation
import ArgumentParser

    
struct Retrieve: ParsableCommand {
    static var configuration = CommandConfiguration(abstract: "Print list of existing Calendar events")
    
    @Option(name: .shortAndLong, help: "start date of the events")
    var startDate: Date = Date()
    
    @Flag(name: .long, help: "if going to show json source or formated string")
    var source: Bool = false
    
    func run() throws {
        let events = eventService.getEvents(from: startDate).filter { $0.isAllDay == false }
        
        let codableEvents = events.map { event in
            return CalEvent(id: event.eventIdentifier, title: event.title, startDate: event.startDate, endDate: event.endDate)
        }
        
        if (!source) {
            for event in codableEvents {
                print("start: \(event.startDate), end: \(event.endDate), title: \(event.title)")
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
