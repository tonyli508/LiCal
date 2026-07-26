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

    /// DateFormatter is happy to match a prefix and ignore the rest, so a short format will claim a
    /// full date string. This is why availableDateConverters has to try the longest format first.
    func testShortFormatAlsoMatchesTheStartOfALongerDate() throws {
        let converter = DateConverter(dateFormat: "mm", year: .current, month: .current, day: .today, hour: .current)

        XCTAssertNotNil(converter.convert("2021-07-12 13:00"))
    }
}
