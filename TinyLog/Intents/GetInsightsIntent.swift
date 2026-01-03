//
//  GetInsightsIntent.swift
//  TinyLog
//

import AppIntents
import SwiftData

struct GetInsightsIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Baby Insights"
    static var description = IntentDescription("Get a summary of baby's feeds and diapers")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Time Period", default: .today)
    var period: InsightPeriodAppEnum

    static var parameterSummary: some ParameterSummary {
        Summary("Get \(\.$period) insights")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let calendar = Calendar.current
        let now = Date()
        let cutoff: Date

        switch period {
        case .today:
            cutoff = calendar.startOfDay(for: now)
        case .yesterday:
            cutoff = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: now)!)
        case .lastWeek:
            cutoff = calendar.date(byAdding: .day, value: -7, to: now)!
        }

        // Fetch feeds
        let feedDescriptor = FetchDescriptor<FeedLog>(
            predicate: #Predicate { $0.timestamp >= cutoff }
        )
        let feeds = try context.fetch(feedDescriptor)

        // Fetch diapers
        let diaperDescriptor = FetchDescriptor<DiaperLog>(
            predicate: #Predicate { $0.timestamp >= cutoff }
        )
        let diapers = try context.fetch(diaperDescriptor)

        // Calculate stats
        let totalFeedOz = feeds.reduce(0) { $0 + $1.amountInOz }
        let breastMilkCount = feeds.filter { $0.feedType == .breastMilk }.count
        let formulaCount = feeds.filter { $0.feedType == .formula }.count

        let peeCount = diapers.filter { $0.diaperType == .pee }.count
        let pooCount = diapers.filter { $0.diaperType == .poo }.count
        let mixedCount = diapers.filter { $0.diaperType == .mixed }.count

        // Build response
        var response = ""

        switch period {
        case .today:
            response = "Today: "
        case .yesterday:
            response = "Yesterday: "
        case .lastWeek:
            response = "Last 7 days: "
        }

        // Feeds summary
        if feeds.isEmpty {
            response += "No feeds logged. "
        } else {
            response += "\(feeds.count) feeds totaling \(String(format: "%.1f", totalFeedOz)) ounces"
            if breastMilkCount > 0 && formulaCount > 0 {
                response += " (\(breastMilkCount) breast milk, \(formulaCount) formula)"
            }
            response += ". "
        }

        // Diapers summary
        if diapers.isEmpty {
            response += "No diapers logged."
        } else {
            var diaperParts: [String] = []
            if peeCount > 0 { diaperParts.append("\(peeCount) pee") }
            if pooCount > 0 { diaperParts.append("\(pooCount) poo") }
            if mixedCount > 0 { diaperParts.append("\(mixedCount) mixed") }
            response += "\(diapers.count) diapers: \(diaperParts.joined(separator: ", "))."
        }

        // Last feed time for today
        if period == .today, let lastFeed = feeds.max(by: { $0.timestamp < $1.timestamp }) {
            let interval = now.timeIntervalSince(lastFeed.timestamp)
            let hours = Int(interval) / 3600
            let minutes = (Int(interval) % 3600) / 60

            if hours > 0 {
                response += " Last feed was \(hours) hour\(hours == 1 ? "" : "s") \(minutes) minutes ago."
            } else {
                response += " Last feed was \(minutes) minutes ago."
            }
        }

        return .result(dialog: "\(response)")
    }
}

enum InsightPeriodAppEnum: String, AppEnum {
    case today
    case yesterday
    case lastWeek = "last week"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Time Period"

    static var caseDisplayRepresentations: [InsightPeriodAppEnum: DisplayRepresentation] = [
        .today: "today",
        .yesterday: "yesterday",
        .lastWeek: "last week"
    ]
}
