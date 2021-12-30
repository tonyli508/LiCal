//
//  BookedRestTime.swift
//  lical
//
//  Created by Li Jiantang on 24/09/2021.
//

import Foundation


public struct BookedRestTime: BookedTime {
    public let startTime: Date
    public let endTime: Date
    
    public init(startTime: Date, endTime: Date) {
        self.startTime = startTime
        self.endTime = endTime
    }
}
