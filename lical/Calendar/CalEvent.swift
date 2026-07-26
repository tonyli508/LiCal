//
//  CalEvent.swift
//  lical
//
//  Created by Li Jiantang on 10/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
//

import Foundation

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
}
