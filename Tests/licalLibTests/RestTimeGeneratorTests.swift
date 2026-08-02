//
//  RestTimeGeneratorTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 25/07/2026.
//

import XCTest
@testable import licalLib

class RestTimeGeneratorTests: XCTestCase {

    let generator = RestTimeGenerator()

    func testGeneratesTheDefaultPeriodsForADay() throws {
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

    func testNothingToGenerateForAnEmptyWindow() throws {
        let rests = generator.generate(from: TestUtil.createDate("07-12 09:00"),
                                       to: TestUtil.createDate("07-12 09:00"))

        XCTAssertEqual(intervals(of: rests), [])
    }

    private func intervals(of rests: [BookedRestTime]) -> [DateInterval] {
        return rests.map { DateInterval(start: $0.startTime, end: $0.endTime) }
    }
}
