//
//  TimeUtil.swift
//  LicalTest
//
//  Created by Li Jiantang on 28/12/2021.
//

import Foundation
@testable import licalLib

public class TestUtil {
    
    public static func createBookTimes(_ times: String...) -> [BookedTime] {
        var bookedTimes = [BookedTime]()
        var start: Date? = nil
        
        for time in times {
            if let _start = start {
                bookedTimes.append(BookedRestTime(startTime: _start, endTime: createDate(time)))
            } else {
                start = createDate(time)
            }
        }
        
        return bookedTimes
    }
    
    public static func createDate(_ format: String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "YYYY-MM-dd HH:mm"
        let date = dateFormatter.date(from: "2021-\(format)")
        if date == nil {
            fatalError("Invalid date string format")
        }
        
        return date!
    }
}
