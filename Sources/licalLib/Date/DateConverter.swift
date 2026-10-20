//
//  DateConverter.swift
//  
//
//  Created by Li Jiantang on 24/10/2019.
//

import Foundation

open class DateConverter: DateConvertable {
    
    let dateFormatter: DateFormatter
    // default values
    let year: DateConverterYear
    let month: DateConverterMonth
    let day: DateConverterDay
    let hour: DateConverterHour
    let minute: DateConverterMinutes
    
    public init(dateFormat: String, year: DateConverterYear = .none, month: DateConverterMonth = .none, day: DateConverterDay = .none, hour: DateConverterHour = .none, minute: DateConverterMinutes = .none) {
        self.dateFormatter = DateFormatter()
        // A fixed dateFormat still reads month names and numerals through the user's locale, so
        // "Jul 27, 13:00" would not parse on a Mac set to French. Pin it.
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = dateFormat
        self.year = year
        self.month = month
        self.day = day
        self.hour = hour
        self.minute = minute
    }
    
    public func convert(_ dateString: String) -> Date? {
        let date = dateFormatter.date(from: dateString)
        return trim(date: date)
    }
    
    public func trim(date: Date?) -> Date? {
        
        guard let date = date else { return nil }
        
        let calendar = Calendar.current
        let now = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: Date())
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        
        switch year {
        case .current:
            components.year = now.year
        case .next:
            components.year = (now.year ?? 0) + 1
        case .none:
            break
        }
        
        switch month {
        case .current:
            components.month = now.month
        case .next:
            components.month = (now.month ?? 0) + 1
        case .none:
            break
        }
        
        switch day {
        case .today:
            components.day = now.day
        case .tomorrow:
            components.day = (now.day ?? 0) + 1
        case .none:
            break
        }
        
        switch hour {
        case .current:
            components.hour = now.hour
        case .next:
            components.hour = (now.hour ?? 0) + 1
        case .none:
            break
        }
        
        switch minute {
        case .relative:
            // A bare "30" means half past, and half past this hour may already be behind us.
            if let candidate = calendar.date(from: components), candidate < Date() {
                components.hour = (components.hour ?? 0) + 1
            }
        case .none:
            break
        }
        
        return calendar.date(from: components)
    }
}
