//
//  AlignmentTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 20/10/2026.
//

import XCTest
@testable import licalLib

class AlignmentTests: XCTestCase {

    func testRoundsUpToTheNextMultiple() throws {
        let ragged = TestUtil.createDate("07-12 14:23").addingTimeInterval(41)

        XCTAssertEqual(ragged.alignedUp(toMinutes: 5), TestUtil.createDate("07-12 14:25"))
        XCTAssertEqual(ragged.alignedUp(toMinutes: 15), TestUtil.createDate("07-12 14:30"))
        XCTAssertEqual(ragged.alignedUp(toMinutes: 60), TestUtil.createDate("07-12 15:00"))
    }

    func testLeavesAnAlreadyAlignedTimeAlone() throws {
        let onTheMark = TestUtil.createDate("07-12 14:25")

        XCTAssertEqual(onTheMark.alignedUp(toMinutes: 5), onTheMark)
    }

    /// Seconds still go, which is the point: an event booked from an unaligned slot keeps them.
    func testStripsSecondsWhenAligningToOneMinute() throws {
        let ragged = TestUtil.createDate("07-12 14:23").addingTimeInterval(41)

        XCTAssertEqual(ragged.alignedUp(toMinutes: 1), TestUtil.createDate("07-12 14:24"))
    }

    func testNonPositiveAlignmentChangesNothing() throws {
        let ragged = TestUtil.createDate("07-12 14:23").addingTimeInterval(41)

        XCTAssertEqual(ragged.alignedUp(toMinutes: 0), ragged)
    }
}
