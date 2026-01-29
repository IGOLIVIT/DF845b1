//
//  Module.swift
//  DF845b1
//

import Foundation

enum Module: String, Codable, CaseIterable {
    case phaseBlink
    case pulseSplit
    case magnetSweep
    case shieldLattice
    case overclock
    case anchorStabilizer

    var displayName: String {
        switch self {
        case .phaseBlink: return "Phase Blink"
        case .pulseSplit: return "Pulse Split"
        case .magnetSweep: return "Magnet Sweep"
        case .shieldLattice: return "Shield Lattice"
        case .overclock: return "Overclock"
        case .anchorStabilizer: return "Anchor Stabilizer"
        }
    }

    var shortDescription: String {
        switch self {
        case .phaseBlink: return "Brief invulnerability after lane switch"
        case .pulseSplit: return "Shots occasionally split into two"
        case .magnetSweep: return "Pulls nearby artifacts at stage end"
        case .shieldLattice: return "+1 Integrity segment"
        case .overclock: return "Faster fire rate, slightly lower score multiplier"
        case .anchorStabilizer: return "Reduces speed spikes in expert patterns"
        }
    }

    /// Artifact cost to unlock tier (cumulative per tier)
    static func artifactCost(forTier tier: Int) -> Int {
        switch tier {
        case 1: return 5
        case 2: return 15
        case 3: return 30
        default: return 0
        }
    }
}
