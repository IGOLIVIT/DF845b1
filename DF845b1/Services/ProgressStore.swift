//
//  ProgressStore.swift
//  DF845b1
//

import Foundation
import SwiftUI
import Combine

private let onboardingKey = "onboardingSeen"
private let artifactCountsKey = "artifactCounts"
private let nextUnlockedStageKey = "nextUnlockedStage"
private let perStageBestScoreKey = "perStageBestScore"
private let perStageBestAccuracyKey = "perStageBestAccuracy"
private let moduleUpgradeTiersKey = "moduleUpgradeTiers"
private let selectedZoneKey = "selectedZone"
private let dailyChallengeCompletionKey = "dailyChallengeCompletion"
private let totalRunsKey = "totalRuns"
private let bestStreakKey = "bestStreak"
private let currentStreakKey = "currentStreak"
private let endlessBestTimeKey = "endlessBestTime"
private let endlessBestScoreKey = "endlessBestScore"
private let totalShotsHitKey = "totalShotsHit"
private let totalShotsFiredKey = "totalShotsFired"
private let lastPlayedDateKey = "lastPlayedDate"

final class ProgressStore: ObservableObject {
    @Published var onboardingSeen: Bool {
        didSet { UserDefaults.standard.set(onboardingSeen, forKey: onboardingKey) }
    }

    @Published var artifactCounts: [ArtifactType: Int] {
        didSet { saveArtifactCounts() }
    }

    /// Number of stages unlocked (1 = only stage 0, 2 = stages 0–1, …, 61 = all 60).
    @Published var nextUnlockedStage: Int {
        didSet { UserDefaults.standard.set(nextUnlockedStage, forKey: nextUnlockedStageKey) }
    }

    @Published var perStageBestScore: [String: Int] {
        didSet { savePerStageBestScore() }
    }

    @Published var perStageBestAccuracy: [String: Int] {
        didSet { savePerStageBestAccuracy() }
    }

    @Published var moduleUpgradeTiers: [Module: Int] {
        didSet { saveModuleUpgradeTiers() }
    }

    @Published var selectedZone: Zone {
        didSet { UserDefaults.standard.set(selectedZone.rawValue, forKey: selectedZoneKey) }
    }

    @Published var dailyChallengeCompletionDate: Date? {
        didSet { saveDailyChallengeCompletion() }
    }

    @Published var totalRuns: Int {
        didSet { UserDefaults.standard.set(totalRuns, forKey: totalRunsKey) }
    }

    @Published var bestStreak: Int {
        didSet { UserDefaults.standard.set(bestStreak, forKey: bestStreakKey) }
    }

    @Published var currentStreak: Int {
        didSet { UserDefaults.standard.set(currentStreak, forKey: currentStreakKey) }
    }

    @Published var endlessBestTime: TimeInterval {
        didSet { UserDefaults.standard.set(endlessBestTime, forKey: endlessBestTimeKey) }
    }

    @Published var endlessBestScore: Int {
        didSet { UserDefaults.standard.set(endlessBestScore, forKey: endlessBestScoreKey) }
    }

    @Published var totalShotsHit: Int {
        didSet { UserDefaults.standard.set(totalShotsHit, forKey: totalShotsHitKey) }
    }

    @Published var totalShotsFired: Int {
        didSet { UserDefaults.standard.set(totalShotsFired, forKey: totalShotsFiredKey) }
    }

    @Published var lastPlayedDate: Date? {
        didSet {
            if let d = lastPlayedDate {
                UserDefaults.standard.set(d.timeIntervalSince1970, forKey: lastPlayedDateKey)
            } else {
                UserDefaults.standard.removeObject(forKey: lastPlayedDateKey)
            }
        }
    }

