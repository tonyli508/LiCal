//
//  main.swift
//  lical
//
//  Created by Li Jiantang on 28/12/2021.
//

import Foundation
import licalLib
import ArgumentParser

let eventService = EventsService()

eventService.requestCalendarPermission()

struct LiCal: ParsableCommand {
    static var configuration = CommandConfiguration(
        abstract: "Access Calendar events and adding event",
        version: "1.2",
        subcommands: [Retrieve.self, Slot.self, Add.self, Create.self],
        defaultSubcommand: Retrieve.self
    )
}

LiCal.main()

