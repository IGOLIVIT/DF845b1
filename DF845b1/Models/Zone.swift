//
//  Zone.swift
//  DF845b1
//

import Foundation

enum Zone: String, Codable, CaseIterable {
    case midnightDocks
    case emberRunway
    case mintAurora
    case riftCathedral

    var displayName: String {
        switch self {
        case .midnightDocks: return "Midnight Docks"
        case .emberRunway: return "Ember Runway"
        case .mintAurora: return "Mint Aurora"
        case .riftCathedral: return "Rift Cathedral"
        }
    }

    /// Chapter completion required to unlock (1-based). midnightDocks is default.
    var unlockAfterChapter: Int {
        switch self {
        case .midnightDocks: return 0
        case .emberRunway: return 2
        case .mintAurora: return 4
        case .riftCathedral: return 6
        }
    }

    static func unlocked(chaptersCompleted: Int) -> [Zone] {
        allCases.filter { $0.unlockAfterChapter <= chaptersCompleted }
    }
}
