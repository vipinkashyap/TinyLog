//
//  LogSleepIntent.swift
//  TinyLog
//

import AppIntents
import SwiftData

struct StartSleepIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Sleep"
    static var description = IntentDescription("Start tracking sleep for your baby")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        // Check for active sleep session
        let descriptor = FetchDescriptor<SleepLog>(
            predicate: #Predicate { $0.endTime == nil }
        )
        let activeSessions = try context.fetch(descriptor)

        if !activeSessions.isEmpty {
            return .result(dialog: "There's already an active sleep session. Say 'end sleep' to finish it first.")
        }

        let sleep = SleepLog()
        context.insert(sleep)
        try context.save()

        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let timeString = formatter.string(from: sleep.startTime)

        return .result(dialog: "Started sleep tracking at \(timeString)")
    }
}

struct EndSleepIntent: AppIntent {
    static var title: LocalizedStringResource = "End Sleep"
    static var description = IntentDescription("End sleep tracking for your baby")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let descriptor = FetchDescriptor<SleepLog>(
            predicate: #Predicate { $0.endTime == nil },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        let activeSessions = try context.fetch(descriptor)

        guard let activeSession = activeSessions.first else {
            return .result(dialog: "No active sleep session found. Say 'start sleep' to begin tracking.")
        }

        activeSession.endTime = Date()
        try context.save()

        return .result(dialog: "Sleep ended. Duration: \(activeSession.formattedDuration)")
    }
}
