//
//  RelativeDateConverterTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 20/10/2026.
//

import XCTest
@testable import licalLib

class RelativeDateConverterTests: XCTestCase {

    let converter = RelativeDateConverter(type: .min)

    func testRelativeMinutesParse() throws {
        XCTAssertNotNil(converter.convert("in 5 mins"))
        XCTAssertNotNil(converter.convert("in 1 min"))
    }

    /// The match range used to be measured in UTF-8 bytes against a UTF-16 string, so anything
    /// outside ASCII overran it and trapped. Not a rare input: iOS types the curly quote in
    /// "don't" by itself.
    func testTextOutsideAsciiIsRejectedRatherThanTrapping() throws {
        XCTAssertNil(converter.convert("明天"))
        XCTAssertNil(converter.convert("café"))
        XCTAssertNil(converter.convert("don’t"))
        XCTAssertNil(converter.convert("🎉"))
        XCTAssertNil(converter.convert("买牛奶; 记得带袋子"))
    }

    /// The pattern is unanchored, so a date still has to be found next to text outside ASCII.
    func testRelativeMinutesStillParseNextToTextOutsideAscii() throws {
        XCTAssertNotNil(converter.convert("🎉 in 5 mins"))
        XCTAssertNotNil(converter.convert("in 5 mins 🎉"))
        XCTAssertNotNil(converter.convert("café in 5 mins"))
    }
}
