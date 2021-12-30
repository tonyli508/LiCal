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
    
    func run() throws {
        let result = eventService.createEvent(title: title, from: startDate, to: endDate, note: note, url: url)
        if (result) {
            print("created")
        } else {
            print("failed")
        }
    }
}
