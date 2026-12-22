//
//  EventsService.swift
//  lical
//
//  Created by Li Jiantang on 22/08/2021.
//

import Foundation
import EventKit

public class EventsService {
    private let eventStore = EKEventStore()

    public init() {

    }

    /// Blocks until the user answers the system prompt, otherwise the first run reads an empty
    /// calendar while the prompt is still on screen.
    public func requestCalendarAccess(waitingUpTo timeout: TimeInterval = 120) -> CalendarAccess {
        if let answered = settledAccess() {
            return answered
        }

        var accessGranted = false
        let semaphore = DispatchSemaphore(value: 0)
        let completion: EKEventStoreRequestAccessCompletionHandler = { granted, error in
            accessGranted = granted
            if let error = error {
                print("calendar permission encounter error: \(error.localizedDescription)")
            }
            semaphore.signal()
        }

        if #available(macOS 14.0, *) {
            eventStore.requestFullAccessToEvents(completion: completion)
        } else {
            eventStore.requestAccess(to: .event, completion: completion)
        }

        // Over ssh or in a launchd job there is nobody to answer the prompt, do not wait for ever.
        guard semaphore.wait(timeout: .now() + timeout) == .success else {
            return .noAnswer
        }

        return accessGranted ? .granted : .denied
    }

    /// The answer macOS already holds, nil while the user has never been asked.
    private func settledAccess() -> CalendarAccess? {
        // .fullAccess and .writeOnly only exist from macOS 14, and .authorized is the old spelling
        // of .fullAccess rather than a separate case, so this cannot be one switch.
        let status = EKEventStore.authorizationStatus(for: .event)

        if (status == .notDetermined) { return nil }
        if (status == .restricted) { return .restricted }
        if (status == .denied) { return .denied }

        if #available(macOS 14.0, *) {
            if (status == .writeOnly) { return .writeOnly }
            return status == .fullAccess ? .granted : .denied
        }

        return status == .authorized ? .granted : .denied
    }

    public func requestReminderPermission() {
        eventStore.requestAccess(to: .reminder) { granted, error in
            if (!granted) {
                print("reminder permission encounter error: \(String(describing: error))")
            }
        }
    }
    
    public func getEvent(eventId: String) -> EKEvent? {
        return eventStore.event(withIdentifier: eventId)
    }
    
    public func eventCalendars() -> [EKCalendar] {
        return eventStore.calendars(for: .event)
    }

    /// Events in `calendars`, or in every calendar when nil.
    public func getEvents(from: Date, to: Date? = nil, calendars: [EKCalendar]? = nil) -> [EKEvent] {
        let toDate = to ?? from.addingTimeInterval(60 * 60 * 24 * 30)
        let predict = eventStore.predicateForEvents(withStart: from, end: toDate, calendars: calendars)
        let events = eventStore.events(matching: predict)
        return events
    }
    
    public func getReminders(from: Date, to: Date? = nil) {
        let toDate = to ?? from.addingTimeInterval(60 * 60 * 24 * 30)
        let predict = eventStore.predicateForIncompleteReminders(withDueDateStarting: from, ending: toDate, calendars: nil)
        eventStore.fetchReminders(matching: predict) { reminders in
            print("reminders: \(String(describing: reminders))")
        }
    }
    
    /// Saves to `calendar`, or to the system's default calendar for new events when nil.
    public func createEvent(title: String, from: Date, to: Date, note: String? = nil, url: String? = nil,
                            calendar: EKCalendar? = nil) -> Bool {
        let event = EKEvent(eventStore: eventStore)
        event.startDate = from
        event.endDate = to
        event.title = title
        event.notes = note
        if let url = url, let urlPath = URL(string: url) {
            event.url = urlPath
        }
        event.addAlarm(EKAlarm(absoluteDate: from.addingTimeInterval(-10 * 60)))
        event.calendar = calendar ?? eventStore.defaultCalendarForNewEvents
        
        do {
            try eventStore.save(event, span: EKSpan.thisEvent, commit: true)
        } catch let error {
            print(error.localizedDescription)
            return false
        }
        
        return true
    }
}
