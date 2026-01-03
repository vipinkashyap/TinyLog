//
//  DiaperLog.swift
//  TinyLog
//

import Foundation
import SwiftData

@Model
final class DiaperLog {
    var timestamp: Date
    var diaperType: DiaperType
    var notes: String?

    init(
        timestamp: Date = Date(),
        diaperType: DiaperType = .pee,
        notes: String? = nil
    ) {
        self.timestamp = timestamp
        self.diaperType = diaperType
        self.notes = notes
    }
}

enum DiaperType: String, Codable, CaseIterable {
    case pee
    case poo
    case mixed

    var displayName: String {
        switch self {
        case .pee: return "Pee"
        case .poo: return "Poo"
        case .mixed: return "Mixed"
        }
    }

    var icon: String {
        switch self {
        case .pee: return "drop.fill"
        case .poo: return "leaf.fill"
        case .mixed: return "sparkles"
        }
    }

    var color: String {
        switch self {
        case .pee: return "yellow"
        case .poo: return "brown"
        case .mixed: return "orange"
        }
    }
}
