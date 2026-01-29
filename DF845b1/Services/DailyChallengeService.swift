//
//  DailyChallengeService.swift
//  DF845b1
//

import Foundation

struct DailyChallengeTemplate: Identifiable {
    let id: Int
    let title: String
    let description: String
    let type: ChallengeType

    enum ChallengeType {
        case completeStagesNoDamage(Int)
        case finishStageAccuracy(Int)
        case surviveEndlessTwoLanes(Int)
    }
}

enum DailyChallengeService {
    static func todayChallenge() -> DailyChallengeTemplate {
        let seed = Calendar.current.component(.day, from: Date())
            + Calendar.current.component(.month, from: Date()) * 100
            + Calendar.current.component(.year, from: Date()) * 10000
        let index = abs(seed) % templates.count
        return templates[index]
    }

    private static let templates: [DailyChallengeTemplate] = [
        DailyChallengeTemplate(id: 0, title: "No Damage Run", description: "Complete 3 stages without taking Integrity damage.", type: .completeStagesNoDamage(3)),
        DailyChallengeTemplate(id: 1, title: "Precision", description: "Finish a stage with 80%+ accuracy.", type: .finishStageAccuracy(80)),
        DailyChallengeTemplate(id: 2, title: "Two Lanes Only", description: "Survive 120 seconds in Endless using only 2 lanes.", type: .surviveEndlessTwoLanes(120)),
        DailyChallengeTemplate(id: 3, title: "Clean Sweep", description: "Complete 2 stages without taking Integrity damage.", type: .completeStagesNoDamage(2)),
        DailyChallengeTemplate(id: 4, title: "Sharpshooter", description: "Finish a stage with 75%+ accuracy.", type: .finishStageAccuracy(75)),
        DailyChallengeTemplate(id: 5, title: "Narrow Path", description: "Survive 90 seconds in Endless using only 2 lanes.", type: .surviveEndlessTwoLanes(90)),
    ]
}
