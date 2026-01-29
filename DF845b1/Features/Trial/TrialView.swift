//
//  TrialView.swift
//  DF845b1
//

import SwiftUI

struct TrialView: View {
    @ObservedObject var progress: ProgressStore
    @State private var selectedMode: GameMode = .campaign
    @State private var selectedDifficulty: Difficulty = .standard
    @State private var loadout: [Module] = []
    @State private var selectedChapter = 1
    @State private var selectedStageGlobalIndex: StageSelection? = nil
    @State private var gameConfigItem: GameConfigItem? = nil
    @State private var showingResults = false
    @State private var lastResult: RunResult? = nil

    var body: some View {
        ZStack {
            ScanlineBackground(zone: progress.selectedZone)
            ScrollView {
                VStack(spacing: 16) {
                    modeSelector
                    difficultySelector
                    loadoutSection
                    if selectedMode == .campaign {
                        campaignMapSection
                    }
                    if selectedMode == .endless {
                        endlessSection
                    }
                    if selectedMode == .challenge {
                        challengeSection
                    }
                }
                .padding(16)
            }
            .sheet(item: $selectedStageGlobalIndex) { idx in
                stageDetailSheet(globalIndex: idx)
            }
            .fullScreenCover(item: $gameConfigItem) { item in
                GameView(
                    config: item.config,
                    progress: progress,
                    onEnd: { result in
                        gameConfigItem = nil
                        if let r = result {
                            lastResult = r
                            showingResults = true
                        }
                    }
                )
            }
            .sheet(isPresented: $showingResults) {
                if let result = lastResult {
                    ResultsView(
                        result: result,
                        progress: progress,
                        onNext: {
                            showingResults = false
                            if let idx = result.campaignGlobalIndex, idx + 1 < CampaignStagesData.totalStages, let nextStage = CampaignStagesData.stage(globalIndex: idx + 1) {
                                gameConfigItem = GameConfigItem(config: GameConfig(
                                    mode: .campaign,
                                    campaignGlobalIndex: idx + 1,
                                    stage: nextStage,
                                    difficulty: selectedDifficulty,
                                    loadout: loadout,
                                    zone: progress.selectedZone,
                                    moduleUpgradeTiers: progress.moduleUpgradeTiers
                                ))
                                lastResult = nil
                            } else {
                                lastResult = nil
                            }
                        },
                        onRetry: {
                            showingResults = false
                            if let c = lastResult?.config {
                                gameConfigItem = GameConfigItem(config: c)
                            }
                        },
                        onBackToTrial: { showingResults = false; lastResult = nil }
                    )
                }
            }
        }
        .onAppear {
            if loadout.isEmpty {
                loadout = Array(Module.allCases.prefix(2))
            }
        }
    }

    private var modeSelector: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Mode")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                HStack(spacing: 10) {
                    ForEach(GameMode.allCases, id: \.self) { mode in
                        Button(action: { selectedMode = mode }) {
                            Text(modeDisplayName(mode))
                                .font(.subheadline)
                                .foregroundColor(selectedMode == mode ? Color("AppMidnight") : Color("AppTextPrimary"))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(selectedMode == mode ? Color("AppEmber") : Color("AppSurface2"))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func modeDisplayName(_ mode: GameMode) -> String {
        switch mode {
        case .campaign: return "Campaign"
        case .endless: return "Endless"
        case .challenge: return "Challenge"
        }
    }

    private var difficultySelector: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Difficulty")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                HStack(spacing: 10) {
                    ForEach(Difficulty.allCases, id: \.self) { d in
                        Button(action: { selectedDifficulty = d }) {
                            Text(d.displayName)
                                .font(.subheadline)
                                .foregroundColor(selectedDifficulty == d ? Color("AppMidnight") : Color("AppTextPrimary"))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(selectedDifficulty == d ? Color("AppEmber") : Color("AppSurface2"))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var loadoutSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Loadout (2 modules)")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                ForEach(Array(Module.allCases.enumerated()), id: \.element) { _, m in
                    let isSelected = loadout.contains(m)
                    let tier = progress.upgradeTier(for: m)
                    let nextTier = tier + 1
                    let canUpgrade = tier < 3 && progress.totalArtifactCount() >= Module.artifactCost(forTier: nextTier)
                    Button(action: {
                        if isSelected {
                            loadout.removeAll { $0 == m }
                        } else if loadout.count < 2 {
                            loadout.append(m)
                        }
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.displayName)
                                    .font(.subheadline)
                                    .foregroundColor(Color("AppTextPrimary"))
                                Text(m.shortDescription)
                                    .font(.caption)
                                    .foregroundColor(Color("AppTextSecondary"))
                                Text("Tier \(tier)/3")
                                    .font(.caption2)
                                    .foregroundColor(Color("AppNeonMint"))
                                if tier < 3, canUpgrade {
                                    Button(action: {
                                        progress.purchaseModuleUpgrade(module: m, tier: nextTier)
                                    }) {
                                        Text("Upgrade (\(Module.artifactCost(forTier: nextTier)) artifacts)")
                                            .font(.caption2)
                                            .foregroundColor(Color("AppEmber"))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color("AppNeonMint"))
                            }
                        }
                        .padding(8)
                        .background(isSelected ? Color("AppStroke").opacity(0.5) : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var campaignMapSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Campaign Map")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Picker("Chapter", selection: $selectedChapter) {
                    ForEach(1...6, id: \.self) { ch in
                        Text("Ch \(ch)").tag(ch)
                    }
                }
                .pickerStyle(.segmented)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                    ForEach(0..<10, id: \.self) { st in
                        let globalIndex = (selectedChapter - 1) * 10 + st
                        let unlocked = progress.isStageUnlocked(globalIndex: globalIndex)
                        Button(action: {
                            if unlocked {
                                selectedStageGlobalIndex = StageSelection(globalIndex: globalIndex)
                            }
                        }) {
                            Text("\(st + 1)")
                                .font(.caption)
                                .foregroundColor(unlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(unlocked ? Color("AppSurface2") : Color("AppStroke").opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .disabled(!unlocked)
                    }
                }
            }
        }
    }

    private var endlessSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Endless")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Text("Best time: \(Int(progress.endlessBestTime))s")
                    .font(.subheadline)
                    .foregroundColor(Color("AppTextSecondary"))
                Text("Best score: \(progress.endlessBestScore)")
                    .font(.subheadline)
                    .foregroundColor(Color("AppTextSecondary"))
                PrimaryButton(title: "Start Endless") {
                    startEndless()
                }
            }
        }
    }