    init() {
        self.onboardingSeen = UserDefaults.standard.bool(forKey: onboardingKey)
        self.artifactCounts = Self.loadArtifactCounts()
        self.nextUnlockedStage = (UserDefaults.standard.object(forKey: nextUnlockedStageKey) as? Int).map { max(1, $0) } ?? 1
        self.perStageBestScore = (UserDefaults.standard.dictionary(forKey: perStageBestScoreKey) as? [String: Int]) ?? [:]
        self.perStageBestAccuracy = (UserDefaults.standard.dictionary(forKey: perStageBestAccuracyKey) as? [String: Int]) ?? [:]
        self.moduleUpgradeTiers = Self.loadModuleUpgradeTiers()
        self.selectedZone = Zone(rawValue: UserDefaults.standard.string(forKey: selectedZoneKey) ?? Zone.midnightDocks.rawValue) ?? .midnightDocks
        self.dailyChallengeCompletionDate = Self.loadDailyChallengeCompletion()
        self.totalRuns = UserDefaults.standard.object(forKey: totalRunsKey) as? Int ?? 0
        self.bestStreak = UserDefaults.standard.object(forKey: bestStreakKey) as? Int ?? 0
        self.currentStreak = UserDefaults.standard.object(forKey: currentStreakKey) as? Int ?? 0
        self.endlessBestTime = UserDefaults.standard.object(forKey: endlessBestTimeKey) as? TimeInterval ?? 0
        self.endlessBestScore = UserDefaults.standard.object(forKey: endlessBestScoreKey) as? Int ?? 0
        self.totalShotsHit = UserDefaults.standard.object(forKey: totalShotsHitKey) as? Int ?? 0
        self.totalShotsFired = UserDefaults.standard.object(forKey: totalShotsFiredKey) as? Int ?? 0
        if let t = UserDefaults.standard.object(forKey: lastPlayedDateKey) as? TimeInterval {
            self.lastPlayedDate = Date(timeIntervalSince1970: t)
        } else {
            self.lastPlayedDate = nil
        }
    }

    private static func loadArtifactCounts() -> [ArtifactType: Int] {
        guard let data = UserDefaults.standard.data(forKey: artifactCountsKey),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        var out: [ArtifactType: Int] = [:]
        for (k, v) in decoded {
            if let t = ArtifactType(rawValue: k) { out[t] = v }
        }
        return out
    }

