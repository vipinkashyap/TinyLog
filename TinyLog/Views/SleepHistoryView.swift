//
//  SleepHistoryView.swift
//  TinyLog
//

import SwiftUI
import SwiftData

struct SleepHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SleepLog.startTime, order: .reverse) private var sleeps: [SleepLog]

    var body: some View {
        NavigationStack {
            Group {
                if sleeps.isEmpty {
                    ContentUnavailableView(
                        "No Sleep Yet",
                        systemImage: "moon.zzz",
                        description: Text("Say \"Hey Siri, start sleep in TinyLog\"")
                    )
                } else {
                    List {
                        // Active session at top
                        if let active = activeSleep {
                            Section("Active") {
                                ActiveSleepRowView(sleep: active) {
                                    endSleep(active)
                                }
                            }
                        }

                        // Past sessions grouped by date
                        ForEach(groupedByDate, id: \.0) { date, daySleeps in
                            Section(header: Text(date, style: .date)) {
                                ForEach(daySleeps) { sleep in
                                    SleepRowView(sleep: sleep)
                                }
                                .onDelete { offsets in
                                    deleteSleeps(daySleeps: daySleeps, offsets: offsets)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Sleep")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        toggleSleep()
                    } label: {
                        Image(systemName: activeSleep == nil ? "moon.fill" : "sun.max.fill")
                    }
                }
            }
        }
    }

    private var activeSleep: SleepLog? {
        sleeps.first { $0.isActive }
    }

    private var completedSleeps: [SleepLog] {
        sleeps.filter { !$0.isActive }
    }

    private var groupedByDate: [(Date, [SleepLog])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: completedSleeps) { sleep in
            calendar.startOfDay(for: sleep.startTime)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    private func toggleSleep() {
        if let active = activeSleep {
            endSleep(active)
        } else {
            startSleep()
        }
    }

    private func startSleep() {
        let sleep = SleepLog()
        modelContext.insert(sleep)
    }

    private func endSleep(_ sleep: SleepLog) {
        sleep.endTime = Date()
    }

    private func deleteSleeps(daySleeps: [SleepLog], offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(daySleeps[index])
        }
    }
}

struct ActiveSleepRowView: View {
    let sleep: SleepLog
    let onEnd: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "moon.zzz.fill")
                .foregroundStyle(.indigo)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text("Sleeping...")
                    .font(.headline)

                Text("Started \(sleep.startTime, style: .time)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Wake", action: onEnd)
                .buttonStyle(.borderedProminent)
                .tint(.orange)
        }
        .padding(.vertical, 4)
    }
}

struct SleepRowView: View {
    let sleep: SleepLog

    var body: some View {
        HStack {
            Image(systemName: "moon.fill")
                .foregroundStyle(.indigo)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(sleep.formattedDuration)
                    .font(.headline)

                if let endTime = sleep.endTime {
                    Text("\(sleep.startTime, style: .time) – \(endTime, style: .time)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SleepHistoryView()
        .modelContainer(for: SleepLog.self, inMemory: true)
}
