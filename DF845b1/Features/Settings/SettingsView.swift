//
//  SettingsView.swift
//  DF845b1
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progress: ProgressStore
    @State private var showResetConfirmation = false

    var body: some View {
        ZStack {
            ScanlineBackground(zone: progress.selectedZone)
            ScrollView {
                VStack(spacing: 16) {
                    statisticsSection
                    resetSection
                }
                .padding(16)
            }
        }
        .alert("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                progress.resetProgress()
            }
        } message: {
            Text("All progress, artifacts, and unlocks will be cleared. This cannot be undone.")
        }
    }

    private var statisticsSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Statistics")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                statRow("Total artifacts", "\(progress.totalArtifactCount())")
                ForEach(ArtifactType.allCases, id: \.self) { type in
                    statRow(type.displayName, "\(progress.artifactCount(type))")
                }
                statRow("Total runs", "\(progress.totalRuns)")
                statRow("Campaign highest stage", progress.campaignHighestStageDescription())
                statRow("Best streak", "\(progress.bestStreak)")
                statRow("Endless best time", "\(Int(progress.endlessBestTime))s")
                statRow("Endless best score", "\(progress.endlessBestScore)")
                statRow("Average accuracy", "\(progress.averageAccuracyPercent())%")
                if let last = progress.lastPlayedDate {
                    statRow("Last played", shortDate(last))
                }
            }
        }
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(Color("AppTextSecondary"))
            Spacer()
            Text(value)
                .foregroundColor(Color("AppTextPrimary"))
        }
        .font(.subheadline)
    }

    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        return f.string(from: d)
    }

    private var resetSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Reset Progress")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Text("Clear all progress and start over. Onboarding will show again on next launch.")
                    .font(.caption)
                    .foregroundColor(Color("AppTextSecondary"))
                SecondaryButton(title: "Reset Progress") {
                    showResetConfirmation = true
                }
            }
        }
    }
}
