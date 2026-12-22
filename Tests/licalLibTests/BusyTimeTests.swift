//
//  BusyTimeTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 22/12/2026.
//

import XCTest
import EventKit
@testable import licalLib

private struct FakeEvent: BusyCheckable {
    var isAllDay = false
    var availability: EKEventAvailability = .busy
    var status: EKEventStatus = .confirmed
    var declinedByUser = false
}

class BusyTimeTests: XCTestCase {

    func testAnOrdinaryMeetingBlocksTime() throws {
        XCTAssertTrue(FakeEvent().blocksTime)
    }

    /// A slot offered on top of a meeting is the one mistake the tool cannot make.
    func testMeetingsWithoutAClearFreeMarkStillBlock() throws {
        XCTAssertTrue(FakeEvent(availability: .tentative).blocksTime)
        XCTAssertTrue(FakeEvent(availability: .unavailable).blocksTime)
        XCTAssertTrue(FakeEvent(availability: .notSupported).blocksTime, "calendars that track no availability")
        XCTAssertTrue(FakeEvent(status: .tentative).blocksTime, "an invite not answered yet")
        XCTAssertTrue(FakeEvent(status: .none).blocksTime)
    }

    func testEventsMarkedFreeDoNotBlock() throws {
        XCTAssertFalse(FakeEvent(availability: .free).blocksTime)
    }

    func testCancelledEventsDoNotBlock() throws {
        XCTAssertFalse(FakeEvent(status: .canceled).blocksTime)
    }

    func testDeclinedInvitationsDoNotBlock() throws {
        XCTAssertFalse(FakeEvent(declinedByUser: true).blocksTime)
    }

    /// Birthdays, holidays and all-day reminders must not wipe out whole days.
    func testAllDayEventsDoNotBlockUnlessMarkedBusy() throws {
        XCTAssertFalse(FakeEvent(isAllDay: true, availability: .free).blocksTime)
        XCTAssertFalse(FakeEvent(isAllDay: true, availability: .notSupported).blocksTime)
        XCTAssertFalse(FakeEvent(isAllDay: true, availability: .tentative).blocksTime)
    }

    /// An out-of-office day has to keep slots off it.
    func testAllDayEventsMarkedBusyBlock() throws {
        XCTAssertTrue(FakeEvent(isAllDay: true, availability: .busy).blocksTime)
        XCTAssertTrue(FakeEvent(isAllDay: true, availability: .unavailable).blocksTime)
        XCTAssertFalse(FakeEvent(isAllDay: true, availability: .busy, declinedByUser: true).blocksTime)
    }
}
