//
//  Utils.swift
//  lical
//
//  Created by Li Jiantang on 21/07/2021.
//  Copyright © 2021 Li Jiantang. All rights reserved.
//

import Foundation
import ArgumentParser
import licalLib

public let availableDateConverters: [DateConvertable] = [
    RelativeDateConverter(type: .min),
    RelativeDateConverter(type: .hour),
    RelativeDateConverter(type: .day),
    RelativeDateConverter(type: .month),
    // Longest format first, DateFormatter is happy to match a prefix, so "mm" would otherwise
    // read "2021-07-12 13:00" as 20 minutes past the current hour.
    DateConverter(dateFormat: "yyyy-MM-dd HH:mm"),
    DateConverter(dateFormat: "MMM dd, HH:mm", year: .current),
    DateConverter(dateFormat: "dd, HH:mm", year: .current, month: .current),
    DateConverter(dateFormat: "HH:mm", year: .current, month: .current, day: .today),
    DateConverter(dateFormat: "mm", year: .current, month: .current, day: .today, hour: .current),
]

public func convertDate(text: String) -> Date? {
    var date: Date?
    
    for formatter in availableDateConverters {
        date = formatter.convert(text)
        if date != nil {
            return date
        }
    }
    
    return date
}


extension Date: ExpressibleByArgument {
    public init?(argument: String) {
        guard let date = convertDate(text: argument) else { return nil }
        self = date
    }
}

extension EventKind: ExpressibleByArgument {
    public init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

private let outputDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    return formatter
}()

public func formatDate(_ date: Date) -> String {
    return outputDateFormatter.string(from: date)
}

private let baseUrl = "http://192.168.0.143:8080/"

public func syncRequest(path: String, callback: @escaping (Data) -> Void) {
    guard let url = URL(string: baseUrl + path) else { return }
    let semaphore = DispatchSemaphore(value: 0)
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    let session = URLSession.shared
    session.dataTask(with: request) { data, response, error in
        
        guard let data = data,
              error == nil else {
            print("error: \(String(describing: error?.localizedDescription ?? ""))")
            semaphore.signal()
            return
        }
        
        callback(data)
        
        semaphore.signal()
        
    }.resume()
    
    _ = semaphore.wait(timeout: .distantFuture)
}

public func encodeUrlQuery(_ param: String) -> String {
    let result = param.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
    return result ?? ""
}
