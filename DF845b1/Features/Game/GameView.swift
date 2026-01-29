//
//  GameView.swift
//  DF845b1
//

import SwiftUI

struct GameView: View {
    let config: GameConfig
    @ObservedObject var progress: ProgressStore
    let onEnd: (RunResult?) -> Void

    @StateObject private var engine: GameEngine

    init(config: GameConfig, progress: ProgressStore, onEnd: @escaping (RunResult?) -> Void) {
        self.config = config
        self.progress = progress
        self.onEnd = onEnd
        _engine = StateObject(wrappedValue: GameEngine(config: config))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ScanlineBackground(zone: config.zone)
                gamePlayfield(geo: geo)
                if engine.isPaused {
                    pauseOverlay(geo: geo)
                } else {
                    hud(geo: geo)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onEnded { v in
                        if !engine.isPaused, abs(v.translation.width) > 30 {
                            if v.translation.width < 0 {
                                engine.moveLeft()
                            } else {
                                engine.moveRight()
                            }
                        }
                    }
            )
            .contentShape(Rectangle())
            .onTapGesture(count: 1) {
                if !engine.isPaused {
                    engine.fire()
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            engine.start()
        }
        .onDisappear {
            engine.stop()
        }
        .onChange(of: engine.gameOver) { over in
            if over {
                let result = engine.buildResult(progress: progress)
                onEnd(result)
            }
        }
        .onChange(of: engine.exitWithoutSaving) { exit in
            if exit {
                onEnd(nil)
            }
        }
    }

    private func gamePlayfield(geo: GeometryProxy) -> some View {
        let w = geo.size.width
        let h = geo.size.height
        let laneW = w / 4
        return ZStack(alignment: .topLeading) {
            ForEach(0..<4, id: \.self) { i in
                Rectangle()
                    .fill(Color("AppStroke").opacity(0.2))
                    .frame(width: laneW - 2, height: h)
                    .offset(x: CGFloat(i) * laneW + 1, y: 0)
            }
            ForEach(engine.projectiles) { p in
                Circle()
                    .fill(Color("AppNeonMint"))
                    .frame(width: 8, height: 8)
                    .position(
                        x: CGFloat(p.lane) * laneW + laneW / 2,
                        y: h - p.y * h
                    )
            }
            ForEach(engine.enemies) { e in
                entityView(e, laneW: laneW, h: h)
            }
            roverView(laneW: laneW, h: h)
        }
    }

    private func entityView(_ e: GameEngine.EnemyInstance, laneW: CGFloat, h: CGFloat) -> some View {
        Group {
            switch e.type {
            case .riftDrone:
                ZStack {
                    Hexagon()
                        .stroke(Color("AppEmber"), lineWidth: 2)
                        .frame(width: 24, height: 28)
                    Circle()
                        .fill(Color("AppEmber"))
                        .frame(width: 6, height: 6)
                }
            case .barrierGate:
                VStack(spacing: 4) {
                    Rectangle()
                        .fill(Color("AppStroke"))
                        .frame(width: 12, height: 20)
                    Rectangle()
                        .fill(Color("AppStroke"))
                        .frame(width: 12, height: 20)
                }
            case .signalBlock:
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color("AppSurface2"))
                    .overlay(
                        Rectangle()
                            .fill(Color("AppNeonMint").opacity(0.5))
                            .frame(width: 20, height: 24)
                    )
                    .frame(width: 20, height: 24)
            }
        }
        .position(
            x: CGFloat(e.lane) * laneW + laneW / 2,
            y: e.y * h
        )
    }

    private func roverView(laneW: CGFloat, h: CGFloat) -> some View {
        let x = CGFloat(engine.roverLane) * laneW + laneW / 2
        return ZStack {
            Circle()
                .stroke(Color("AppNeonMint").opacity(0.6), lineWidth: 2)
                .frame(width: 28, height: 28)
            Diamond()
                .fill(Color("AppEmber"))
                .frame(width: 24, height: 30)
            Diamond()
                .fill(Color("AppNeonMint").opacity(0.4))
                .frame(width: 20, height: 26)
        }
        .position(x: x, y: h - 50)
    }

    private func hud(geo: GeometryProxy) -> some View {
        VStack {
            HStack {
                Text("Score: \(engine.score)")
                    .font(.headline)
                    .foregroundColor(Color("AppTextPrimary"))
                Spacer()
                integrityView
                Button(action: { engine.pause() }) {
                    Image(systemName: "pause.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color("AppTextPrimary"))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 44)
            Spacer()
        }
    }

    private var integrityView: some View {
        HStack(spacing: 4) {
            ForEach(0..<engine.integrityMax, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(i < engine.integrity ? Color("AppNeonMint") : Color("AppStroke"))
                    .frame(width: 12, height: 16)
            }
        }
    }

    private func pauseOverlay(geo: GeometryProxy) -> some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Paused")
                    .font(.title)
                    .foregroundColor(Color("AppTextPrimary"))
                PrimaryButton(title: "Resume") {
                    engine.resume()
                }
                .frame(width: 200)
                PrimaryButton(title: "Restart Stage") {
                    engine.restart()
                }
                .frame(width: 200)
                SecondaryButton(title: "Exit to Trial") {
                    engine.forceEnd()
                }
                .frame(width: 200)
            }
        }
    }
}

struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w/2, y: 0))
        p.addLine(to: CGPoint(x: w, y: h/4))
        p.addLine(to: CGPoint(x: w, y: 3*h/4))
        p.addLine(to: CGPoint(x: w/2, y: h))
        p.addLine(to: CGPoint(x: 0, y: 3*h/4))
        p.addLine(to: CGPoint(x: 0, y: h/4))
        p.closeSubpath()
        return p
    }
}
