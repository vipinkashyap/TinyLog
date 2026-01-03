//
//  TinyLogShortcuts.swift
//  TinyLog
//

import AppIntents

struct TinyLogShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        // === FEEDING ===

        // Direct feed logging - "Log 4 oz formula in TinyLog"
        AppShortcut(
            intent: LogFeedIntent(),
            phrases: [
                "Log \(\.$feed) in \(.applicationName)",
                "Baby had \(\.$feed) in \(.applicationName)",
                "Fed baby \(\.$feed) in \(.applicationName)"
            ],
            shortTitle: "Log Feed",
            systemImageName: "drop.fill"
        )

        // Conversational feed - "Baby just ate in TinyLog" (prompts for details)
        AppShortcut(
            intent: QuickFeedIntent(),
            phrases: [
                "Baby just ate in \(.applicationName)",
                "Log a feed in \(.applicationName)",
                "Baby finished eating in \(.applicationName)",
                "Log feeding in \(.applicationName)"
            ],
            shortTitle: "Quick Feed",
            systemImageName: "drop"
        )

        // Last feed check - "When did baby last eat in TinyLog"
        AppShortcut(
            intent: LastFeedIntent(),
            phrases: [
                "When did baby last eat in \(.applicationName)",
                "When was last feed in \(.applicationName)",
                "How long since baby ate in \(.applicationName)",
                "Last feeding in \(.applicationName)"
            ],
            shortTitle: "Last Feed",
            systemImageName: "clock"
        )

        // === DIAPERS ===

        // Direct diaper logging - "Log poo in TinyLog"
        AppShortcut(
            intent: LogDiaperIntent(),
            phrases: [
                "Log \(\.$diaperType) in \(.applicationName)",
                "Baby had \(\.$diaperType) in \(.applicationName)",
                "Log \(\.$diaperType) diaper in \(.applicationName)"
            ],
            shortTitle: "Log Diaper",
            systemImageName: "heart.circle.fill"
        )

        // Conversational diaper - "Diaper change in TinyLog" (prompts for type)
        AppShortcut(
            intent: QuickDiaperIntent(),
            phrases: [
                "Diaper change in \(.applicationName)",
                "Changed diaper in \(.applicationName)",
                "Log diaper in \(.applicationName)",
                "Baby needs changing in \(.applicationName)"
            ],
            shortTitle: "Quick Diaper",
            systemImageName: "heart.circle"
        )

        // Last diaper check - "When was last diaper in TinyLog"
        AppShortcut(
            intent: LastDiaperIntent(),
            phrases: [
                "When was last diaper in \(.applicationName)",
                "How long since diaper change in \(.applicationName)",
                "Last diaper change in \(.applicationName)"
            ],
            shortTitle: "Last Diaper",
            systemImageName: "clock.fill"
        )

        // === SLEEP ===

        // Start sleep
        AppShortcut(
            intent: StartSleepIntent(),
            phrases: [
                "Start sleep in \(.applicationName)",
                "Baby sleeping in \(.applicationName)",
                "Baby fell asleep in \(.applicationName)",
                "Nap time in \(.applicationName)",
                "Baby down in \(.applicationName)"
            ],
            shortTitle: "Start Sleep",
            systemImageName: "moon.fill"
        )

        // End sleep
        AppShortcut(
            intent: EndSleepIntent(),
            phrases: [
                "End sleep in \(.applicationName)",
                "Baby awake in \(.applicationName)",
                "Baby woke up in \(.applicationName)",
                "Nap over in \(.applicationName)",
                "Baby up in \(.applicationName)"
            ],
            shortTitle: "End Sleep",
            systemImageName: "sun.max.fill"
        )

        // === INSIGHTS ===

        // Summary/insights
        AppShortcut(
            intent: GetInsightsIntent(),
            phrases: [
                "How's baby doing in \(.applicationName)",
                "Baby summary in \(.applicationName)",
                "Get \(\.$period) insights in \(.applicationName)",
                "What did baby have \(\.$period) in \(.applicationName)",
                "Baby stats in \(.applicationName)"
            ],
            shortTitle: "Baby Insights",
            systemImageName: "chart.line.uptrend.xyaxis"
        )
    }
}
