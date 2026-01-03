//
//  SleepLog.swift
//  TinyLog
//

import Foundation
import SwiftData

@Model
final class SleepLog {
    var startTime: Date
    var endTime: Date?
    var notes: String?

    var isActive: Bool {
        endTime == nil
    }

    var duration: TimeInterval? {
        guard let endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }

    var formattedDuration: String {
        guard let duration else { return "In progress" }
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    init(
        startTime: Date = Date(),
        endTime: Date? = nil,
        notes: String? = nil
    ) {
        self.startTime = startTime
        self.endTime = endTime
        self.notes = notes
    }
}
