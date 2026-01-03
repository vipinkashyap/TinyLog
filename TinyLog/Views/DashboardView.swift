//
//  DashboardView.swift
//  TinyLog
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \FeedLog.timestamp, order: .reverse) private var allFeeds: [FeedLog]
    @Query(sort: \DiaperLog.timestamp, order: .reverse) private var allDiapers: [DiaperLog]
    @Query(sort: \SleepLog.startTime, order: .reverse) private var allSleeps: [SleepLog]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Today's summary
                    TodaySummaryCard(
                        feeds: todayFeeds,
                        diapers: todayDiapers,
                        sleeps: todaySleeps
                    )

                    // Last events
                    LastEventsCard(
                        lastFeed: allFeeds.first,
                        lastDiaper: allDiapers.first,
                        lastSleep: allSleeps.first { !$0.isActive }
                    )

                    // Weekly averages
                    WeeklyStatsCard(
                        feeds: last7DaysFeeds,
                        diapers: last7DaysDiapers
                    )

                    // Monthly averages
                    MonthlyStatsCard(
                        feeds: last30DaysFeeds,
                        diapers: last30DaysDiapers
                    )
                }
                .padding()
            }
            .navigationTitle("Dashboard")
        }
    }

    private var todayFeeds: [FeedLog] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        return allFeeds.filter { $0.timestamp >= startOfDay }
    }

    private var todayDiapers: [DiaperLog] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        return allDiapers.filter { $0.timestamp >= startOfDay }
    }

    private var todaySleeps: [SleepLog] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        return allSleeps.filter { $0.startTime >= startOfDay }
    }

    private var last7DaysFeeds: [FeedLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return allFeeds.filter { $0.timestamp >= cutoff }
    }

    private var last7DaysDiapers: [DiaperLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return allDiapers.filter { $0.timestamp >= cutoff }
    }

    private var last30DaysFeeds: [FeedLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
        return allFeeds.filter { $0.timestamp >= cutoff }
    }

    private var last30DaysDiapers: [DiaperLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
        return allDiapers.filter { $0.timestamp >= cutoff }
    }
}

struct TodaySummaryCard: View {
    let feeds: [FeedLog]
    let diapers: [DiaperLog]
    let sleeps: [SleepLog]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today")
                .font(.headline)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                StatBox(
                    icon: "drop.fill",
                    color: .blue,
                    value: "\(feeds.count)",
                    label: "Feeds",
                    detail: totalFeedAmount
                )

                StatBox(
                    icon: "heart.circle.fill",
                    color: .orange,
                    value: "\(diapers.count)",
                    label: "Diapers",
                    detail: diaperBreakdown
                )

                StatBox(
                    icon: "moon.fill",
                    color: .indigo,
                    value: "\(sleeps.count)",
                    label: "Sleeps",
                    detail: totalSleepTime
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
    }

    private var totalFeedAmount: String {
        let totalMl = feeds.reduce(0) { $0 + $1.amount }
        let totalOz = totalMl / 29.5735
        if totalOz > 0 {
            return String(format: "%.1f oz", totalOz)
        }
        return ""
    }

    private var diaperBreakdown: String {
        let pee = diapers.filter { $0.diaperType == .pee }.count
        let poo = diapers.filter { $0.diaperType == .poo }.count
        let mixed = diapers.filter { $0.diaperType == .mixed }.count
        var parts: [String] = []
        if pee > 0 { parts.append("\(pee)💧") }
        if poo > 0 { parts.append("\(poo)💩") }
        if mixed > 0 { parts.append("\(mixed)🔄") }
        return parts.joined(separator: " ")
    }

    private var totalSleepTime: String {
        let totalSeconds = sleeps.compactMap { $0.duration }.reduce(0, +)
        if totalSeconds > 0 {
            let hours = Int(totalSeconds) / 3600
            let minutes = (Int(totalSeconds) % 3600) / 60
            if hours > 0 {
                return "\(hours)h \(minutes)m"
            }
            return "\(minutes)m"
        }
        return ""
    }
}

