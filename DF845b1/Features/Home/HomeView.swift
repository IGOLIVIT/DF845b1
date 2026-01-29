//
//  HomeView.swift
//  DF845b1
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var progress: ProgressStore
    @Binding var selectedTab: Int

    var body: some View {
        ZStack {
            ScanlineBackground(zone: progress.selectedZone)
            ScrollView {
                VStack(spacing: 16) {
                    roverAvatar
                    todayObjectiveCard
                    if progress.nextUnlockedStage > 1 && progress.nextUnlockedStage <= 60 {
                        continueCard
                    }
                    progressCard
                    zoneCard
                    PrimaryButton(title: "Quick Start") {
                        selectedTab = 1
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
        }
        .navigationBarHidden(true)
    }

    private var roverAvatar: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color("AppSurface"))
                .frame(width: 100, height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color("AppNeonMint").opacity(0.6), lineWidth: 2)
                )
            Diamond()
                .fill(Color("AppEmber"))
                .frame(width: 50, height: 60)
            Diamond()
                .fill(Color("AppNeonMint").opacity(0.3))
                .frame(width: 44, height: 54)
        }
        .padding(.top, 8)
    }

    private var todayObjectiveCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Today's Objective")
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
                    Text("Completed")
                        .font(.caption)
                        .foregroundColor(Color("AppEmber"))
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var continueCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                let (ch, st) = CampaignStagesData.chapterAndStage(globalIndex: progress.nextUnlockedStage - 1)
                Text("Chapter \(ch), Stage \(st)")
                    .font(.subheadline)
                    .foregroundColor(Color("AppTextSecondary"))
                SecondaryButton(title: "Resume Trial") {
                    selectedTab = 1
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var progressCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Progress")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Text(progress.campaignHighestStageDescription())
                    .font(.subheadline)
                    .foregroundColor(Color("AppTextSecondary"))
                Text("Artifacts: \(progress.totalArtifactCount())")
                    .font(.caption)
                    .foregroundColor(Color("AppNeonMint"))
            }
        }
        .padding(.horizontal, 16)
    }

    private var zoneCard: some View {
        let chaptersCompleted = progress.nextUnlockedStage <= 1 ? 0 : (progress.nextUnlockedStage - 1) / 10
        let unlocked = Zone.unlocked(chaptersCompleted: chaptersCompleted)
        return CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Zone")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                if unlocked.count > 1 {
                    ForEach(unlocked, id: \.self) { z in
                        Button(action: { progress.selectedZone = z }) {
                            HStack {
                                Text(z.displayName)
                                    .foregroundColor(progress.selectedZone == z ? Color("AppNeonMint") : Color("AppTextSecondary"))
                                if progress.selectedZone == z {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color("AppNeonMint"))
                                }
                            }
                        }
                    }
                } else {
                    Text(progress.selectedZone.displayName)
                        .font(.subheadline)
                        .foregroundColor(Color("AppTextSecondary"))
                }
                if let nextZone = Zone.allCases.first(where: { $0.unlockAfterChapter > chaptersCompleted }) {
                    Text("Unlock \(nextZone.displayName): complete Chapter \(nextZone.unlockAfterChapter)")
                        .font(.caption)
                        .foregroundColor(Color("AppEmber"))
                }
            }
        }
        .padding(.horizontal, 16)
    }
}
