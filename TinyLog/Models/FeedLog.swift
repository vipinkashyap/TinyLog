//
//  FeedLog.swift
//  TinyLog
//

import Foundation
import SwiftData

@Model
final class FeedLog {
    var timestamp: Date
    var feedType: FeedType
    var amount: Double // in ml (stored internally as ml)
    var notes: String?

    /// Amount in ounces (converted from ml)
    var amountInOz: Double {
        amount / 29.5735
    }

    init(
        timestamp: Date = Date(),
        feedType: FeedType = .breastMilk,
        amount: Double = 0,
        notes: String? = nil
    ) {
        self.timestamp = timestamp
        self.feedType = feedType
        self.amount = amount
        self.notes = notes
    }

    /// Create with ounces, stored as ml
    static func withOunces(
        timestamp: Date = Date(),
        feedType: FeedType = .breastMilk,
        ounces: Double,
        notes: String? = nil
    ) -> FeedLog {
        FeedLog(
            timestamp: timestamp,
            feedType: feedType,
            amount: ounces * 29.5735,
            notes: notes
        )
    }
}

enum FeedType: String, Codable, CaseIterable {
    case breastMilk
    case formula

    var displayName: String {
        switch self {
        case .breastMilk: return "Breast Milk"
        case .formula: return "Formula"
        }
    }

    var shortName: String {
        switch self {
        case .breastMilk: return "BM"
        case .formula: return "F"
        }
    }

    var icon: String {
        switch self {
        case .breastMilk: return "drop.fill"
        case .formula: return "flask.fill"
        }
    }
}
