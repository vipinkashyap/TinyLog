//
//  FeedHistoryView.swift
//  TinyLog
//

import SwiftUI
import SwiftData

struct FeedHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FeedLog.timestamp, order: .reverse) private var feeds: [FeedLog]
    @State private var selectedFeed: FeedLog?
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if feeds.isEmpty {
                    ContentUnavailableView(
                        "No Feeds Yet",
                        systemImage: "drop",
                        description: Text("Say \"Hey Siri, log a feed in TinyLog\"")
                    )
                } else {
                    List {
                        ForEach(groupedByDate, id: \.0) { date, dayFeeds in
                            Section {
                                ForEach(dayFeeds) { feed in
                                    FeedRowView(feed: feed)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            selectedFeed = feed
                                        }
                                }
                                .onDelete { offsets in
                                    deleteFeeds(dayFeeds: dayFeeds, offsets: offsets)
                                }
                            } header: {
                                HStack {
                                    Text(date, style: .date)
                                    Spacer()
                                    Text(daySummary(dayFeeds))
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Feeds")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $selectedFeed) { feed in
                FeedEditSheet(feed: feed)
            }
            .sheet(isPresented: $showingAddSheet) {
                FeedAddSheet()
            }
        }
    }

    private var groupedByDate: [(Date, [FeedLog])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: feeds) { feed in
            calendar.startOfDay(for: feed.timestamp)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    private func daySummary(_ dayFeeds: [FeedLog]) -> String {
        let totalOz = dayFeeds.reduce(0) { $0 + $1.amountInOz }
        if totalOz > 0 {
            return String(format: "%.1f oz total", totalOz)
        }
        return "\(dayFeeds.count) feeds"
    }

    private func deleteFeeds(dayFeeds: [FeedLog], offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(dayFeeds[index])
        }
    }
}

struct FeedRowView: View {
    let feed: FeedLog

    var body: some View {
        HStack {
            Image(systemName: feed.feedType.icon)
                .foregroundStyle(feed.feedType == .breastMilk ? .pink : .blue)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(feed.feedType.displayName)
                    .font(.headline)

                if feed.amount > 0 {
                    Text(String(format: "%.0f oz (%.0f ml)", feed.amountInOz, feed.amount))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let notes = feed.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(feed.timestamp, style: .time)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Edit Sheet
struct FeedEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var feed: FeedLog
    @State private var selectedType: FeedType
    @State private var amount: Int
    @State private var useML: Bool
    @State private var timestamp: Date
    @State private var notes: String

    init(feed: FeedLog) {
        self.feed = feed
        _selectedType = State(initialValue: feed.feedType)
        // Default to ml if amount is a round ml number, otherwise oz
        let isRoundMl = feed.amount.truncatingRemainder(dividingBy: 5) == 0 && feed.amount > 0
        _useML = State(initialValue: isRoundMl)
        _amount = State(initialValue: Int(isRoundMl ? feed.amount : feed.amountInOz.rounded()))
        _timestamp = State(initialValue: feed.timestamp)
        _notes = State(initialValue: feed.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Feed Type", selection: $selectedType) {
                        ForEach(FeedType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Amount") {
                    Picker("Unit", selection: $useML) {
                        Text("oz").tag(false)
                        Text("ml").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: useML) { oldValue, newValue in
                        // Convert when switching units
                        if newValue {
                            amount = Int((Double(amount) * 29.5735).rounded())
                        } else {
                            amount = Int((Double(amount) / 29.5735).rounded())
                        }
                    }

                    HStack {
                        Text(useML ? "Milliliters" : "Ounces")
                        Spacer()
                        TextField(useML ? "ml" : "oz", value: $amount, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text(useML ? "ml" : "oz")
                            .foregroundStyle(.secondary)
                    }

                    // Quick select buttons
                    if useML {
                        HStack(spacing: 8) {
                            ForEach([30, 60, 90, 120, 150], id: \.self) { ml in
                                Button {
                                    amount = ml
                                } label: {
                                    Text("\(ml)")
                                        .font(.subheadline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(amount == ml ? Color.accentColor : Color(.systemGray5))
                                        .foregroundStyle(amount == ml ? .white : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        HStack(spacing: 12) {
                            ForEach([2, 3, 4, 5, 6], id: \.self) { oz in
                                Button {
                                    amount = oz
                                } label: {
                                    Text("\(oz)")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(amount == oz ? Color.accentColor : Color(.systemGray5))
                                        .foregroundStyle(amount == oz ? .white : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section("Time") {
                    DatePicker("When", selection: $timestamp)
                }

                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        feed.feedType = selectedType
                        feed.amount = useML ? Double(amount) : Double(amount) * 29.5735
                        feed.timestamp = timestamp
                        feed.notes = notes.isEmpty ? nil : notes
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Sheet
struct FeedAddSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedType: FeedType = .formula
    @State private var amount: Int = 4
    @State private var useML: Bool = false
    @State private var timestamp: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Feed Type", selection: $selectedType) {
                        ForEach(FeedType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Amount") {
                    Picker("Unit", selection: $useML) {
                        Text("oz").tag(false)
                        Text("ml").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: useML) { oldValue, newValue in
                        // Convert when switching units
                        if newValue {
                            amount = Int((Double(amount) * 29.5735).rounded())
                        } else {
                            amount = Int((Double(amount) / 29.5735).rounded())
                        }
                    }

                    HStack {
                        Text(useML ? "Milliliters" : "Ounces")
                        Spacer()
                        TextField(useML ? "ml" : "oz", value: $amount, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text(useML ? "ml" : "oz")
                            .foregroundStyle(.secondary)
                    }

                    // Quick select buttons
                    if useML {
                        HStack(spacing: 8) {
                            ForEach([30, 60, 90, 120, 150], id: \.self) { ml in
                                Button {
                                    amount = ml
                                } label: {
                                    Text("\(ml)")
                                        .font(.subheadline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(amount == ml ? Color.accentColor : Color(.systemGray5))
                                        .foregroundStyle(amount == ml ? .white : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        HStack(spacing: 12) {
                            ForEach([2, 3, 4, 5, 6], id: \.self) { oz in
                                Button {
                                    amount = oz
                                } label: {
                                    Text("\(oz)")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(amount == oz ? Color.accentColor : Color(.systemGray5))
                                        .foregroundStyle(amount == oz ? .white : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section("Time") {
                    DatePicker("When", selection: $timestamp)
                }

                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let feed = FeedLog(
                            timestamp: timestamp,
                            feedType: selectedType,
                            amount: useML ? Double(amount) : Double(amount) * 29.5735,
                            notes: notes.isEmpty ? nil : notes
                        )
                        modelContext.insert(feed)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    FeedHistoryView()
        .modelContainer(for: FeedLog.self, inMemory: true)
}
