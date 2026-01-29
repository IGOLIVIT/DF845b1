//
//  GameEngine.swift
//  DF845b1
//

import SwiftUI
import Combine

final class GameEngine: ObservableObject {
    struct Projectile: Identifiable {
        let id = UUID()
        var lane: Int
        var y: CGFloat
    }

    struct EnemyInstance: Identifiable {
        let id = UUID()
        let type: EntityType
        var lane: Int
        var y: CGFloat
    }

    @Published var roverLane: Int = 1
    @Published var projectiles: [Projectile] = []
    @Published var enemies: [EnemyInstance] = []
    @Published var score: Int = 0
    @Published var integrity: Int = 4
    @Published var integrityMax: Int = 4
    @Published var isPaused: Bool = false
    @Published var gameOver: Bool = false
    @Published var exitWithoutSaving: Bool = false

    private let config: GameConfig
    private var timer: Timer?
    private var elapsed: TimeInterval = 0
    private var spawnIndex: Int = 0
    private var shotsFired: Int = 0
    private var shotsHit: Int = 0
    private var dronesDestroyed: Int = 0
    private var gatesClearedNoDamage: Int = 0
    private var lastFireTime: TimeInterval = 0
    private let fireCooldown: TimeInterval = 0.25
    /// Скорость врагов (норм. за кадр): ~0.006 даёт ~2.5 сек на экран при 60 fps
    private let enemySpeedPerFrame: CGFloat = 0.006
    /// Скорость снарядов: быстрее врагов, чтобы успевать попадать
    private let projectileSpeedPerFrame: CGFloat = 0.018
    private var campaignSpawnTimeline: [SpawnEvent] = []
    private var endlessSeed: UInt64 = 0
    private var runStartTime: Date?
    private var lastEndlessSpawnTime: TimeInterval = 0

    init(config: GameConfig) {
        self.config = config
        integrityMax = config.difficulty.integritySegments
        if config.loadout.contains(.shieldLattice) {
            integrityMax += config.moduleUpgradeTiers[.shieldLattice, default: 0]
        }
        integrity = integrityMax
        roverLane = 1
        if let stage = config.stage {
            campaignSpawnTimeline = stage.spawnTimeline
        }
        endlessSeed = UInt64(Date().timeIntervalSince1970 * 1000)
    }

