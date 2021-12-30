//
//  TimeSlotFinderTests.swift
//  LicalTest
//
//  Created by Li Jiantang on 28/12/2021.
//

import XCTest
@testable import licalLib

class TimeSlotFinderTests: XCTestCase {
    
    let slotFinder = TimeSlotFinder()

    override func setUpWithError() throws {
        
    }

    override func tearDownWithError() throws {
        
    }

    func testEmptyBookedList() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(), startDate: TestUtil.createDate("07-12 12:01"))
        XCTAssertEqual(target, TestUtil.createDate("07-12 12:01"))
    }

}
