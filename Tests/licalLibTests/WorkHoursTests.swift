//
//  WorkHoursTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 22/12/2026.
//

import XCTest
@testable import licalLib

/// 2021-07-12 is a Monday, 07-16 a Friday, 07-17 a Saturday.
class WorkHoursTests: XCTestCase {

    let nineToFive = TestUtil.restPeriods
        + RestPeriod.workHours(from: TimeOfDay(9), to: TimeOfDay(17), on: Weekday.mondayToFriday)

    func testEachRestKindKeepsOutTheRightEvents() throws {
        XCTAssertTrue(RestKind.sleep.blocks(.work))
        XCTAssertTrue(RestKind.sleep.blocks(.meal))
        XCTAssertTrue(RestKind.meal.blocks(.work))
        XCTAssertFalse(RestKind.meal.blocks(.meal))
        XCTAssertTrue(RestKind.offWork.blocks(.work))
        XCTAssertFalse(RestKind.offWork.blocks(.meal), "a dinner after work or a weekend lunch")
    }

    func testWorkAskedForBeforeTheDayStartsWaitsForWorkHours() throws {
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 07:30", minutes: 60, periods: nineToFive),
                       TestUtil.createInterval("07-12 09:00", "07-12 10:00"))
    }

    func testWorkThatWouldRunPastTheEndOfTheDayMovesToTheNextWorkDay() throws {
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 16:45", minutes: 30, periods: nineToFive),
                       TestUtil.createInterval("07-13 09:00", "07-13 09:30"))
    }

    func testWorkAskedForLateOnFridayWaitsForMonday() throws {
        XCTAssertEqual(TestUtil.findSlot(from: "07-16 16:45", minutes: 30, periods: nineToFive),
                       TestUtil.createInterval("07-19 09:00", "07-19 09:30"))
    }

    func testMealsCanStillGoOutsideWorkHours() throws {
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 17:30", minutes: 60, kind: .meal, periods: nineToFive),
                       TestUtil.createInterval("07-12 18:30", "07-12 19:30"))
        XCTAssertEqual(TestUtil.findSlot(from: "07-17 10:00", minutes: 60, kind: .meal, periods: nineToFive),
                       TestUtil.createInterval("07-17 12:00", "07-17 13:00"))
    }
}