    private func saveArtifactCounts() {
        let dict = Dictionary(uniqueKeysWithValues: artifactCounts.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: artifactCountsKey)
        }
    }

    private static func loadModuleUpgradeTiers() -> [Module: Int] {
        guard let data = UserDefaults.standard.data(forKey: moduleUpgradeTiersKey),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        var out: [Module: Int] = [:]
        for (k, v) in decoded {
            if let m = Module(rawValue: k) { out[m] = v }
        }
        return out
    }

    private func saveModuleUpgradeTiers() {
        let dict = Dictionary(uniqueKeysWithValues: moduleUpgradeTiers.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: moduleUpgradeTiersKey)
        }
    }

    private func savePerStageBestScore() {
        UserDefaults.standard.set(perStageBestScore, forKey: perStageBestScoreKey)
    }

    private func savePerStageBestAccuracy() {
        UserDefaults.standard.set(perStageBestAccuracy, forKey: perStageBestAccuracyKey)
    }

    private static func loadDailyChallengeCompletion() -> Date? {
        guard let t = UserDefaults.standard.object(forKey: dailyChallengeCompletionKey) as? TimeInterval else { return nil }
        return Date(timeIntervalSince1970: t)
    }

    private func saveDailyChallengeCompletion() {
        if let d = dailyChallengeCompletionDate {
            UserDefaults.standard.set(d.timeIntervalSince1970, forKey: dailyChallengeCompletionKey)
        } else {
            UserDefaults.standard.removeObject(forKey: dailyChallengeCompletionKey)
        }
    }

    func completeOnboarding() {
        onboardingSeen = true
    }

    func isStageUnlocked(globalIndex: Int) -> Bool {
        globalIndex >= 0 && globalIndex < nextUnlockedStage
    }

    func stageCompleted(globalIndex: Int, score: Int, accuracyPercent: Int, artifacts: [ArtifactType: Int], mainObjective: Bool, optionalObjective: Bool) {
        let stageId = "\(globalIndex)"
        if let prev = perStageBestScore[stageId] {
            perStageBestScore[stageId] = max(prev, score)
        } else {
            perStageBestScore[stageId] = score
        }
        if let prev = perStageBestAccuracy[stageId] {
            perStageBestAccuracy[stageId] = max(prev, accuracyPercent)
        } else {
            perStageBestAccuracy[stageId] = accuracyPercent
        }
        if globalIndex + 1 >= nextUnlockedStage {
            nextUnlockedStage = min(61, globalIndex + 2)
        }
        for (type, count) in artifacts {
            artifactCounts[type, default: 0] += count
        }
        if mainObjective {
            currentStreak += 1
            bestStreak = max(bestStreak, currentStreak)
        } else {
            currentStreak = 0
        }
        totalRuns += 1
        lastPlayedDate = Date()
    }

    func recordEndlessRun(time: TimeInterval, score: Int, artifacts: [ArtifactType: Int]) {
        if time > endlessBestTime { endlessBestTime = time }
        if score > endlessBestScore { endlessBestScore = score }
        for (type, count) in artifacts {
            artifactCounts[type, default: 0] += count
        }
        totalRuns += 1
        lastPlayedDate = Date()
    }

    func completeDailyChallenge(artifacts: [ArtifactType: Int]) {
        dailyChallengeCompletionDate = Calendar.current.startOfDay(for: Date())
        for (type, count) in artifacts {
            artifactCounts[type, default: 0] += count
        }
        totalRuns += 1
        lastPlayedDate = Date()
    }

    func isDailyChallengeCompletedToday() -> Bool {
        guard let d = dailyChallengeCompletionDate else { return false }
        return Calendar.current.isDateInToday(d)
    }

    func recordAccuracy(hits: Int, fired: Int) {
        totalShotsHit += hits
        totalShotsFired += fired
    }

    func campaignHighestStageDescription() -> String {
        if nextUnlockedStage <= 1 { return "Not started" }
        if nextUnlockedStage >= 61 { return "Chapter 6 complete" }
        let lastCompleted = nextUnlockedStage - 2
        let ch = lastCompleted / 10 + 1
        let st = lastCompleted % 10 + 1
        return "Chapter \(ch), Stage \(st)"
    }

    func averageAccuracyPercent() -> Int {
        guard totalShotsFired > 0 else { return 0 }
        return Int((Double(totalShotsHit) / Double(totalShotsFired)) * 100)
    }

    func totalArtifactCount() -> Int {
        artifactCounts.values.reduce(0, +)
    }

    func artifactCount(_ type: ArtifactType) -> Int {
        artifactCounts[type, default: 0]
    }

    func upgradeTier(for module: Module) -> Int {
        moduleUpgradeTiers[module, default: 0]
    }

    func canAffordUpgrade(module: Module, tier: Int) -> Bool {
        let cost = Module.artifactCost(forTier: tier)
        return totalArtifactCount() >= cost && upgradeTier(for: module) == tier - 1
    }

    func purchaseModuleUpgrade(module: Module, tier: Int) {
        let cost = Module.artifactCost(forTier: tier)
        guard upgradeTier(for: module) == tier - 1 else { return }
        var total = totalArtifactCount()
        guard total >= cost else { return }
        var spent = 0
        for t in ArtifactType.allCases {
            let have = artifactCounts[t, default: 0]
            let use = min(have, cost - spent)
            if use > 0 {
                artifactCounts[t, default: 0] -= use
                spent += use
            }
            if spent >= cost { break }
        }
        moduleUpgradeTiers[module, default: 0] = tier
    }

    func resetProgress() {
        onboardingSeen = false
        artifactCounts = [:]
        nextUnlockedStage = 1
        perStageBestScore = [:]
        perStageBestAccuracy = [:]
        moduleUpgradeTiers = [:]
        selectedZone = .midnightDocks
        dailyChallengeCompletionDate = nil
        totalRuns = 0
        bestStreak = 0
        currentStreak = 0
        endlessBestTime = 0
        endlessBestScore = 0
        totalShotsHit = 0
        totalShotsFired = 0
        lastPlayedDate = nil
        UserDefaults.standard.removeObject(forKey: onboardingKey)
        UserDefaults.standard.removeObject(forKey: artifactCountsKey)
        UserDefaults.standard.removeObject(forKey: nextUnlockedStageKey)
        UserDefaults.standard.removeObject(forKey: perStageBestScoreKey)
        UserDefaults.standard.removeObject(forKey: perStageBestAccuracyKey)
        UserDefaults.standard.removeObject(forKey: moduleUpgradeTiersKey)
        UserDefaults.standard.removeObject(forKey: selectedZoneKey)
        UserDefaults.standard.removeObject(forKey: dailyChallengeCompletionKey)
        UserDefaults.standard.removeObject(forKey: totalRunsKey)
        UserDefaults.standard.removeObject(forKey: bestStreakKey)
        UserDefaults.standard.removeObject(forKey: currentStreakKey)
        UserDefaults.standard.removeObject(forKey: endlessBestTimeKey)
        UserDefaults.standard.removeObject(forKey: endlessBestScoreKey)
        UserDefaults.standard.removeObject(forKey: totalShotsHitKey)
        UserDefaults.standard.removeObject(forKey: totalShotsFiredKey)
        UserDefaults.standard.removeObject(forKey: lastPlayedDateKey)
    }
}
