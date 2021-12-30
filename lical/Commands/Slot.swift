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
    
    @Option(name: .shortAndLong, help: "Trello card id to assign slot")
    var card: String = ""
    
    @Option(name: .long, help: "search key word for the card, if only one found will assign that card to the slot")
    var search: String = ""
    
    func run() throws {
        let timestamp = Int64(startDate.timeIntervalSince1970 * 1000)
        syncRequest(path: "findslot?startDate=\(timestamp)&card=\(card)&search=\(encodeUrlQuery(search))") { data in
            if let responseString = String(data: data, encoding: .utf8) {
                print("time slot: \(responseString)")
            }
        }
    }
}
