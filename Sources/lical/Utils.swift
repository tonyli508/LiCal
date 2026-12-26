//
//  Utils.swift
//  lical
//
//  Created by Li Jiantang on 21/07/2021.
//

import Foundation
import ArgumentParser
import EventKit
import licalLib

public let availableDateConverters: [DateConvertable] = [
    RelativeDateConverter(type: .min),
    RelativeDateConverter(type: .hour),
    RelativeDateConverter(type: .day),
    RelativeDateConverter(type: .week),
    RelativeDateConverter(type: .month),
    DateConverter(dateFormat: "MMM dd, HH:mm", year: .current),
    DateConverter(dateFormat: "dd, HH:mm", year: .current, month: .current),
    DateConverter(dateFormat: "HH:mm", year: .current, month: .current, day: .today),
    DateConverter(dateFormat: "mm", year: .current, month: .current, day: .today, hour: .current, minute: .relative),
    DateConverter(dateFormat: "yyyy-MM-dd HH:mm"),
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

    /// Every date option defaults to now. --help would print the moment it ran, in UTC.
    public var defaultValueDescription: String { return "now" }
}

extension EventKind: ExpressibleByArgument {
    public init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

extension EventDuration: ExpressibleByArgument {
    public init?(argument: String) {
        self.init(argument)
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

/// Problems go to stderr, so stdout holds nothing but the result, which --json callers parse.
public func printError(_ message: String) {
    FileHandle.standardError.write(Data((message + "\n").utf8))
}

extension ExitCode {
    /// No calendar access, a broken config file, or a failed save. ExitCode.failure is kept for a
    /// normal "no": no free slot, or a clash.
    static let cannotRun = ExitCode(2)
}

private let calendarSettings = "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars"

/// macOS hands calendar access to the app lical was launched from rather than to lical, so the
/// terminal is what the user has to allow. TERM_PROGRAM is only a hint at which one that is.
private func terminalName() -> String {
    switch ProcessInfo.processInfo.environment["TERM_PROGRAM"] {
    case "Apple_Terminal":
        return "Terminal"
    case "iTerm.app":
        return "iTerm"
    case .some(let name) where !name.isEmpty:
        return name
    default:
        return "the terminal app you run lical from"
    }
}

public func requireCalendarAccess() throws {
    switch eventService.requestCalendarAccess() {
    case .granted:
        return

    case .denied:
        printError("lical cannot read your calendar.")
        printError("macOS gives calendar access to the app lical runs from, so allow \(terminalName()) under")
        printError("Privacy & Security > Calendars:")
        printError("  open \"\(calendarSettings)\"")

    case .writeOnly:
        printError("lical can add events to your calendar but not read it, so it cannot see what clashes.")
        printError("Change \(terminalName()) from write only to full access under Privacy & Security > Calendars:")
        printError("  open \"\(calendarSettings)\"")

    case .restricted:
        printError("Calendar access is blocked on this Mac by a policy such as MDM or Screen Time.")
        printError("lical cannot ask for it, and you may not be able to grant it yourself.")

    case .noAnswer:
        printError("Nothing answered the calendar permission prompt.")
        printError("It cannot be shown over ssh or from a background job, so run lical once in a terminal")
        printError("on the Mac itself to grant access.")
    }

    throw ExitCode.cannotRun
}

let configPath = "~/.config/lical/config.json"
private let configURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".config/lical/config.json")

/// The user's hours and calendars, or the defaults when there is no config file. A broken file
/// stops the command: carrying on with the defaults would book work into hours the user blocked.
public func loadConfig() throws -> LicalConfig {
    do {
        return try LicalConfig.load(from: configURL)
    } catch let error as ConfigError {
        printError("\(configPath): \(error)")
    } catch {
        printError("cannot read \(configPath): \(error.localizedDescription)")
    }

    throw ExitCode.cannotRun
}

/// The calendars the config file names, nil when it names none. Two accounts can both have a
/// calendar called "Calendar", so every calendar with a listed title is read.
public func configuredCalendars(_ config: LicalConfig) throws -> [EKCalendar]? {
    guard let titles = config.calendars else { return nil }

    let all = eventService.eventCalendars()
    if let missing = titles.first(where: { title in !all.contains { $0.title == title } }) {
        printError("\(configPath): calendars has \"\(missing)\", but no calendar is called that.")
        printError("Run lical calendars to list the names.")
        throw ExitCode.cannotRun
    }

    return all.filter { titles.contains($0.title) }
}

/// The calendar the config file says new events go to, nil when it says nothing.
public func configuredNewEventCalendar(_ config: LicalConfig) throws -> EKCalendar? {
    guard let title = config.newEventCalendar else { return nil }

    let named = eventService.eventCalendars().filter { $0.title == title }
    if let writable = named.first(where: { $0.allowsContentModifications }) {
        return writable
    }

    if (named.isEmpty) {
        printError("\(configPath): newEventCalendar is \"\(title)\", but no calendar is called that.")
    } else {
        printError("\(configPath): newEventCalendar is \"\(title)\", which is read-only.")
    }
    printError("Run lical calendars to list the names.")
    throw ExitCode.cannotRun
}

/// Saves the event and hands it back as saved. A failure is reported and exits.
public func createEvent(title: String, from: Date, to: Date, note: String, url: String,
                        calendar: EKCalendar?) throws -> CalEvent {
    do {
        return CalEvent(try eventService.createEvent(title: title, from: from, to: to, note: note, url: url,
                                                     calendar: calendar))
    } catch {
        printError("could not save the event: \(error.localizedDescription)")
        throw ExitCode.cannotRun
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
