//
//  Calendars.swift
//  lical
//
//  Created by Li Jiantang on 22/12/2026.
//

import Foundation
import ArgumentParser
import licalLib


struct Calendars: ParsableCommand {
    static var configuration = CommandConfiguration(
        abstract: "List your calendars, by the names the config file uses")

    func run() throws {
        try requireCalendarAccess()

        let calendars = eventService.eventCalendars()
            .sorted { ($0.source.title, $0.title) < ($1.source.title, $1.title) }

        for calendar in calendars {
            let readOnly = calendar.allowsContentModifications ? "" : ", read-only"
            print("\(calendar.title)  (\(calendar.source.title)\(readOnly))")
        }
    }
}
