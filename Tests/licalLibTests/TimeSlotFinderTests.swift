//
//  TimeSlotFinderTests.swift
//  licalLibTests
//
//  Created by Li Jiantang on 28/12/2021.
//

import XCTest
@testable import licalLib

class TimeSlotFinderTests: XCTestCase {

    let slotFinder = TimeSlotFinder()
    let halfHour: TimeInterval = 30 * 60
    let hour: TimeInterval = 60 * 60

    // MARK: - booked events only

    func testEmptyBookedListBooksStraightAway() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     startDate: TestUtil.createDate("07-12 12:01"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 12:01", "07-12 12:31"))
    }

    /// An event with no length is a mistake, not a slot the caller can use.
    func testNoSlotForNonPositiveDuration() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     startDate: TestUtil.createDate("07-12 12:01"),
                                     duration: 0)

        XCTAssertNil(target)
    }

    func testTakesTheGapBeforeTheFirstBookingWhenItIsBigEnough() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 10:00", "07-12 11:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: hour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 09:00", "07-12 10:00"))
    }

    func testSkipsPastABookingWhenTheGapIsTooSmall() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 09:30", "07-12 10:30"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: hour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 10:30", "07-12 11:30"))
    }

    /// Overlapping bookings must not leave a phantom gap between them.
    func testTreatsOverlappingBookingsAsOneBusyBlock() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 09:00", "07-12 10:00",
                                                                          "07-12 09:30", "07-12 11:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 11:00", "07-12 11:30"))
    }

    func testTreatsBackToBackBookingsAsOneBusyBlock() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 09:00", "07-12 10:00",
                                                                          "07-12 10:00", "07-12 11:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 11:00", "07-12 11:30"))
    }

    func testHandlesBookingsGivenOutOfOrder() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 11:00", "07-12 12:00",
                                                                          "07-12 09:00", "07-12 10:45"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 12:00", "07-12 12:30"))
    }

    func testIgnoresBookingsThatAlreadyFinished() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 08:00", "07-12 09:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 09:00", "07-12 09:30"))
    }

    /// A meeting running right now still has to be waited out.
    func testWaitsOutABookingThatStartedBeforeTheSearch() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 08:30", "07-12 09:30"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 09:30", "07-12 10:00"))
    }

    func testIgnoresBookingsWithNoLength() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 09:00", "07-12 09:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: halfHour)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 09:00", "07-12 09:30"))
    }

    // MARK: - work events against rest time

    /// Work must not eat into lunch, even when the calendar itself is empty.
    func testWorkEventIsPushedPastLunch() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 11:45"),
                                     duration: halfHour,
                                     kind: .work)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 13:00", "07-12 13:30"))
    }

    /// Nothing gets booked overnight, the slot lands after the sleep block instead.
    func testWorkEventIsPushedPastSleepToTheNextMorning() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 22:30"),
                                     duration: hour,
                                     kind: .work)

        XCTAssertEqual(target, TestUtil.createInterval("07-13 07:00", "07-13 08:00"))
    }

    func testWorkEventStillAvoidsBookedEventsAlongsideRestTime() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 13:00", "07-12 14:00"),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 11:45"),
                                     duration: halfHour,
                                     kind: .work)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 14:00", "07-12 14:30"))
    }

    // MARK: - meal events against rest time

    /// The point of the meal kind, a lunch meeting belongs in the lunch window.
    func testMealEventIsBookedIntoTheLunchWindow() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: hour,
                                     kind: .meal)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 12:00", "07-12 13:00"))
    }

    func testMealEventMovesToTheNextWindowWhenLunchIsTakenByAnEvent() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes("07-12 12:00", "07-12 13:00"),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: hour,
                                     kind: .meal)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 18:30", "07-12 19:30"))
    }

    func testMealEventSkipsWindowsThatAlreadyPassed() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 14:00"),
                                     duration: hour,
                                     kind: .meal)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 18:30", "07-12 19:30"))
    }

    /// Too long for any meal window, so it falls back to the earliest free time rather than failing.
    func testMealEventFallsBackToTheEarliestSlotWhenNoWindowIsLongEnough() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: 90 * 60,
                                     kind: .meal)

        XCTAssertEqual(target, TestUtil.createInterval("07-12 09:00", "07-12 10:30"))
    }

    /// Sleep blocks a meal event just as it blocks work.
    func testMealEventIsStillPushedPastSleep() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 23:30"),
                                     duration: 90 * 60,
                                     kind: .meal)

        XCTAssertEqual(target, TestUtil.createInterval("07-13 07:00", "07-13 08:30"))
    }

    func testNoSlotForNonPositiveDurationWithRestTime() throws {
        let target = slotFinder.find(bookedList: TestUtil.createBookTimes(),
                                     restTimes: TestUtil.createRestTimes("07-12 00:00", "07-14 00:00"),
                                     startDate: TestUtil.createDate("07-12 09:00"),
                                     duration: -60,
                                     kind: .work)

        XCTAssertNil(target)
    }
}
