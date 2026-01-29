//
//  CampaignStagesData.swift
//  DF845b1
//

import Foundation

enum CampaignStagesData {
    static let totalStages = 60
    static let stagesPerChapter = 10
    static let chapters = 6

    static func globalIndex(chapter: Int, stageNumber: Int) -> Int {
        (chapter - 1) * stagesPerChapter + (stageNumber - 1)
    }

    static func chapterAndStage(globalIndex: Int) -> (chapter: Int, stageNumber: Int) {
        let ch = globalIndex / stagesPerChapter + 1
        let st = globalIndex % stagesPerChapter + 1
        return (ch, st)
    }

    static func stage(globalIndex: Int) -> CampaignStage? {
        guard globalIndex >= 0, globalIndex < allStages.count else { return nil }
        return allStages[globalIndex]
    }

    static var allStages: [CampaignStage] {
        [ch1, ch2, ch3, ch4, ch5, ch6].flatMap { $0 }
    }

    private static func drone(_ t: Double, _ lane: Int, _ speed: Double = 1.0) -> SpawnEvent {
        SpawnEvent(timeOffset: t, laneIndex: lane, entityType: .riftDrone, speedMultiplier: speed)
    }
    private static func gate(_ t: Double, _ lane: Int, _ speed: Double = 1.0) -> SpawnEvent {
        SpawnEvent(timeOffset: t, laneIndex: lane, entityType: .barrierGate, speedMultiplier: speed)
    }
    private static func block(_ t: Double, _ lane: Int, _ speed: Double = 1.0) -> SpawnEvent {
        SpawnEvent(timeOffset: t, laneIndex: lane, entityType: .signalBlock, speedMultiplier: speed)
    }

