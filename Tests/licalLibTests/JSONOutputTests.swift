//
//  JSONOutputTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 25/12/2026.
//

import XCTest
@testable import licalLib

/// Other programs parse this output. The exact text is pinned because a renamed key or another
/// date format breaks them without any error on this side.
class JSONOutputTests: XCTestCase {

    let event = CalEvent(id: "A1", title: "Design \"review\" 1/2",
                         startDate: Date(timeIntervalSince1970: 1_800_000_000),
                         endDate: Date(timeIntervalSince1970: 1_800_003_600))
    let eventJSON = #"{"endDate":1800003600000,"id":"A1","startDate":1800000000000,"title":"Design \"review\" 1/2"}"#

    func testRetrieve() throws {
        XCTAssertEqual(try jsonLine([event]), "[\(eventJSON)]")
        XCTAssertEqual(try jsonLine([CalEvent]()), "[]")
    }

    func testSlot() throws {
        let slot = DateInterval(start: event.startDate, end: event.endDate)
        XCTAssertEqual(try jsonLine(SlotResult(slot)), #"{"endDate":1800003600000,"startDate":1800000000000}"#)
    }

    func testBooked() throws {
        XCTAssertEqual(try jsonLine(BookingResult(event: event, clashes: [])),
                       #"{"clashes":[],"created":true,"event":\#(eventJSON)}"#)
    }

    func testRefusedForAClash() throws {
        XCTAssertEqual(try jsonLine(BookingResult(event: nil, clashes: [event])),
                       #"{"clashes":[\#(eventJSON)],"created":false}"#)
    }
}