    private var challengeSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Daily Challenge")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                let challenge = DailyChallengeService.todayChallenge()
                Text(challenge.title)
                    .font(.subheadline)
                    .foregroundColor(Color("AppNeonMint"))
                Text(challenge.description)
                    .font(.caption)
                    .foregroundColor(Color("AppTextSecondary"))
                if progress.isDailyChallengeCompletedToday() {
                    Text("Completed Today")
                        .font(.caption)
                        .foregroundColor(Color("AppEmber"))
                }
                PrimaryButton(title: progress.isDailyChallengeCompletedToday() ? "Play Again" : "Start Challenge") {
                    startChallenge()
                }
            }
        }
    }

    private func stageDetailSheet(globalIndex: StageSelection) -> some View {
        let idx = globalIndex.globalIndex
        return ZStack {
            Color("AppMidnight").ignoresSafeArea()
            if let stage = CampaignStagesData.stage(globalIndex: idx) {
                VStack(spacing: 16) {
                    Text("Chapter \(stage.chapter), Stage \(stage.stageNumber)")
                        .font(.title2)
                        .foregroundColor(Color("AppTextPrimary"))
                    Text(stage.mainObjective.displayText)
                        .font(.subheadline)
                        .foregroundColor(Color("AppTextSecondary"))
                    if let opt = stage.optionalObjective {
                        Text(opt.displayText)
                            .font(.caption)
                            .foregroundColor(Color("AppNeonMint"))
                    }
                    Text("Best score: \(progress.perStageBestScore["\(idx)"] ?? 0)")
                        .font(.caption)
                        .foregroundColor(Color("AppTextSecondary"))
                    HStack(spacing: 12) {
                        SecondaryButton(title: "Cancel") {
                            selectedStageGlobalIndex = nil
                        }
                        PrimaryButton(title: "Start") {
                            selectedStageGlobalIndex = nil
                            startCampaign(globalIndex: idx)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(24)
            } else {
                EmptyView()
            }
        }
    }

    private func startCampaign(globalIndex: Int) {
        guard let stage = CampaignStagesData.stage(globalIndex: globalIndex) else { return }
        gameConfigItem = GameConfigItem(config: GameConfig(
            mode: .campaign,
            campaignGlobalIndex: globalIndex,
            stage: stage,
            difficulty: selectedDifficulty,
            loadout: loadout,
            zone: progress.selectedZone,
            moduleUpgradeTiers: progress.moduleUpgradeTiers
        ))
    }

    private func startEndless() {
        gameConfigItem = GameConfigItem(config: GameConfig(
            mode: .endless,
            campaignGlobalIndex: nil,
            stage: nil,
            difficulty: selectedDifficulty,
            loadout: loadout,
            zone: progress.selectedZone,
            moduleUpgradeTiers: progress.moduleUpgradeTiers
        ))
    }

    private func startChallenge() {
        let challenge = DailyChallengeService.todayChallenge()
        let isEndless: Bool = {
            if case .surviveEndlessTwoLanes = challenge.type { return true }
            return false
        }()
        gameConfigItem = GameConfigItem(config: GameConfig(
            mode: .challenge,
            campaignGlobalIndex: isEndless ? nil : 0,
            stage: isEndless ? nil : CampaignStagesData.stage(globalIndex: 0),
            difficulty: selectedDifficulty,
            loadout: loadout,
            zone: progress.selectedZone,
            challengeTemplate: challenge,
            moduleUpgradeTiers: progress.moduleUpgradeTiers
        ))
    }
}

struct GameConfigItem: Identifiable {
    let id = UUID()
    let config: GameConfig
}

struct GameConfig {
    let mode: GameMode
    let campaignGlobalIndex: Int?
    let stage: CampaignStage?
    let difficulty: Difficulty
    let loadout: [Module]
    let zone: Zone
    var challengeTemplate: DailyChallengeTemplate? = nil
    var moduleUpgradeTiers: [Module: Int] = [:]
}

struct RunResult {
    let config: GameConfig
    let score: Int
    let artifacts: [ArtifactType: Int]
    let mainObjective: Bool
    let optionalObjective: Bool
    let accuracyPercent: Int
    let timeSeconds: TimeInterval
    let campaignGlobalIndex: Int?
    let canAdvance: Bool
}

struct StageSelection: Identifiable {
    let globalIndex: Int
    var id: Int { globalIndex }
}
