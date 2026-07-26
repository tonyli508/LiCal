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


// Foundation could give Date this conformance one day, and then it wins over this one. Accepted,
// the alternative is a wrapper type in every command's option.
extension Date: @retroactive ExpressibleByArgument {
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

/// Calendar access is granted to the app lical runs from, so the terminal is what has to be allowed.
public func requireCalendarAccess() throws {
    guard eventService.requestCalendarPermission() else {
        print("lical cannot read your calendar.")
        print("Allow it in System Settings > Privacy & Security > Calendars for the terminal app you run lical from.")
        throw ExitCode.failure
    }
}

/// The findslot service that owns Trello card assignment. Everyone runs their own, so it has to
/// come from the environment rather than be baked into the binary.
private let baseUrl: String? = {
    guard let configured = ProcessInfo.processInfo.environment["LICAL_SERVICE_URL"], !configured.isEmpty else {
        return nil
    }

    return configured.hasSuffix("/") ? configured : configured + "/"
}()

public func syncRequest(path: String, callback: @escaping (Data) -> Void) throws {
    guard let baseUrl = baseUrl else {
        print("assigning a card needs LICAL_SERVICE_URL set to your findslot service, e.g. http://localhost:8080")
        throw ExitCode.failure
    }

    guard let url = URL(string: baseUrl + path) else {
        print("LICAL_SERVICE_URL is not a usable url: \(baseUrl)")
        throw ExitCode.failure
    }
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
