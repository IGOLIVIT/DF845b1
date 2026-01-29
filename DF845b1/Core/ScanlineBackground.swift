//
//  ScanlineBackground.swift
//  DF845b1
//

import SwiftUI

struct ScanlineBackground: View {
    var zone: Zone = .midnightDocks
    @State private var scanOffset: CGFloat = 0
    @State private var gradientPhase: Double = 0

    var body: some View {
        ZStack {
            baseGradient
            gridOverlay
            scanlineOverlay
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                scanOffset = 1
            }
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                gradientPhase = 1
            }
        }
    }

    private var baseGradient: some View {
        LinearGradient(
            colors: [
                Color("AppMidnight"),
                Color("AppSurface2"),
                Color("AppMidnight")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var gridOverlay: some View {
        GeometryReader { geo in
            Path { p in
                let w = geo.size.width
                let h = geo.size.height
                let step: CGFloat = 24
                var x: CGFloat = 0
                while x <= w {
                    p.move(to: CGPoint(x: x, y: 0))
                    p.addLine(to: CGPoint(x: x, y: h))
                    x += step
                }
                var y: CGFloat = 0
                while y <= h {
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: w, y: y))
                    y += step
                }
            }
            .stroke(Color("AppStroke").opacity(0.3), lineWidth: 0.5)
        }
    }

    private var scanlineOverlay: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [
                    Color.clear,
                    Color("AppNeonMint").opacity(0.03),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: geo.size.height * 0.15)
            .offset(y: -geo.size.height * 0.5 + geo.size.height * 0.15 * scanOffset * 2)
        }
    }
}
