//
//  Create.swift
//  lical
//
//  Created by Li Jiantang on 15/08/2021.
//

import Foundation
import ArgumentParser
import licalLib


struct Create: ParsableCommand {
    // Hidden: it needs a private findslot service (LICAL_SERVICE_URL) that is not part of this repository.
    static var configuration = CommandConfiguration(abstract: "Add new card with due date and cal event",
                                                    shouldDisplay: false)
    
    @Option(name: .shortAndLong, help: "possible start date for the event slot")
    var startDate: Date = Date()
    
    @Option(name: .shortAndLong, help: "title of the card")
    var title: String = ""
    
    func validate() throws {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ValidationError("a card needs a title")
        }
    }
    
    func run() throws {
        let timestamp = Int64(startDate.timeIntervalSince1970 * 1000)
        var reply = ""
        try syncRequest(path: "createcard?name=\(encodeUrlQuery(title))&startDate=\(timestamp)") { data in
            if let responseString = String(data: data, encoding: .utf8) {
                reply = responseString.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        
        // The service answers an error in the same body as a card id, and the id used to be fed
        // straight into findslot, so a failure booked a slot against the error text.
        guard looksLikeCardId(reply) else {
            print("creating the card failed, the service said: \(reply.isEmpty ? "nothing" : reply)")
            throw ExitCode.failure
        }
        
        print("created card: \(reply)")
        try syncRequest(path: "findslot?startDate=\(timestamp)&card=\(reply)") { data in
            if let responseString = String(data: data, encoding: .utf8) {
                print("time slot: \(responseString)")
            }
        }
    }
    
    /// A Trello card id is a run of hex, 24 characters today. Anything with a space or
    /// punctuation in it is prose, which means something went wrong.
    private func looksLikeCardId(_ reply: String) -> Bool {
        return (8...40).contains(reply.count) && reply.allSatisfy { $0.isHexDigit }
    }
}
