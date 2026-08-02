//
//  TimeSlotFinder.swift
//  lical
//
//  Created by Li Jiantang on 24/09/2021.
//

import Foundation


public class TimeSlotFinder {

    public init() {}

    /// Earliest slot of `duration` at or after `startDate` that clashes with nothing in `bookedList`.
    /// Nil when `duration` is not a positive length.
    public func find(bookedList: [BookedTime], startDate: Date, duration: TimeInterval) -> DateInterval? {
        guard duration > 0 else { return nil }
        return firstGap(in: merged(bookedList, endingAfter: startDate), from: startDate, until: nil, duration: duration)
    }

    /// Earliest slot of `duration` that clears both booked events and the rest time a `kind` event
    /// has to respect. A meal event is put inside a meal window when one is long and free enough,
    /// otherwise it falls back to the earliest slot that clears sleep.
    public func find(bookedList: [BookedTime],
                     restTimes: [BookedRestTime],
                     startDate: Date,
                     duration: TimeInterval,
                     kind: EventKind) -> DateInterval? {
        guard duration > 0 else { return nil }

        var busyTimes = bookedList
        for restTime in restTimes where restTime.kind.blocks(kind) {
            busyTimes.append(restTime)
        }
        let busy = merged(busyTimes, endingAfter: startDate)

        if kind == .meal {
            let mealWindows = restTimes
                .filter { $0.kind == .meal && $0.endTime > startDate }
                .sorted { $0.startTime < $1.startTime }

            for window in mealWindows {
                let windowStart = max(startDate, window.startTime)
                if let slot = firstGap(in: busy, from: windowStart, until: window.endTime, duration: duration) {
                    return slot
                }
            }
        }

        return firstGap(in: busy, from: startDate, until: nil, duration: duration)
    }

    /// Walks merged busy blocks, stopping at the first opening long enough.
    /// Nil when the opening would run past `until`.
    private func firstGap(in busy: [DateInterval], from: Date, until: Date?, duration: TimeInterval) -> DateInterval? {
        var slotStart = from

        for block in busy {
            if block.end <= slotStart { continue }
            if block.start.timeIntervalSince(slotStart) >= duration { break }
            slotStart = block.end
        }

        let slot = DateInterval(start: slotStart, duration: duration)
        if let until = until, slot.end > until { return nil }

        return slot
    }

    /// Booked times as sorted, non overlapping intervals. Empty and already finished ones are dropped.
    private func merged(_ times: [BookedTime], endingAfter: Date) -> [DateInterval] {
        let intervals = times
            .filter { $0.endTime > $0.startTime && $0.endTime > endingAfter }
            .map { DateInterval(start: $0.startTime, end: $0.endTime) }
            .sorted { $0.start < $1.start }

        var result = [DateInterval]()
        for interval in intervals {
            guard let last = result.last, interval.start <= last.end else {
                result.append(interval)
                continue
            }
            if interval.end > last.end {
                result[result.count - 1] = DateInterval(start: last.start, end: interval.end)
            }
        }

        return result
    }
}
