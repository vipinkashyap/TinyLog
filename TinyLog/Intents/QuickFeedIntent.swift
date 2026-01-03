//
//  QuickFeedIntent.swift
//  TinyLog
//
//  Conversational intent for "baby just ate" style phrases
//  Prompts user step by step for details
//

import AppIntents
import SwiftData

struct QuickFeedIntent: AppIntent {
    static var title: LocalizedStringResource = "Quick Log Feed"
    static var description = IntentDescription("Conversationally log a feeding")
    static var openAppWhenRun: Bool = false

    @Parameter(
        title: "What did baby have?",
        requestValueDialog: "What did baby have? Formula or breast milk?"
    )
    var feed: FeedOptionAppEnum

    static var parameterSummary: some ParameterSummary {
        Summary("Log feeding")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let feedLog = FeedLog(feedType: feed.feedType, amount: feed.amountInMl)
        context.insert(feedLog)
        try context.save()

        return .result(dialog: "Got it! \(feed.confirmationMessage)")
    }
}

// Intent for "diaper change" conversational flow
struct QuickDiaperIntent: AppIntent {
    static var title: LocalizedStringResource = "Quick Log Diaper"
    static var description = IntentDescription("Conversationally log a diaper change")
    static var openAppWhenRun: Bool = false

    @Parameter(
        title: "What type?",
        requestValueDialog: "Was it pee, poo, or mixed?"
    )
    var diaperType: DiaperTypeAppEnum

    static var parameterSummary: some ParameterSummary {
        Summary("Log diaper change")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let diaper = DiaperLog(diaperType: diaperType.toModel)
        context.insert(diaper)
        try context.save()

        return .result(dialog: "Logged \(diaperType.toModel.displayName.lowercased()) diaper!")
    }
}

// Intent for last feed info
struct LastFeedIntent: AppIntent {
    static var title: LocalizedStringResource = "When Was Last Feed"
    static var description = IntentDescription("Check when baby last ate")
    static var openAppWhenRun: Bool = false

    static var parameterSummary: some ParameterSummary {
        Summary("When did baby last eat?")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let descriptor = FetchDescriptor<FeedLog>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let feeds = try context.fetch(descriptor)

        guard let lastFeed = feeds.first else {
            return .result(dialog: "No feeds logged yet.")
        }

        let now = Date()
        let interval = now.timeIntervalSince(lastFeed.timestamp)
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        let timeAgo: String
        if hours > 0 {
            timeAgo = "\(hours) hour\(hours == 1 ? "" : "s") and \(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else {
            timeAgo = "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        }

        let amountStr = String(format: "%.0f oz", lastFeed.amountInOz)
        return .result(dialog: "Baby had \(amountStr) of \(lastFeed.feedType.displayName.lowercased()) \(timeAgo).")
    }
}

// Intent for last diaper info
struct LastDiaperIntent: AppIntent {
    static var title: LocalizedStringResource = "When Was Last Diaper"
    static var description = IntentDescription("Check when baby last had a diaper change")
    static var openAppWhenRun: Bool = false

    static var parameterSummary: some ParameterSummary {
        Summary("When was last diaper change?")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let descriptor = FetchDescriptor<DiaperLog>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let diapers = try context.fetch(descriptor)

        guard let lastDiaper = diapers.first else {
            return .result(dialog: "No diapers logged yet.")
        }

        let now = Date()
        let interval = now.timeIntervalSince(lastDiaper.timestamp)
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        let timeAgo: String
        if hours > 0 {
            timeAgo = "\(hours) hour\(hours == 1 ? "" : "s") and \(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else {
            timeAgo = "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        }

        return .result(dialog: "Last diaper was \(lastDiaper.diaperType.displayName.lowercased()) \(timeAgo).")
    }
}
