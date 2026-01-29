//
//  Difficulty.swift
//  DF845b1
//

import Foundation

enum Difficulty: String, Codable, CaseIterable {
    case easy
    case standard
    case expert

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .standard: return "Standard"
        case .expert: return "Expert"
        }
    }

    var integritySegments: Int {
        switch self {
        case .easy: return 5
        case .standard: return 4
        case .expert: return 3
        }
    }

    var speedMultiplier: Double {
        switch self {
        case .easy: return 0.75
        case .standard: return 1.0
        case .expert: return 1.35
        }
    }

    var rewardMultiplier: Double {
        switch self {
        case .easy: return 0.8
        case .standard: return 1.0
        case .expert: return 1.5
        }
    }
}
