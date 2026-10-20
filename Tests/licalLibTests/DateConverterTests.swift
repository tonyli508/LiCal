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

    /// A DateFormatter follows the user's locale unless told otherwise, so an English month name
    /// is not portable. DateConverter pins en_US_POSIX, which is what makes its fixed formats safe
    /// on a Mac that is not set to English.
    func testMonthNameParsesWhateverTheUsersLocaleIs() throws {
        let unpinned = DateFormatter()
        unpinned.dateFormat = "MMM dd, HH:mm"
        unpinned.locale = Locale(identifier: "fr_FR")
        XCTAssertNil(unpinned.date(from: "Jul 27, 13:00"), "a French locale should reject an English month")

        let converter = DateConverter(dateFormat: "MMM dd, HH:mm", year: .current)
        XCTAssertNotNil(converter.convert("Jul 27, 13:00"))
        XCTAssertEqual(converter.dateFormatter.locale.identifier, "en_US_POSIX")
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
