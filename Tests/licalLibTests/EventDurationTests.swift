//
//  EventDurationTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 25/12/2026.
//

import XCTest
@testable import licalLib

class EventDurationTests: XCTestCase {

    func testReadsTheWaysPeopleWriteADuration() throws {
        let expected = ["90m": 90, "90": 90, "90min": 90, "45 mins": 45, "1h": 60, "2H": 120,
                        "1h30m": 90, "1h30": 90, "1h 5m": 65]

        for (text, minutes) in expected {
            XCTAssertEqual(EventDuration(text)?.minutes, minutes, text)
        }
    }

    /// book takes the duration right after the title, so an unquoted title has to be refused here
    /// rather than booked under its first word.
    func testAnythingElseIsRefused() throws {
        for text in ["", "work", "m", "h", "h30m", "0", "0m", "0h", "-30", "1.5h", "30s", "1h30m5", "1h2h",
                     "٣٠", "99999999999999999999"] {
            XCTAssertNil(EventDuration(text), text)
        }
    }

    func testDescriptionReadsBackAsTheSameDuration() throws {
        for text in ["45m", "1h", "1h30m"] {
            XCTAssertEqual(EventDuration(text)?.description, text)
        }
    }
}
