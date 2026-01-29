//
//  ResultsView.swift
//  DF845b1
//

import SwiftUI

struct ResultsView: View {
    let result: RunResult
    @ObservedObject var progress: ProgressStore
    let onNext: () -> Void
    let onRetry: () -> Void
    let onBackToTrial: () -> Void

    var body: some View {
        ZStack {
            ScanlineBackground(zone: progress.selectedZone)
            ScrollView {
                VStack(spacing: 16) {
                    Text("Results")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color("AppTextPrimary"))
                    scoreCard
                    artifactsCard
                    objectivesCard
                    bestScoreCard
                    buttonsSection
                }
                .padding(16)
            }
        }
    }

    private var scoreCard: some View {
        CardView {
            VStack(spacing: 8) {
                Text("Score")
                    .font(.headline)
                    .foregroundColor(Color("AppTextSecondary"))
                Text("\(result.score)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color("AppNeonMint"))
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var artifactsCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Artifacts earned")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                ForEach(ArtifactType.allCases, id: \.self) { type in
                    if let count = result.artifacts[type], count > 0 {
                        HStack {
                            Text(type.displayName)
                                .foregroundColor(Color("AppTextSecondary"))
                            Spacer()
                            Text("+\(count)")
                                .foregroundColor(Color("AppEmber"))
                        }
                    }
                }
            }
        }
    }

    private var objectivesCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Objectives")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                HStack(spacing: 12) {
                    objectiveBadge(done: result.mainObjective, label: "Main")
                    objectiveBadge(done: result.optionalObjective, label: "Optional")
                }
            }
        }
    }

    private func objectiveBadge(done: Bool, label: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundColor(done ? Color("AppNeonMint") : Color("AppStroke"))
            Text(label)
                .font(.caption)
                .foregroundColor(Color("AppTextSecondary"))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color("AppSurface2"))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var bestScoreCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Accuracy")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Text("\(result.accuracyPercent)%")
                    .font(.title2)
                    .foregroundColor(Color("AppNeonMint"))
                if let idx = result.campaignGlobalIndex, let best = progress.perStageBestScore["\(idx)"] {
                    Text("Best score this stage: \(best)")
                        .font(.caption)
                        .foregroundColor(Color("AppTextSecondary"))
                }
            }
        }
    }

    private var buttonsSection: some View {
        VStack(spacing: 12) {
            if result.canAdvance, let idx = result.campaignGlobalIndex, idx + 1 < CampaignStagesData.totalStages {
                PrimaryButton(title: "Next") {
                    onNext()
                }
            }
            SecondaryButton(title: "Retry") {
                onRetry()
            }
            SecondaryButton(title: "Back to Trial") {
                onBackToTrial()
            }
        }
    }
}
