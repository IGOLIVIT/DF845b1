//
//  StageObjective.swift
//  DF845b1
//

import Foundation

struct StageObjective: Codable, Equatable {
    var type: ObjectiveType
    var target: Int

    enum ObjectiveType: String, Codable {
        case destroyDrones
        case clearGatesNoDamage
        case reachAccuracy
        case surviveSeconds
    }

    var displayText: String {
        switch type {
        case .destroyDrones: return "Destroy \(target) Rift Drones"
        case .clearGatesNoDamage: return "Clear \(target) Gates without damage"
        case .reachAccuracy: return "Reach \(target)% accuracy"
        case .surviveSeconds: return "Survive \(target) seconds"
        }
    }
}
