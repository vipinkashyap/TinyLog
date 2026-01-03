//
//  LogFeedIntent.swift
//  TinyLog
//

import AppIntents
import SwiftData

// Combined feed option - type + amount in one selection
struct LogFeedIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Feed"
    static var description = IntentDescription("Log baby's feeding")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "What did baby have?")
    var feed: FeedOptionAppEnum

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$feed)")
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

// Combined enum for natural phrases like "3 oz formula" or "90 ml breast milk"
enum FeedOptionAppEnum: String, AppEnum {
    // Breast milk options - oz
    case bm2oz = "2 oz breast milk"
    case bm3oz = "3 oz breast milk"
    case bm4oz = "4 oz breast milk"
    case bm5oz = "5 oz breast milk"
    case bm6oz = "6 oz breast milk"
    // Formula options - oz
    case f2oz = "2 oz formula"
    case f3oz = "3 oz formula"
    case f4oz = "4 oz formula"
    case f5oz = "5 oz formula"
    case f6oz = "6 oz formula"
    // Breast milk options - ml (5, 10, 15, 20, 30, 60, 90, 120, 150, 180)
    case bm5ml = "5 ml breast milk"
    case bm10ml = "10 ml breast milk"
    case bm15ml = "15 ml breast milk"
    case bm20ml = "20 ml breast milk"
    case bm30ml = "30 ml breast milk"
    case bm60ml = "60 ml breast milk"
    case bm90ml = "90 ml breast milk"
    case bm120ml = "120 ml breast milk"
    case bm150ml = "150 ml breast milk"
    case bm180ml = "180 ml breast milk"
    // Formula options - ml
    case f5ml = "5 ml formula"
    case f10ml = "10 ml formula"
    case f15ml = "15 ml formula"
    case f20ml = "20 ml formula"
    case f30ml = "30 ml formula"
    case f60ml = "60 ml formula"
    case f90ml = "90 ml formula"
    case f120ml = "120 ml formula"
    case f150ml = "150 ml formula"
    case f180ml = "180 ml formula"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Feed"

    static var caseDisplayRepresentations: [FeedOptionAppEnum: DisplayRepresentation] = [
        // oz options
        .bm2oz: "2 oz breast milk",
        .bm3oz: "3 oz breast milk",
        .bm4oz: "4 oz breast milk",
        .bm5oz: "5 oz breast milk",
        .bm6oz: "6 oz breast milk",
        .f2oz: "2 oz formula",
        .f3oz: "3 oz formula",
        .f4oz: "4 oz formula",
        .f5oz: "5 oz formula",
        .f6oz: "6 oz formula",
        // ml options
        .bm5ml: "5 ml breast milk",
        .bm10ml: "10 ml breast milk",
        .bm15ml: "15 ml breast milk",
        .bm20ml: "20 ml breast milk",
        .bm30ml: "30 ml breast milk",
        .bm60ml: "60 ml breast milk",
        .bm90ml: "90 ml breast milk",
        .bm120ml: "120 ml breast milk",
        .bm150ml: "150 ml breast milk",
        .bm180ml: "180 ml breast milk",
        .f5ml: "5 ml formula",
        .f10ml: "10 ml formula",
        .f15ml: "15 ml formula",
        .f20ml: "20 ml formula",
        .f30ml: "30 ml formula",
        .f60ml: "60 ml formula",
        .f90ml: "90 ml formula",
        .f120ml: "120 ml formula",
        .f150ml: "150 ml formula",
        .f180ml: "180 ml formula",
    ]

    var feedType: FeedType {
        switch self {
        case .bm2oz, .bm3oz, .bm4oz, .bm5oz, .bm6oz,
             .bm5ml, .bm10ml, .bm15ml, .bm20ml, .bm30ml,
             .bm60ml, .bm90ml, .bm120ml, .bm150ml, .bm180ml:
            return .breastMilk
        case .f2oz, .f3oz, .f4oz, .f5oz, .f6oz,
             .f5ml, .f10ml, .f15ml, .f20ml, .f30ml,
             .f60ml, .f90ml, .f120ml, .f150ml, .f180ml:
            return .formula
        }
    }

    var amountInMl: Double {
        switch self {
        // oz to ml
        case .bm2oz, .f2oz: return 2 * 29.5735
        case .bm3oz, .f3oz: return 3 * 29.5735
        case .bm4oz, .f4oz: return 4 * 29.5735
        case .bm5oz, .f5oz: return 5 * 29.5735
        case .bm6oz, .f6oz: return 6 * 29.5735
        // ml direct
        case .bm5ml, .f5ml: return 5
        case .bm10ml, .f10ml: return 10
        case .bm15ml, .f15ml: return 15
        case .bm20ml, .f20ml: return 20
        case .bm30ml, .f30ml: return 30
        case .bm60ml, .f60ml: return 60
        case .bm90ml, .f90ml: return 90
        case .bm120ml, .f120ml: return 120
        case .bm150ml, .f150ml: return 150
        case .bm180ml, .f180ml: return 180
        }
    }

    var confirmationMessage: String {
        let typeStr = feedType.displayName.lowercased()
        switch self {
        case .bm2oz, .f2oz: return "2 oz \(typeStr) logged"
        case .bm3oz, .f3oz: return "3 oz \(typeStr) logged"
        case .bm4oz, .f4oz: return "4 oz \(typeStr) logged"
        case .bm5oz, .f5oz: return "5 oz \(typeStr) logged"
        case .bm6oz, .f6oz: return "6 oz \(typeStr) logged"
        case .bm5ml, .f5ml: return "5 ml \(typeStr) logged"
        case .bm10ml, .f10ml: return "10 ml \(typeStr) logged"
        case .bm15ml, .f15ml: return "15 ml \(typeStr) logged"
        case .bm20ml, .f20ml: return "20 ml \(typeStr) logged"
        case .bm30ml, .f30ml: return "30 ml \(typeStr) logged"
        case .bm60ml, .f60ml: return "60 ml \(typeStr) logged"
        case .bm90ml, .f90ml: return "90 ml \(typeStr) logged"
        case .bm120ml, .f120ml: return "120 ml \(typeStr) logged"
        case .bm150ml, .f150ml: return "150 ml \(typeStr) logged"
        case .bm180ml, .f180ml: return "180 ml \(typeStr) logged"
        }
    }
}

enum FeedTypeAppEnum: String, AppEnum {
    case breastMilk
    case formula

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Feed Type"

    static var caseDisplayRepresentations: [FeedTypeAppEnum: DisplayRepresentation] = [
        .breastMilk: "Breast Milk",
        .formula: "Formula"
    ]

    var toModel: FeedType {
        switch self {
        case .breastMilk: return .breastMilk
        case .formula: return .formula
        }
    }
}

