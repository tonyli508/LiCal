//
//  DateConvertable.swift
//  
//
//  Created by Li Jiantang on 25/10/2019.
//

import Foundation


/// Something can convert a specific type date string to date type
public protocol DateConvertable {
    
    /// Converft date string to date, nil if cannot convert
    /// - Parameter dateString: date string
    func convert(_ dateString: String) -> Date?
}


public enum DateConverterYear {
    case current
    case next
    case none
}

public enum DateConverterMonth {
    case current
    case next
    case none
}

public enum DateConverterDay {
    case today
    case tomorrow
    case none
}

public enum DateConverterHour {
    case current
    case next
    case none
}

public enum DateConverterMinutes {
    case relative
    case none
}
