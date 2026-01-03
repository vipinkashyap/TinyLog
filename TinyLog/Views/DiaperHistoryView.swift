//
//  DiaperHistoryView.swift
//  TinyLog
//

import SwiftUI
import SwiftData

struct DiaperHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DiaperLog.timestamp, order: .reverse) private var diapers: [DiaperLog]
    @State private var selectedDiaper: DiaperLog?
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if diapers.isEmpty {
                    ContentUnavailableView(
                        "No Diapers Yet",
                        systemImage: "heart.circle",
                        description: Text("Say \"Hey Siri, log a diaper in TinyLog\"")
                    )
                } else {
                    List {
                        ForEach(groupedByDate, id: \.0) { date, dayDiapers in
                            Section(header: Text(date, style: .date)) {
                                ForEach(dayDiapers) { diaper in
                                    DiaperRowView(diaper: diaper)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            selectedDiaper = diaper
                                        }
                                }
                                .onDelete { offsets in
                                    deleteDiapers(dayDiapers: dayDiapers, offsets: offsets)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Diapers")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $selectedDiaper) { diaper in
                DiaperEditSheet(diaper: diaper)
            }
            .sheet(isPresented: $showingAddSheet) {
                DiaperAddSheet()
            }
        }
    }

    private var groupedByDate: [(Date, [DiaperLog])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: diapers) { diaper in
            calendar.startOfDay(for: diaper.timestamp)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    private func deleteDiapers(dayDiapers: [DiaperLog], offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(dayDiapers[index])
        }
    }
}

struct DiaperRowView: View {
    let diaper: DiaperLog

    var body: some View {
        HStack {
            Image(systemName: diaper.diaperType.icon)
                .foregroundStyle(iconColor)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(diaper.diaperType.displayName)
                    .font(.headline)

                if let notes = diaper.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(diaper.timestamp, style: .time)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var iconColor: Color {
        switch diaper.diaperType {
        case .pee: return .yellow
        case .poo: return .brown
        case .mixed: return .orange
        }
    }
}

// MARK: - Edit Sheet
struct DiaperEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var diaper: DiaperLog
    @State private var selectedType: DiaperType
    @State private var timestamp: Date
    @State private var notes: String

    init(diaper: DiaperLog) {
        self.diaper = diaper
        _selectedType = State(initialValue: diaper.diaperType)
        _timestamp = State(initialValue: diaper.timestamp)
        _notes = State(initialValue: diaper.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Diaper Type", selection: $selectedType) {
                        ForEach(DiaperType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Time") {
                    DatePicker("When", selection: $timestamp)
                }

                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Diaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        diaper.diaperType = selectedType
                        diaper.timestamp = timestamp
                        diaper.notes = notes.isEmpty ? nil : notes
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Sheet
struct DiaperAddSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedType: DiaperType = .pee
    @State private var timestamp: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Diaper Type", selection: $selectedType) {
                        ForEach(DiaperType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Time") {
                    DatePicker("When", selection: $timestamp)
                }

                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Diaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let diaper = DiaperLog(
                            timestamp: timestamp,
                            diaperType: selectedType,
                            notes: notes.isEmpty ? nil : notes
                        )
                        modelContext.insert(diaper)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    DiaperHistoryView()
        .modelContainer(for: DiaperLog.self, inMemory: true)
}
