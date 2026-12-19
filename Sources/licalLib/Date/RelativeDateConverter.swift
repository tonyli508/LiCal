//
//  RelativeDateConverter.swift
//  
//
//  Created by Li Jiantang on 25/10/2019.
//

import Foundation

public enum RelativeDateType: String {
    case min
    case hour
    case day
    case week
    case month
}

open class RelativeDateConverter: DateConvertable {
    
    public let relativeType: RelativeDateType
    
    public init(type: RelativeDateType) {
        self.relativeType = type
    }
    
    public func convert(_ dateString: String) -> Date? {
        
        guard let numStr = match(dateString: dateString), let num = Int(numStr.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return nil
        }
        
        let calendar = Calendar.current
        var now = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: Date())
        
        switch relativeType {
        case .min:
            now.minute = (now.minute ?? 0) + num
        case .hour:
            now.hour = (now.hour ?? 0) + num
        case .day:
            now.day = (now.day ?? 0) + num
        case .week:
            now.day = (now.day ?? 0) + num * 7
        case .month:
            now.month = (now.month ?? 0) + num
        }
        
        return calendar.date(from: now)
    }
    
    func match(dateString: String) -> String? {
        
        let expression = "in (\\d+) \(relativeType.rawValue)[s]*"
        let matches = dateString.match(pattern: expression)
        
        if matches.count > 1 {
            return matches[1]
        }
        
        return nil
    }
}

public extension String {
    
    func match(pattern: String) -> [String] {
        let regex = try? NSRegularExpression(pattern: pattern, options: NSRegularExpression.Options.caseInsensitive)
        // NSRegularExpression counts UTF-16 units. Any non-ASCII character has more UTF-8 bytes
        // than UTF-16 units, so measuring in bytes ran the range off the end and trapped.
        let range = NSRange(self.startIndex..., in: self)
        if let matches = regex?.matches(in: self, options: NSRegularExpression.MatchingOptions(), range: range) {
            var groupMatches = [String]()
            for match in matches {
                let rangeCount = match.numberOfRanges
                
                for group in 0..<rangeCount {
                    groupMatches.append((self as NSString).substring(with: match.range(at: group)))
                }
            }
            
            return groupMatches
        }
        
        return []
    }
}
