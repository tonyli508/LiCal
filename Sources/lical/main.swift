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

// Permission is asked for by the commands that read the calendar, asking here would put a system
// prompt in front of --help and --version.

struct LiCal: ParsableCommand {
    static var configuration = CommandConfiguration(
        abstract: "Access Calendar events and adding event",
        discussion: "Your hours and calendars go in ~/.config/lical/config.json, see the README.",
        version: "1.3.0",
        subcommands: [Retrieve.self, Slot.self, Book.self, Add.self, Calendars.self, Create.self],
        defaultSubcommand: Retrieve.self
    )
}

LiCal.main()

