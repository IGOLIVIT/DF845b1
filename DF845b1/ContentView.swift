//
//  ContentView.swift
//  DF845b1
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progress = ProgressStore()
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if !progress.onboardingSeen {
                OnboardingView(progress: progress)
            } else {
                TabView(selection: $selectedTab) {
                    HomeView(progress: progress, selectedTab: $selectedTab)
                        .tabItem {
                            Image(systemName: "house.fill")
                            Text("Home")
                        }
                        .tag(0)
                    TrialView(progress: progress)
                        .tabItem {
                            Image(systemName: "play.fill")
                            Text("Trial")
                        }
                        .tag(1)
                    SettingsView(progress: progress)
                        .tabItem {
                            Image(systemName: "gearshape.fill")
                            Text("Settings")
                        }
                        .tag(2)
                }
                .preferredColorScheme(.dark)
            }
        }
    }
}

#Preview {
    ContentView()
}
