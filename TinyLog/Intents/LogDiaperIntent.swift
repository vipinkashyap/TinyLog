//
//  LogDiaperIntent.swift
//  TinyLog
//

import AppIntents
import SwiftData

struct LogDiaperIntent: AppIntent {
    static var title: LocalizedStringResource = "Log a Diaper"
    static var description = IntentDescription("Log a diaper change for your baby")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Type", default: .pee)
    var diaperType: DiaperTypeAppEnum

    static var parameterSummary: some ParameterSummary {
        Summary("Log a \(\.$diaperType) diaper")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: FeedLog.self, DiaperLog.self, SleepLog.self)
        let context = container.mainContext

        let diaper = DiaperLog(diaperType: diaperType.toModel)
        context.insert(diaper)
        try context.save()

        return .result(dialog: "Logged \(diaperType.toModel.displayName.lowercased()) diaper")
    }
}

enum DiaperTypeAppEnum: String, AppEnum {
    case pee
    case poo
    case mixed

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Diaper Type"

    static var caseDisplayRepresentations: [DiaperTypeAppEnum: DisplayRepresentation] = [
        .pee: "Pee",
        .poo: "Poo",
        .mixed: "Mixed"
    ]

    var toModel: DiaperType {
        switch self {
        case .pee: return .pee
        case .poo: return .poo
        case .mixed: return .mixed
        }
    }
}
