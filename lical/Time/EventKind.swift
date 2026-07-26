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
}

public extension RestKind {

    /// Sleep is off limits to everything, meal time only keeps work out.
    func blocks(_ eventKind: EventKind) -> Bool {
        switch self {
        case .sleep:
            return true
        case .meal:
            return eventKind == .work
        }
    }
}