struct StatBox: View {
    let icon: String
    let color: Color
    let value: String
    let label: String
    let detail: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title)
                .fontWeight(.bold)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            if !detail.isEmpty {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct LastEventsCard: View {
    let lastFeed: FeedLog?
    let lastDiaper: DiaperLog?
    let lastSleep: SleepLog?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last Events")
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                if let feed = lastFeed {
                    LastEventRow(
                        icon: feed.feedType.icon,
                        color: .blue,
                        title: feed.feedType.displayName,
                        detail: feed.amount > 0 ? String(format: "%.1f oz", feed.amountInOz) : nil,
                        time: feed.timestamp
                    )
                }

                if let diaper = lastDiaper {
                    LastEventRow(
                        icon: diaper.diaperType.icon,
                        color: .orange,
                        title: "\(diaper.diaperType.displayName) diaper",
                        detail: nil,
                        time: diaper.timestamp
                    )
                }

                if let sleep = lastSleep {
                    LastEventRow(
                        icon: "moon.fill",
                        color: .indigo,
                        title: "Sleep",
                        detail: sleep.formattedDuration,
                        time: sleep.startTime
                    )
                }

                if lastFeed == nil && lastDiaper == nil && lastSleep == nil {
                    Text("No events yet")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
    }
}

struct LastEventRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String?
    let time: Date

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(title)

            if let detail = detail {
                Text("(\(detail))")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(timeAgo)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var timeAgo: String {
        let interval = Date().timeIntervalSince(time)
        let minutes = Int(interval) / 60
        let hours = minutes / 60

        if minutes < 1 {
            return "Just now"
        } else if minutes < 60 {
            return "\(minutes)m ago"
        } else if hours < 24 {
            return "\(hours)h ago"
        } else {
            let days = hours / 24
            return "\(days)d ago"
        }
    }
}

struct WeeklyStatsCard: View {
    let feeds: [FeedLog]
    let diapers: [DiaperLog]

    private var daysWithData: Int {
        let calendar = Calendar.current
        let feedDays = Set(feeds.map { calendar.startOfDay(for: $0.timestamp) })
        let diaperDays = Set(diapers.map { calendar.startOfDay(for: $0.timestamp) })
        return max(feedDays.union(diaperDays).count, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Last 7 Days")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Daily Avg")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack(spacing: 0) {
                // Feeds stats
                VStack(alignment: .leading, spacing: 8) {
                    Label("Feeds", systemImage: "drop.fill")
                        .font(.subheadline)
                        .foregroundStyle(.blue)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", Double(feeds.count) / Double(daysWithData)))
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("/day")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(String(format: "%.1f oz/day", totalFeedOz / Double(daysWithData)))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Total: \(feeds.count) feeds")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .padding(.horizontal, 8)

                // Diapers stats
                VStack(alignment: .leading, spacing: 8) {
                    Label("Diapers", systemImage: "heart.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.orange)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", Double(diapers.count) / Double(daysWithData)))
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("/day")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text("\(peeCount)💧 \(pooCount)💩 \(mixedCount)🔄")
                        .font(.caption)

                    Text("Total: \(diapers.count) changes")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
    }

    private var totalFeedOz: Double {
        feeds.reduce(0) { $0 + $1.amountInOz }
    }

    private var peeCount: Int {
        diapers.filter { $0.diaperType == .pee }.count
    }

    private var pooCount: Int {
        diapers.filter { $0.diaperType == .poo }.count
    }

    private var mixedCount: Int {
        diapers.filter { $0.diaperType == .mixed }.count
    }
}

struct MonthlyStatsCard: View {
    let feeds: [FeedLog]
    let diapers: [DiaperLog]

    private var daysWithData: Int {
        let calendar = Calendar.current
        let feedDays = Set(feeds.map { calendar.startOfDay(for: $0.timestamp) })
        let diaperDays = Set(diapers.map { calendar.startOfDay(for: $0.timestamp) })
        return max(feedDays.union(diaperDays).count, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Last 30 Days")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(daysWithData) days tracked")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            // Summary row
            HStack(spacing: 16) {
                SummaryStatView(
                    value: String(format: "%.1f", Double(feeds.count) / Double(daysWithData)),
                    unit: "feeds/day",
                    icon: "drop.fill",
                    color: .blue
                )

                SummaryStatView(
                    value: String(format: "%.1f", totalFeedOz / Double(daysWithData)),
                    unit: "oz/day",
                    icon: "flask.fill",
                    color: .pink
                )

                SummaryStatView(
                    value: String(format: "%.1f", Double(diapers.count) / Double(daysWithData)),
                    unit: "diapers/day",
                    icon: "heart.circle.fill",
                    color: .orange
                )
            }

            Divider()

            // Breakdown
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Feed breakdown")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(breastMilkCount) breast milk, \(formulaCount) formula")
                        .font(.caption)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Diaper breakdown")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(peeCount) pee, \(pooCount) poo, \(mixedCount) mixed")
                        .font(.caption)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
    }

    private var totalFeedOz: Double {
        feeds.reduce(0) { $0 + $1.amountInOz }
    }

    private var breastMilkCount: Int {
        feeds.filter { $0.feedType == .breastMilk }.count
    }

    private var formulaCount: Int {
        feeds.filter { $0.feedType == .formula }.count
    }

    private var peeCount: Int {
        diapers.filter { $0.diaperType == .pee }.count
    }

    private var pooCount: Int {
        diapers.filter { $0.diaperType == .poo }.count
    }

    private var mixedCount: Int {
        diapers.filter { $0.diaperType == .mixed }.count
    }
}

struct SummaryStatView: View {
    let value: String
    let unit: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)

            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [FeedLog.self, DiaperLog.self, SleepLog.self], inMemory: true)
}
