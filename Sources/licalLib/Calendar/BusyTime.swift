//
//  BusyTime.swift
//  lical
//
//  Created by Li Jiantang on 22/12/2026.
//

import Foundation
import EventKit

/// What decides whether an event takes up time. EKEvent has all of it; tests use a plain struct
/// because EventKit does not let them set an event's status or attendees.
public protocol BusyCheckable {
    var isAllDay: Bool { get }
    var availability: EKEventAvailability { get }
    var status: EKEventStatus { get }
    /// The user was invited and said no.
    var declinedByUser: Bool { get }
}

extension EKEvent: BusyCheckable {
    public var declinedByUser: Bool {
        return attendees?.contains { $0.isCurrentUser && $0.participantStatus == .declined } ?? false
    }
}

public extension BusyCheckable {

    /// Whether `slot` and `book` should keep off this event, and `add` should call it a clash.
    var blocksTime: Bool {
        if (status == .canceled || declinedByUser) { return false }

        // All-day events are birthdays, holidays and reminders far more often than real
        // absences, and calendars mark them free by default, so only one marked busy, like an
        // out-of-office day, takes the day.
        if (isAllDay) {
            return availability == .busy || availability == .unavailable
        }

        // Tentative and unknown count: many calendars never set availability at all, and
        // skipping those would hide every meeting on them.
        return availability != .free
    }
}
