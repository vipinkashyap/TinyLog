//
//  ContentView.swift
//  TinyLog
//
//  Created by Vipin Kumar Kashyap on 1/2/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "chart.bar.fill")
                }

            FeedHistoryView()
                .tabItem {
                    Label("Feeds", systemImage: "drop.fill")
                }

            DiaperHistoryView()
                .tabItem {
                    Label("Diapers", systemImage: "heart.circle.fill")
                }

            SleepHistoryView()
                .tabItem {
                    Label("Sleep", systemImage: "moon.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [FeedLog.self, DiaperLog.self, SleepLog.self], inMemory: true)
}
