//
//  CalEvent.swift
//  lical
//
//  Created by Li Jiantang on 10/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
//

import Foundation

struct CalEvent: Codable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
}
