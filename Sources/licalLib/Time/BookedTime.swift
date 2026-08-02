//
//  BookedTime.swift
//  lical
//
//  Created by Li Jiantang on 24/09/2021.
//

import Foundation


public protocol BookedTime {
    var startTime: Date { get }
    var endTime: Date { get }
}
