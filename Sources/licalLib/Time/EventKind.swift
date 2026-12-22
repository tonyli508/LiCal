//
//  EventKind.swift
//  lical
//
//  Created by Li Jiantang on 25/07/2026.
//

import Foundation


/// What a new event is for, which decides how much rest time it has to respect.
public enum EventKind: String {
    case work
    case meal
}

/// A kind of daily rest period.
public enum RestKind {
    case sleep
    case meal
    /// Outside working hours, including whole days off.
    case offWork
}

public extension RestKind {

    /// Sleep is off limits to everything. Meal time and time off work only keep work out, so a
    /// dinner can still be booked at 18:30 or on a Saturday.
    func blocks(_ eventKind: EventKind) -> Bool {
        switch self {
        case .sleep:
            return true
        case .meal, .offWork:
            return eventKind == .work
        }
    }
}
