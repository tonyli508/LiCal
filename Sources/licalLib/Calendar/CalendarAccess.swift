//
//  CalendarAccess.swift
//  lical
//
//  Created by Li Jiantang on 26/07/2026.
//

import Foundation


/// Where a request for calendar access ended up. Each case needs different advice, which is the
/// only reason this is not a Bool.
public enum CalendarAccess {
    case granted
    /// Turned down, or switched off later in System Settings.
    case denied
    /// Blocked by a policy such as MDM or Screen Time, the user may not be able to change it.
    case restricted
    /// macOS 14 and later. Events can be added but not read, so nothing can be checked for clashes.
    case writeOnly
    /// The prompt was never answered, e.g. over ssh or from a background job.
    case noAnswer
}
