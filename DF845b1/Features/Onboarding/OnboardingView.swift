//
//  OnboardingView.swift
//  DF845b1
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var progress: ProgressStore
    @State private var page = 0
    @State private var roverOffset: CGFloat = 0
    @State private var laneOffset: CGFloat = 0
    @State private var artifactScale: CGFloat = 0.5

    var body: some View {
        ZStack {
            ScanlineBackground()
            TabView(selection: $page) {
                page1.tag(0)
                page2.tag(1)
                page3.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: page) { _ in
                roverOffset = 0
                laneOffset = 0
                artifactScale = 0.5
                withAnimation(.easeInOut(duration: 2)) {
                    if page == 0 { roverOffset = 1 }
                    if page == 1 { laneOffset = 1 }
                    if page == 2 { artifactScale = 1 }
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                roverOffset = 1
            }
        }
    }

    private var page1: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Meet Rover")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color("AppTextPrimary"))
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("AppSurface"))
                    .frame(width: 120, height: 120)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color("AppNeonMint"), lineWidth: 2)
                    )
                roverShape
                    .frame(width: 80, height: 80)
                    .offset(y: roverOffset * -8)
            }
            .frame(height: 160)
            Text("Your exploration drone for the Trial. Guide it through the Rift Lanes.")
                .font(.body)
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
            pageIndicator
            PrimaryButton(title: "Next") {
                page += 1
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
    }

    private var roverShape: some View {
        ZStack {
            Circle()
                .stroke(Color("AppNeonMint").opacity(0.6), lineWidth: 2)
                .frame(width: 36, height: 36)
            Diamond()
                .fill(Color("AppEmber"))
                .frame(width: 32, height: 40)
            Diamond()
                .fill(Color("AppNeonMint").opacity(0.4))
                .frame(width: 28, height: 35)
        }
    }

    private var page2: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Survive the Rift Lanes")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color("AppTextPrimary"))
            laneLinesView
            Text("Four lanes. Threats from above. Swipe to switch lanes, fire to clear the path.")
                .font(.body)
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
            pageIndicator
            PrimaryButton(title: "Next") {
                page += 1
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                laneOffset = 1
            }
        }
    }

    private var laneLinesView: some View {
        HStack(spacing: 16) {
            ForEach(0..<4, id: \.self) { _ in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color("AppNeonMint").opacity(0.3), Color("AppNeonMint").opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 4, height: 120)
            }
        }
        .frame(width: 120, height: 120)
        .offset(y: laneOffset * 15)
    }

    private var page3: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Earn Artifacts, Unlock Zones")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
            ZStack {
                ForEach(0..<4, id: \.self) { i in
                    ArtifactShardShape()
                        .fill(i % 2 == 0 ? Color("AppNeonMint") : Color("AppEmber"))
                        .frame(width: 24, height: 28)
                        .offset(
                            x: CGFloat([-30, 30, -15, 15][i]),
                            y: CGFloat([-20, -20, 20, 20][i])
                        )
                        .scaleEffect(artifactScale)
                        .opacity(artifactScale)
                }
            }
            .frame(height: 100)
            Text("Collect Artifacts from runs. Spend them on modules and unlock new zone themes.")
                .font(.body)
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
            pageIndicator
            PrimaryButton(title: "Get Started") {
                progress.completeOnboarding()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                artifactScale = 1
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(page == i ? Color("AppEmber") : Color("AppStroke"))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.bottom, 8)
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

struct ArtifactShardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY + 2))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY + 2))
        p.closeSubpath()
        return p
    }
}