    private static let ch1: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 8)
        var spawns: [SpawnEvent] = []
        for i in 0..<(3 + num) {
            spawns.append(drone(base + Double(i) * 2.5, i % 4, 0.9))
        }
        if num >= 2 {
            for i in 0..<min(2, num - 1) {
                spawns.append(gate(base + 5 + Double(i) * 4, (i + 1) % 4))
            }
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 3, 0), gate(base + 6, 1), gate(base + 9, 2), gate(base + 12, 3),
                drone(base + 4, 0), drone(base + 7, 1), drone(base + 10, 2)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 1,
            duration: 25 + Double(num) * 3,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .destroyDrones, target: 4 + num * 2),
            optionalObjective: num >= 3 ? StageObjective(type: .reachAccuracy, target: 60 + num * 2) : nil,
            rewardEmberShard: isGate ? 4 : 2,
            rewardMintRelay: isGate ? 2 : 1,
            rewardVoidPlate: isGate ? 2 : 1,
            gateStage: isGate
        )
    }

    private static let ch2: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 7)
        var spawns: [SpawnEvent] = []
        for i in 0..<(4 + num * 2) {
            spawns.append(drone(base + Double(i) * 1.8, i % 4, 1.0))
        }
        for i in 0..<(1 + num) {
            spawns.append(gate(base + 4 + Double(i) * 3.5, i % 4, 1.05))
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 2, 0), gate(base + 3, 2), gate(base + 5, 1), gate(base + 6, 3),
                drone(base + 1, 0), drone(base + 2, 2), drone(base + 4, 1), drone(base + 5, 3)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 2,
            duration: 30 + Double(num) * 4,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .clearGatesNoDamage, target: min(2 + num, 8)),
            optionalObjective: StageObjective(type: .destroyDrones, target: 8 + num * 2),
            rewardEmberShard: isGate ? 5 : 3,
            rewardMintRelay: isGate ? 3 : 2,
            rewardVoidPlate: isGate ? 2 : 1,
            gateStage: isGate
        )
    }

    private static let ch3: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 6)
        var spawns: [SpawnEvent] = []
        for i in 0..<(5 + num * 2) {
            spawns.append(drone(base + Double(i) * 1.5, i % 4, 1.1))
        }
        for i in 0..<(2 + num) {
            spawns.append(gate(base + 3 + Double(i) * 3, (i + 1) % 4, 1.1))
        }
        for i in 0..<min(num, 4) {
            spawns.append(block(base + 6 + Double(i) * 2.5, i, 1.0))
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 1, 0), gate(base + 2, 2), gate(base + 3, 1), gate(base + 4, 3),
                drone(base + 1.5, 0), drone(base + 2.5, 2), block(base + 4, 1), block(base + 5, 3)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 3,
            duration: 35 + Double(num) * 4,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .surviveSeconds, target: 30 + num * 4),
            optionalObjective: StageObjective(type: .reachAccuracy, target: 65 + num),
            rewardEmberShard: isGate ? 5 : 3,
            rewardMintRelay: isGate ? 3 : 2,
            rewardVoidPlate: isGate ? 3 : 2,
            gateStage: isGate
        )
    }

    private static let ch4: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 6)
        var spawns: [SpawnEvent] = []
        for i in 0..<(6 + num * 2) {
            spawns.append(drone(base + Double(i) * 1.3, i % 4, 1.15))
        }
        for i in 0..<(3 + num) {
            spawns.append(gate(base + 2.5 + Double(i) * 2.8, i % 4, 1.15))
        }
        for i in 0..<(1 + num) {
            spawns.append(block(base + 5 + Double(i) * 2, (i + 2) % 4, 1.05))
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 1, 0), gate(base + 1.5, 2), gate(base + 2, 1), gate(base + 2.5, 3),
                drone(base + 1.2, 0), drone(base + 1.8, 2), block(base + 3, 1)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 4,
            duration: 40 + Double(num) * 4,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .destroyDrones, target: 12 + num * 2),
            optionalObjective: StageObjective(type: .clearGatesNoDamage, target: min(4 + num, 10)),
            rewardEmberShard: isGate ? 6 : 4,
            rewardMintRelay: isGate ? 4 : 3,
            rewardVoidPlate: isGate ? 3 : 2,
            gateStage: isGate
        )
    }

    private static let ch5: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 5)
        var spawns: [SpawnEvent] = []
        for i in 0..<(7 + num * 2) {
            spawns.append(drone(base + Double(i) * 1.2, i % 4, 1.2))
        }
        for i in 0..<(4 + num) {
            spawns.append(gate(base + 2 + Double(i) * 2.5, (i + 1) % 4, 1.2))
        }
        for i in 0..<(2 + num) {
            spawns.append(block(base + 4 + Double(i) * 1.8, i % 4, 1.1))
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 0.8, 0), gate(base + 1.2, 2), gate(base + 1.6, 1), gate(base + 2, 3),
                drone(base + 1, 0), drone(base + 1.4, 2), block(base + 2.5, 1), block(base + 2.8, 3)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 5,
            duration: 45 + Double(num) * 4,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .reachAccuracy, target: 70 + num),
            optionalObjective: StageObjective(type: .surviveSeconds, target: 50 + num * 2),
            rewardEmberShard: isGate ? 6 : 4,
            rewardMintRelay: isGate ? 4 : 3,
            rewardVoidPlate: isGate ? 4 : 3,
            gateStage: isGate
        )
    }

    private static let ch6: [CampaignStage] = (1...10).map { num in
        let isGate = (num % 5) == 0
        let base = Double((num - 1) * 5)
        var spawns: [SpawnEvent] = []
        for i in 0..<(8 + num * 2) {
            spawns.append(drone(base + Double(i) * 1.0, i % 4, 1.25))
        }
        for i in 0..<(5 + num) {
            spawns.append(gate(base + 1.5 + Double(i) * 2.2, i % 4, 1.25))
        }
        for i in 0..<(3 + num) {
            spawns.append(block(base + 3 + Double(i) * 1.6, (i + 2) % 4, 1.15))
        }
        if isGate {
            spawns.append(contentsOf: [
                gate(base + 0.6, 0), gate(base + 1, 2), gate(base + 1.4, 1), gate(base + 1.8, 3),
                drone(base + 0.8, 0), drone(base + 1.2, 2), drone(base + 1.6, 1), block(base + 2, 3)
            ])
        }
        spawns.sort { $0.timeOffset < $1.timeOffset }
        return CampaignStage(
            stageNumber: num,
            chapter: 6,
            duration: 50 + Double(num) * 4,
            spawnTimeline: spawns,
            mainObjective: StageObjective(type: .clearGatesNoDamage, target: min(5 + num, 12)),
            optionalObjective: StageObjective(type: .destroyDrones, target: 18 + num * 2),
            rewardEmberShard: isGate ? 7 : 5,
            rewardMintRelay: isGate ? 5 : 4,
            rewardVoidPlate: isGate ? 4 : 3,
            gateStage: isGate
        )
    }
}
