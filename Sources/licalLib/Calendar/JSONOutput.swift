//
//  JSONOutput.swift
//  lical
//
//  Created by Li Jiantang on 25/12/2026.
//

import Foundation


/// What `slot --json` prints.
public struct SlotResult: Encodable {
    public let startDate: Date
    public let endDate: Date

    public init(_ slot: DateInterval) {
        self.startDate = slot.start
        self.endDate = slot.end
    }
}

/// What `add --json` and `book --json` print.
public struct BookingResult: Encodable {
    public let created: Bool
    /// The new event, left out when nothing was created.
    public let event: CalEvent?
    /// Events in the way, whether they stopped the booking or --force booked over them.
    public let clashes: [CalEvent]

    public init(event: CalEvent?, clashes: [CalEvent]) {
        self.created = event != nil
        self.event = event
        self.clashes = clashes
    }
}

/// The one format of every --json flag: a single line, dates in epoch milliseconds. Other
/// programs parse this, so keys can be added but not renamed or removed.
public func jsonLine<T: Encodable>(_ value: T) throws -> String {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .millisecondsSince1970
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    return String(decoding: try encoder.encode(value), as: UTF8.self)
}
