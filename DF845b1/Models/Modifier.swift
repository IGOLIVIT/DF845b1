//
//  Modifier.swift
//  DF845b1
//

import Foundation

enum GameModifier: String, Codable, CaseIterable {
    case lowVisibility
    case narrowLanes
    case doubleGates
    case silentPulse

    var displayName: String {
        switch self {
        case .lowVisibility: return "Low Visibility"
        case .narrowLanes: return "Narrow Lanes"
        case .doubleGates: return "Double Gates"
        case .silentPulse: return "Silent Pulse"
        }
    }

    var shortDescription: String {
        switch self {
        case .lowVisibility: return "Darker background, strong contrast UI"
        case .narrowLanes: return "Slightly smaller lane width"
        case .doubleGates: return "More barriers, higher artifact reward"
        case .silentPulse: return "Manual fire only, more score"
        }
    }
}
