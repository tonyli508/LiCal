//
//  Slot.swift
//  lical
//
//  Created by Li Jiantang on 18/07/2021.
//

import Foundation
import ArgumentParser
import licalLib

struct Slot: ParsableCommand {
    static var configuration = CommandConfiguration(abstract: "Find a time slot to work on something")

    @OptionGroup var options: SlotSearch

    @Option(name: .shortAndLong, help: "how long the event needs, e.g. 90m, 1h30m, or 90")
    var duration: EventDuration = EventDuration("30m")!

    @Flag(name: .long, help: "print the slot as JSON")
    var json: Bool = false

    // Hidden: these hand the work to a private findslot service (LICAL_SERVICE_URL) that is not part of
    // this repository.
    @Option(name: .shortAndLong, help: ArgumentHelp("Trello card id to assign slot", visibility: .hidden))
    var card: String = ""

    @Option(name: .long, help: ArgumentHelp("search key word for the card, if only one found will assign that card to the slot",
                                            visibility: .hidden))
    var search: String = ""

    func run() throws {
        // Assigning a card is still the findslot service's job, it picks the slot itself.
        if (!card.isEmpty || !search.isEmpty) {
            try findSlotForCard()
            return
        }

        let config = try loadConfig()
        try requireCalendarAccess()
        let calendars = try configuredCalendars(config)

        let slot = try options.find(duration, config: config, calendars: calendars)

        if (json) {
            print(try jsonLine(SlotResult(slot)))
        } else {
            print("slot: \(formatDate(slot.start)) to \(formatDate(slot.end))")
        }
    }

    private func findSlotForCard() throws {
        let timestamp = Int64(options.startDate.timeIntervalSince1970 * 1000)
        try syncRequest(path: "findslot?startDate=\(timestamp)&card=\(card)&search=\(encodeUrlQuery(search))") { data in
            if let responseString = String(data: data, encoding: .utf8) {
                print("time slot: \(responseString)")
            }
        }
    }
}
