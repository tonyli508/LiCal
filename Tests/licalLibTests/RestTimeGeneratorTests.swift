//
//  RestTimeGeneratorTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 25/07/2026.
//

import XCTest
@testable import licalLib

class RestTimeGeneratorTests: XCTestCase {

    let generator = RestTimeGenerator(periods: TestUtil.restPeriods)

    func testGeneratesEveryPeriodForADay() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 07:00"),
                                       to: TestUtil.createDate("07-13 00:00"))

        XCTAssertEqual(intervals(of: rests), [
            TestUtil.createInterval("07-12 12:00", "07-12 13:00"),
            TestUtil.createInterval("07-12 18:30", "07-12 19:30"),
            TestUtil.createInterval("07-12 23:00", "07-13 07:00"),
        ])
        XCTAssertEqual(rests.map { $0.kind }, [.meal, .meal, .sleep])
    }

    /// Sleep starts the evening before, so a morning search still has to see it.
    func testIncludesAnOvernightPeriodThatStartedTheDayBefore() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 00:00"),
                                       to: TestUtil.createDate("07-12 08:00"))

        XCTAssertEqual(intervals(of: rests), [
            TestUtil.createInterval("07-11 23:00", "07-12 07:00"),
        ])
        XCTAssertEqual(rests.map { $0.kind }, [.sleep])
    }

    func testExcludesPeriodsOutsideTheWindow() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 13:00"),
                                       to: TestUtil.createDate("07-12 18:00"))

        XCTAssertEqual(intervals(of: rests), [])
    }

    func testRepeatsPeriodsAcrossEveryDayInTheWindow() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 08:00"),
                                       to: TestUtil.createDate("07-13 14:00"))

        XCTAssertEqual(intervals(of: rests), [
            TestUtil.createInterval("07-12 12:00", "07-12 13:00"),
            TestUtil.createInterval("07-12 18:30", "07-12 19:30"),
            TestUtil.createInterval("07-12 23:00", "07-13 07:00"),
            TestUtil.createInterval("07-13 12:00", "07-13 13:00"),
        ])
    }

    func testUsesTheConfiguredPeriodsInsteadOfTheDefaults() throws {
        let custom = RestTimeGenerator(periods: [
            RestPeriod(kind: .meal, start: TimeOfDay(9), end: TimeOfDay(9, 30)),
        ])

        let rests = custom.generate(from: TestUtil.createDate("07-12 00:00"),
                                    to: TestUtil.createDate("07-13 00:00"))

        XCTAssertEqual(intervals(of: rests), [
            TestUtil.createInterval("07-12 09:00", "07-12 09:30"),
        ])
        XCTAssertEqual(rests.map { $0.kind }, [.meal])
    }

    /// 2021-07-12 is a Monday.
    func testPeriodsLimitedToSomeWeekdaysOnlyLandOnThoseDays() throws {
        let mondaysOnly = RestTimeGenerator(periods: [
            RestPeriod(kind: .meal, start: TimeOfDay(9), end: TimeOfDay(9, 30), weekdays: [.monday]),
        ])

        let rests = mondaysOnly.generate(from: TestUtil.createDate("07-12 00:00"),
                                         to: TestUtil.createDate("07-20 00:00"))

        XCTAssertEqual(intervals(of: rests), [
            TestUtil.createInterval("07-12 09:00", "07-12 09:30"),
            TestUtil.createInterval("07-19 09:00", "07-19 09:30"),
        ])
    }

    /// What everyone without a config file gets. Changing it is a decision, so this pins it.
    func testDefaultsAreNineToFiveOnWeekdays() throws {
        let defaults = RestTimeGenerator()

        let monday = defaults.generate(from: TestUtil.createDate("07-12 00:00"), to: TestUtil.createDate("07-13 00:00"))
        XCTAssertEqual(intervals(of: monday), [
            TestUtil.createInterval("07-11 23:00", "07-12 07:00"),
            TestUtil.createInterval("07-12 00:00", "07-12 09:00"),
            TestUtil.createInterval("07-12 12:00", "07-12 13:00"),
            TestUtil.createInterval("07-12 17:00", "07-13 00:00"),
            TestUtil.createInterval("07-12 18:30", "07-12 19:30"),
            TestUtil.createInterval("07-12 23:00", "07-13 07:00"),
        ])
        XCTAssertEqual(monday.map { $0.kind }, [.sleep, .offWork, .meal, .offWork, .meal, .sleep])

        let saturday = defaults.generate(from: TestUtil.createDate("07-17 00:00"), to: TestUtil.createDate("07-18 00:00"))
        XCTAssertEqual(intervals(of: saturday), [
            TestUtil.createInterval("07-16 23:00", "07-17 07:00"),
            TestUtil.createInterval("07-17 00:00", "07-18 00:00"),
            TestUtil.createInterval("07-17 12:00", "07-17 13:00"),
            TestUtil.createInterval("07-17 18:30", "07-17 19:30"),
            TestUtil.createInterval("07-17 23:00", "07-18 07:00"),
        ])
        XCTAssertEqual(saturday.map { $0.kind }, [.sleep, .offWork, .meal, .meal, .sleep])
    }

    func testNothingToGenerateForAnEmptyWindow() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 09:00"),
                                       to: TestUtil.createDate("07-12 09:00"))

        XCTAssertEqual(intervals(of: rests), [])
    }

    private func intervals(of rests: [BookedRestTime]) -> [DateInterval] {
        return rests.map { DateInterval(start: $0.startTime, end: $0.endTime) }
    }
}
