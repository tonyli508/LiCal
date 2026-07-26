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
    /// calendar while the prompt is still on screen. False when access is not granted.
    public func requestCalendarPermission() -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)

        if #available(macOS 14.0, *) {
            if (status == .fullAccess) { return true }
        } else {
            if (status == .authorized) { return true }
        }

        // Anything else settled means denied, restricted, or write only, and only the user can undo that.
        guard status == .notDetermined else { return false }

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

        _ = semaphore.wait(timeout: .distantFuture)

        return accessGranted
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
    
    public func getEvents(from: Date, to: Date? = nil) -> [EKEvent] {
        let toDate = to ?? from.addingTimeInterval(60 * 60 * 24 * 30)
        let predict = eventStore.predicateForEvents(withStart: from, end: toDate, calendars: nil)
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
    
    public func createEvent(title: String, from: Date, to: Date, note: String? = nil, url: String? = nil) -> Bool {
        let event = EKEvent(eventStore: eventStore)
        event.startDate = from
        event.endDate = to
        event.title = title
        event.notes = note
        if let url = url, let urlPath = URL(string: url) {
            event.url = urlPath
        }
        event.addAlarm(EKAlarm(absoluteDate: from.addingTimeInterval(-10 * 60)))
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        do {
            try eventStore.save(event, span: EKSpan.thisEvent, commit: true)
        } catch let error {
            print(error.localizedDescription)
            return false
        }
        
        return true
    }
}
