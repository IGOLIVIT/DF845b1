//
//  CampaignStage.swift
//  DF845b1
//

import Foundation

struct CampaignStage: Codable, Identifiable {
    var id: String { "\(chapter)-\(stageNumber)" }
    var stageNumber: Int
    var chapter: Int
    var duration: Double
    var spawnTimeline: [SpawnEvent]
    var mainObjective: StageObjective
    var optionalObjective: StageObjective?
    var rewardEmberShard: Int
    var rewardMintRelay: Int
    var rewardVoidPlate: Int
    var gateStage: Bool
}
