//
//  ArtifactType.swift
//  DF845b1
//

import Foundation

enum ArtifactType: String, Codable, CaseIterable {
    case emberShard
    case mintRelay
    case voidPlate
    case pulseLens

    var displayName: String {
        switch self {
        case .emberShard: return "Ember Shard"
        case .mintRelay: return "Mint Relay"
        case .voidPlate: return "Void Plate"
        case .pulseLens: return "Pulse Lens"
        }
    }
}
