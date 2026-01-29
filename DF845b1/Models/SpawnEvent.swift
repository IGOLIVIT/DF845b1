//
//  SpawnEvent.swift
//  DF845b1
//

import Foundation

struct SpawnEvent: Codable, Equatable {
    var timeOffset: Double
    var laneIndex: Int
    var entityType: EntityType
    var speedMultiplier: Double
}
