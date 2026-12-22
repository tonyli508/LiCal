//
//  LicalConfig.swift
//  lical
//
//  Created by Li Jiantang on 22/12/2026.
//

import Foundation


/// A problem with the config file, worded for the person who wrote it.
public struct ConfigError: Error, CustomStringConvertible {
    public let description: String
}

/// The user's own hours and calendars, read from a JSON file. Every setting is optional and
/// falls back to its default, so `{}` and no file at all behave the same.
public struct LicalConfig {
    public let restPeriods: [RestPeriod]
    /// Titles of the calendars slot and add read, nil for every calendar.
    public let calendars: [String]?
    /// Title of the calendar add writes to, nil for the system default.
    public let newEventCalendar: String?

    public static let defaults = LicalConfig(restPeriods: RestPeriod.defaults, calendars: nil, newEventCalendar: nil)

    private static let defaultSleep = "23:00-07:00"
    private static let defaultMeals = ["12:00-13:00", "18:30-19:30"]
    private static let defaultWorkHours = "09:00-17:00"
    private static let defaultWorkDays = ["mon", "tue", "wed", "thu", "fri"]

    init(restPeriods: [RestPeriod], calendars: [String]?, newEventCalendar: String?) {
        self.restPeriods = restPeriods
        self.calendars = calendars
        self.newEventCalendar = newEventCalendar
    }

    /// The file at `url`, or every default when there is no file.
    public static func load(from url: URL) throws -> LicalConfig {
        guard FileManager.default.fileExists(atPath: url.path) else { return .defaults }
        return try LicalConfig(json: Data(contentsOf: url))
    }

    public init(json: Data) throws {
        let raw = try RawConfig.decode(json)

        let sleep = try TimeRange(raw.sleep ?? Self.defaultSleep, setting: "sleep")
        let meals = try (raw.meals ?? Self.defaultMeals).map { try TimeRange($0, setting: "meals") }
        let workHours = try TimeRange(raw.workHours ?? Self.defaultWorkHours, setting: "workHours")
        let workDays = try Self.weekdays(raw.workDays ?? Self.defaultWorkDays)

        // Unlike sleep, work hours cannot run past midnight, the time off work is built around them.
        guard workHours.minutes(of: workHours.start) < workHours.minutes(of: workHours.end) else {
            throw ConfigError(description: "workHours \"\(raw.workHours ?? "")\" has to end later the same day")
        }

        if let calendars = raw.calendars, calendars.isEmpty {
            throw ConfigError(description: "calendars is empty, list at least one, or leave it out to read every calendar")
        }

        self.restPeriods = [RestPeriod(kind: .sleep, start: sleep.start, end: sleep.end)]
            + meals.map { RestPeriod(kind: .meal, start: $0.start, end: $0.end) }
            + RestPeriod.workHours(from: workHours.start, to: workHours.end, on: workDays)
        self.calendars = raw.calendars
        self.newEventCalendar = raw.newEventCalendar
    }

    private static func weekdays(_ names: [String]) throws -> Set<Weekday> {
        guard !names.isEmpty else {
            throw ConfigError(description: "workDays is empty, list at least one day, e.g. [\"mon\", \"tue\"]")
        }

        let fullNames: [(String, Weekday)] = [
            ("sunday", .sunday), ("monday", .monday), ("tuesday", .tuesday), ("wednesday", .wednesday),
            ("thursday", .thursday), ("friday", .friday), ("saturday", .saturday),
        ]

        return try Set(names.map { (name: String) throws -> Weekday in
            let typed = name.lowercased().trimmingCharacters(in: .whitespaces)
            guard typed.count >= 3, let match = fullNames.first(where: { $0.0.hasPrefix(typed) }) else {
                throw ConfigError(description: "workDays has \"\(name)\", use day names like \"mon\" or \"monday\"")
            }
            return match.1
        })
    }
}

/// The file as written, before any value is checked.
private struct RawConfig: Decodable {
    let sleep: String?
    let meals: [String]?
    let workHours: String?
    let workDays: [String]?
    let calendars: [String]?
    let newEventCalendar: String?

    private static let settings: Set<String> = ["sleep", "meals", "workHours", "workDays", "calendars", "newEventCalendar"]

    /// A misspelt setting would otherwise be skipped without a word and its default used instead.
    static func decode(_ json: Data) throws -> RawConfig {
        guard let object = try? JSONSerialization.jsonObject(with: json), let settingsFound = object as? [String: Any] else {
            throw ConfigError(description: "not a JSON object like {\"workHours\": \"09:00-17:00\"}")
        }

        if let unknown = settingsFound.keys.sorted().first(where: { !settings.contains($0) }) {
            throw ConfigError(description: "no setting called \"\(unknown)\", the settings are: \(settings.sorted().joined(separator: ", "))")
        }

        do {
            return try JSONDecoder().decode(RawConfig.self, from: json)
        } catch DecodingError.typeMismatch(_, let context) {
            let setting = context.codingPath.first?.stringValue ?? "a setting"
            let expected = ["meals", "workDays", "calendars"].contains(setting) ? "a list of strings" : "a string"
            throw ConfigError(description: "\(setting) has to be \(expected)")
        }
    }
}

/// "HH:mm-HH:mm", e.g. "23:00-07:00". It may run over midnight.
private struct TimeRange {
    let start: TimeOfDay
    let end: TimeOfDay

    init(_ text: String, setting: String) throws {
        let invalid = ConfigError(description: "\(setting) has \"\(text)\", write times like \"12:00-13:00\"")
        let parts = text.split(separator: "-").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 2, let start = Self.time(parts[0]), let end = Self.time(parts[1]) else { throw invalid }
        guard start != end else {
            throw ConfigError(description: "\(setting) has \"\(text)\", which starts and ends at the same time")
        }

        self.start = start
        self.end = end
    }

    func minutes(of time: TimeOfDay) -> Int {
        return time.hour * 60 + time.minute
    }

    private static func time(_ text: String) -> TimeOfDay? {
        let parts = text.split(separator: ":")
        guard parts.count == 2, parts[1].count == 2,
              let hour = Int(parts[0]), let minute = Int(parts[1]),
              (0..<24).contains(hour), (0..<60).contains(minute) else {
            return nil
        }
        return TimeOfDay(hour, minute)
    }
}
