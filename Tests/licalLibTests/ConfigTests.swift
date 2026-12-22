//
//  ConfigTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 22/12/2026.
//

import XCTest
@testable import licalLib

/// 2021-07-12 is a Monday, 07-15 a Thursday, 07-16 a Friday.
class ConfigTests: XCTestCase {

    func testNoFileMeansEveryDefault() throws {
        let config = try LicalConfig.load(from: URL(fileURLWithPath: "/nonexistent/lical/config.json"))

        XCTAssertNil(config.calendars)
        XCTAssertNil(config.newEventCalendar)
        XCTAssertEqual(week(config.restPeriods), week(RestPeriod.defaults))
    }

    /// The written-out defaults in the config have to match the built-in ones.
    func testNoSettingsMeansEveryDefault() throws {
        let config = try parse("{}")

        XCTAssertNil(config.calendars)
        XCTAssertNil(config.newEventCalendar)
        XCTAssertEqual(week(config.restPeriods), week(RestPeriod.defaults))
    }

    func testReadsYourOwnHoursAndCalendars() throws {
        let config = try parse("""
        {
          "sleep": "23:30-09:00",
          "meals": ["13:00-14:00", "18:30-19:30"],
          "workHours": "09:30-17:30",
          "workDays": ["mon", "tue", "wed", "thu", "fri"],
          "calendars": ["Work", "Home"],
          "newEventCalendar": "Work"
        }
        """)
        let periods = config.restPeriods

        XCTAssertEqual(config.calendars, ["Work", "Home"])
        XCTAssertEqual(config.newEventCalendar, "Work")
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 08:00", minutes: 60, periods: periods),
                       TestUtil.createInterval("07-12 09:30", "07-12 10:30"))
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 12:30", minutes: 60, periods: periods),
                       TestUtil.createInterval("07-12 14:00", "07-12 15:00"), "lunch is 13:00-14:00")
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 17:00", minutes: 30, periods: periods),
                       TestUtil.createInterval("07-12 17:00", "07-12 17:30"))

        let sleep = RestTimeGenerator(periods: periods)
            .generate(from: TestUtil.createDate("07-12 00:00"), to: TestUtil.createDate("07-13 00:00"))
            .filter { $0.kind == .sleep }
            .map { DateInterval(start: $0.startTime, end: $0.endTime) }
        XCTAssertEqual(sleep, [TestUtil.createInterval("07-11 23:30", "07-12 09:00"),
                               TestUtil.createInterval("07-12 23:30", "07-13 09:00")])
    }

    func testSettingsLeftOutKeepTheirDefaults() throws {
        let periods = try parse(#"{"workHours": "08:00-16:00"}"#).restPeriods

        XCTAssertEqual(TestUtil.findSlot(from: "07-12 07:30", minutes: 60, periods: periods),
                       TestUtil.createInterval("07-12 08:00", "07-12 09:00"))
        XCTAssertEqual(TestUtil.findSlot(from: "07-12 11:30", minutes: 60, periods: periods),
                       TestUtil.createInterval("07-12 13:00", "07-12 14:00"), "default lunch is 12:00-13:00")
        XCTAssertEqual(TestUtil.findSlot(from: "07-16 15:45", minutes: 30, periods: periods),
                       TestUtil.createInterval("07-19 08:00", "07-19 08:30"), "default work days are Mon-Fri")
    }

    func testWorkDaysTakeShortOrFullNames() throws {
        let periods = try parse(#"{"workDays": ["Monday", "TUE", "wed"]}"#).restPeriods

        XCTAssertEqual(TestUtil.findSlot(from: "07-15 10:00", minutes: 30, periods: periods),
                       TestUtil.createInterval("07-19 09:00", "07-19 09:30"), "Thursday is a day off")
    }

    /// A typo would otherwise be skipped and its default used, which is how work ends up booked
    /// into hours the user thought they had blocked.
    func testMistakesStopWithAMessageNamingTheSetting() throws {
        assertRejected(#"{"workhours": "09:00-17:00"}"#, mentioning: "workhours")
        assertRejected(#"{"sleep": "23-7"}"#, mentioning: "sleep")
        assertRejected(#"{"sleep": "07:00-07:00"}"#, mentioning: "same time")
        assertRejected(#"{"meals": ["25:00-26:00"]}"#, mentioning: "meals")
        assertRejected(#"{"meals": "12:00-13:00"}"#, mentioning: "list")
        assertRejected(#"{"workHours": "22:00-06:00"}"#, mentioning: "workHours")
        assertRejected(#"{"workDays": ["mon", "funday"]}"#, mentioning: "funday")
        assertRejected(#"{"workDays": []}"#, mentioning: "workDays")
        assertRejected(#"{"calendars": []}"#, mentioning: "calendars")
        assertRejected("[]", mentioning: "JSON object")
    }

    private func parse(_ json: String) throws -> LicalConfig {
        return try LicalConfig(json: Data(json.utf8))
    }

    private func assertRejected(_ json: String, mentioning expected: String, line: UInt = #line) {
        XCTAssertThrowsError(try parse(json), line: line) { error in
            XCTAssertTrue("\(error)".contains(expected), "\"\(error)\" does not mention \(expected)", line: line)
        }
    }

    /// Every rest period over a week, as comparable text.
    private func week(_ periods: [RestPeriod]) -> [String] {
        return RestTimeGenerator(periods: periods)
            .generate(from: TestUtil.createDate("07-12 00:00"), to: TestUtil.createDate("07-19 00:00"))
            .map { "\($0.kind) \($0.startTime) \($0.endTime)" }
    }
}
