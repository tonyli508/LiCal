//
//  BookedRestTime.swift
//  lical
//
//  Created by Li Jiantang on 24/09/2021.
//

import Foundation


public struct BookedRestTime: BookedTime {
    public let kind: RestKind
    public let startTime: Date
    public let endTime: Date

    public init(kind: RestKind, startTime: Date, endTime: Date) {
        self.kind = kind
        self.startTime = startTime
        self.endTime = endTime
    }
}
