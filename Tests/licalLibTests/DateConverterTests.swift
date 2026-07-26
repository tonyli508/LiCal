//
//  DateConverterTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 25/07/2026.
//

import XCTest
@testable import licalLib

class DateConverterTests: XCTestCase {

    func testFullFormatParsesAnAbsoluteDate() throws {
        let converter = DateConverter(dateFormat: "yyyy-MM-dd HH:mm")

        XCTAssertEqual(converter.convert("2021-07-12 13:00"), TestUtil.createDate("07-12 13:00"))
    }

    /// date(from:) only succeeds when the whole string is consumed, so a short format cannot claim a
    /// longer one by matching its start. That is what makes availableDateConverters safe to try in
    /// any order: at most one format can accept a given string.
    func testShortFormatDoesNotMatchALongerDate() throws {
        let converter = DateConverter(dateFormat: "mm", year: .current, month: .current, day: .today, hour: .current)

        XCTAssertNotNil(converter.convert("45"), "the converter should still accept its own format")
        XCTAssertNil(converter.convert("2021-07-12 13:00"))
    }
}
