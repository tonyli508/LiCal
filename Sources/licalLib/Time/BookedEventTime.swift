//
//  BookedEventTime.swift
//  lical
//
//  Created by Li Jiantang on 25/07/2026.
//

import Foundation


/// Time already taken by an event on the calendar.
public struct BookedEventTime: BookedTime {
    public let startTime: Date
    public let endTime: Date

    public init(startTime: Date, endTime: Date) {
        self.startTime = startTime
        self.endTime = endTime
    }
}
