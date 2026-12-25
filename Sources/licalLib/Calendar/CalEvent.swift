//
//  CalEvent.swift
//  lical
//
//  Created by Li Jiantang on 10/07/2021.
//

import Foundation
import EventKit

public struct CalEvent: Codable {
    public let id: String
    public let title: String
    public let startDate: Date
    public let endDate: Date
    
    public init(id: String, title: String, startDate: Date, endDate: Date) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
    }

    /// EventKit can hand over an event with no title or identifier.
    public init(_ event: EKEvent) {
        self.init(id: event.eventIdentifier ?? "", title: event.title ?? "",
                  startDate: event.startDate, endDate: event.endDate)
    }
}
