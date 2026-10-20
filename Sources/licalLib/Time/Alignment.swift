//
//  Alignment.swift
//  lical
//
//  Created by Li Jiantang on 20/10/2026.
//

import Foundation


public extension Date {

    /// The next point in the day that lands on a whole multiple of `minutes`, or self when it
    /// already does. A search starting at "now" otherwise offers a slot at 14:23:41.
    func alignedUp(toMinutes minutes: Int, calendar: Calendar = .current) -> Date {
        guard minutes > 0 else { return self }

        let startOfDay = calendar.startOfDay(for: self)
        let step = Double(minutes * 60)
        let intoDay = timeIntervalSince(startOfDay)

        return startOfDay.addingTimeInterval((intoDay / step).rounded(.up) * step)
    }
}