    func start() {
        runStartTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func pause() {
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    func restart() {
        stop()
        elapsed = 0
        spawnIndex = 0
        projectiles = []
        enemies = []
        score = 0
        shotsFired = 0
        shotsHit = 0
        dronesDestroyed = 0
        gatesClearedNoDamage = 0
        integrity = integrityMax
        roverLane = 1
        gameOver = false
        if let stage = config.stage {
            campaignSpawnTimeline = stage.spawnTimeline
        }
        start()
    }

    func moveLeft() {
        roverLane = max(0, roverLane - 1)
    }

    func moveRight() {
        roverLane = min(3, roverLane + 1)
    }

    func fire() {
        guard !isPaused, !gameOver else { return }
        let now = CFAbsoluteTimeGetCurrent()
        guard now - lastFireTime >= fireCooldown else { return }
        lastFireTime = now
        shotsFired += 1
        projectiles.append(Projectile(lane: roverLane, y: 0))
    }

    func forceEnd() {
        stop()
        exitWithoutSaving = true
    }

    private func tick() {
        guard !isPaused, !gameOver else { return }
        let dt: CGFloat = 1/60
        elapsed += TimeInterval(dt)
        var speedMult = CGFloat(config.difficulty.speedMultiplier)
        if config.mode == .campaign, config.campaignGlobalIndex == 0 {
            speedMult *= 0.7
        }

        var newProjectiles: [Projectile] = []
        var hitEnemyIds: Set<UUID> = []
        for p in projectiles {
            let newY = p.y + projectileSpeedPerFrame * speedMult
            if newY > 1.0 { continue }
            var hit = false
            for e in enemies {
                if hitEnemyIds.contains(e.id) { continue }
                if e.lane == p.lane, abs(e.y - (1 - newY)) < 0.06 {
                    hitEnemyIds.insert(e.id)
                    score += 100
                    shotsHit += 1
                    if e.type == .riftDrone { dronesDestroyed += 1 }
                    if e.type == .barrierGate { gatesClearedNoDamage += 1 }
                    hit = true
                    break
                }
            }
            if !hit {
                newProjectiles.append(Projectile(lane: p.lane, y: newY))
            }
        }
        projectiles = newProjectiles
        enemies.removeAll { hitEnemyIds.contains($0.id) }

        for (i, e) in enemies.enumerated().reversed() {
            let newY = e.y + enemySpeedPerFrame * speedMult
            if e.lane == roverLane, abs(newY - 0.92) < 0.05 {
                integrity -= 1
                enemies.remove(at: i)
                if integrity <= 0 {
                    gameOver = true
                    stop()
                    return
                }
                continue
            }
            if newY > 1.1 {
                enemies.remove(at: i)
                continue
            }
            enemies[i].y = newY
        }

        switch config.mode {
        case .campaign:
            if let stage = config.stage {
                while spawnIndex < campaignSpawnTimeline.count, campaignSpawnTimeline[spawnIndex].timeOffset <= elapsed {
                    let ev = campaignSpawnTimeline[spawnIndex]
                    enemies.append(EnemyInstance(type: ev.entityType, lane: ev.laneIndex, y: 0))
                    spawnIndex += 1
                }
                if elapsed >= stage.duration {
                    gameOver = true
                    stop()
                }
            }
        case .endless:
            endlessSpawn(dt: elapsed)
        case .challenge:
            if let stage = config.stage {
                while spawnIndex < campaignSpawnTimeline.count, campaignSpawnTimeline[spawnIndex].timeOffset <= elapsed {
                    let ev = campaignSpawnTimeline[spawnIndex]
                    enemies.append(EnemyInstance(type: ev.entityType, lane: ev.laneIndex, y: 0))
                    spawnIndex += 1
                }
            } else {
                endlessSpawn(dt: elapsed)
            }
        }
    }

    private func endlessSpawn(dt: TimeInterval) {
        let interval = max(0.8, 1.5 - dt / 60)
        guard dt - lastEndlessSpawnTime >= interval else { return }
        lastEndlessSpawnTime = dt
        var rng = SeededRandom(seed: endlessSeed + UInt64(dt * 100))
        let count = Int(rng.next() * 2) + 1
        for _ in 0..<count {
            let lane = Int(rng.next() * 4) % 4
            enemies.append(EnemyInstance(type: .riftDrone, lane: lane, y: 0))
        }
        if dt > 30, rng.next() > 0.7 {
            let lane = Int(rng.next() * 4) % 4
            enemies.append(EnemyInstance(type: .barrierGate, lane: lane, y: 0))
        }
    }

    func buildResult(progress: ProgressStore?) -> RunResult {
        let timeSeconds = runStartTime.map { Date().timeIntervalSince($0) } ?? elapsed
        let acc = shotsFired > 0 ? (shotsHit * 100 / shotsFired) : 0
        var artifacts: [ArtifactType: Int] = [:]
        let mult = config.difficulty.rewardMultiplier

        switch config.mode {
        case .campaign:
            if let stage = config.stage, let idx = config.campaignGlobalIndex {
                let mainOk = objectiveMet(stage.mainObjective)
                let optOk = stage.optionalObjective.map { objectiveMet($0) } ?? false
                var es = Int(Double(stage.rewardEmberShard) * mult)
                var mr = Int(Double(stage.rewardMintRelay) * mult)
                var vp = Int(Double(stage.rewardVoidPlate) * mult)
                if optOk { es += 1; mr += 1 }
                artifacts = [.emberShard: es, .mintRelay: mr, .voidPlate: vp]
                progress?.recordAccuracy(hits: shotsHit, fired: shotsFired)
                progress?.stageCompleted(globalIndex: idx, score: score, accuracyPercent: acc, artifacts: artifacts, mainObjective: mainOk, optionalObjective: optOk)
                return RunResult(
                    config: config,
                    score: score,
                    artifacts: artifacts,
                    mainObjective: mainOk,
                    optionalObjective: optOk,
                    accuracyPercent: acc,
                    timeSeconds: timeSeconds,
                    campaignGlobalIndex: idx,
                    canAdvance: mainOk
                )
            }
        case .endless:
            let es = Int(5 * mult) + Int(timeSeconds / 30)
            let mr = Int(2 * mult)
            let vp = Int(1 * mult)
            artifacts = [.emberShard: es, .mintRelay: mr, .voidPlate: vp]
            progress?.recordAccuracy(hits: shotsHit, fired: shotsFired)
            progress?.recordEndlessRun(time: timeSeconds, score: score, artifacts: artifacts)
            return RunResult(config: config, score: score, artifacts: artifacts, mainObjective: true, optionalObjective: false, accuracyPercent: acc, timeSeconds: timeSeconds, campaignGlobalIndex: nil, canAdvance: false)
        case .challenge:
            let template = config.challengeTemplate
            let mainOk = challengeMet(template)
            artifacts = [.emberShard: 2, .mintRelay: 2, .voidPlate: 1, .pulseLens: 1]
            progress?.recordAccuracy(hits: shotsHit, fired: shotsFired)
            progress?.completeDailyChallenge(artifacts: artifacts)
            return RunResult(config: config, score: score, artifacts: artifacts, mainObjective: mainOk, optionalObjective: false, accuracyPercent: acc, timeSeconds: timeSeconds, campaignGlobalIndex: nil, canAdvance: false)
        }
        return RunResult(config: config, score: score, artifacts: artifacts, mainObjective: false, optionalObjective: false, accuracyPercent: acc, timeSeconds: timeSeconds, campaignGlobalIndex: nil, canAdvance: false)
    }

    private func objectiveMet(_ obj: StageObjective) -> Bool {
        switch obj.type {
        case .destroyDrones: return dronesDestroyed >= obj.target
        case .clearGatesNoDamage: return gatesClearedNoDamage >= obj.target
        case .reachAccuracy: return shotsFired > 0 && (shotsHit * 100 / shotsFired) >= obj.target
        case .surviveSeconds: return elapsed >= Double(obj.target)
        }
    }

    private func challengeMet(_ t: DailyChallengeTemplate?) -> Bool {
        guard let t = t else { return true }
        switch t.type {
        case .completeStagesNoDamage(let n): return integrity == integrityMax && (config.mode == .campaign ? true : true)
        case .finishStageAccuracy(let pct): return shotsFired > 0 && (shotsHit * 100 / shotsFired) >= pct
        case .surviveEndlessTwoLanes(let sec): return elapsed >= Double(sec)
        }
        return true
    }
}

private struct SeededRandom {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double(state % 10000) / 10000
    }
}
