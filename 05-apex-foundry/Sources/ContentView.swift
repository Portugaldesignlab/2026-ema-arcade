import SpriteKit
import SwiftUI

final class SceneHolder: ObservableObject {
    var scene: GameScene?
}

struct ContentView: View {
    @StateObject private var hud = GameHUDState(highScoreKey: "com.emanuelmaia.apexfoundry.highScore")
    @StateObject private var input = ArcadeInput()
    @StateObject private var holder = SceneHolder()

    private let accent = Color(red: 0.93, green: 0.28, blue: 0.6)

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.07, blue: 0.11).ignoresSafeArea()

            if let scene = holder.scene {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
            }

            // Top Arcade HUD
            VStack {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("APEX FOUNDRY")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundStyle(accent)
                        Text("STAGE \(hud.stage)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    Spacer()

                    hudBadge(label: "SCORE", value: String(format: "%06d", hud.score))
                    hudBadge(label: "BEST", value: String(format: "%06d", hud.highScore))
                    hudBadge(label: "LIVES", value: String(repeating: "★", count: max(0, hud.lives)))
                    hudBadge(label: "HP", value: "\(hud.health)%")
                    hudBadge(label: "SPEC", value: "\(hud.specialCount)")

                    Button(action: toggleMute) {
                        Image(systemName: hud.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)

                    if hud.mode == .playing || hud.mode == .paused {
                        Button(action: togglePause) {
                            Image(systemName: hud.mode == .paused ? "play.fill" : "pause.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.black.opacity(0.55))

                if !hud.statusBanner.isEmpty {
                    Text(hud.statusBanner)
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(accent, in: Capsule())
                        .padding(.top, 6)
                }

                Spacer()

                #if os(iOS)
                if hud.mode == .playing {
                    iPadControlsBar
                        .padding(.horizontal, 24)
                        .padding(.bottom, 18)
                }
                #endif
            }

            // Title / Pause / GameOver / Victory Overlays
            if hud.mode != .playing {
                overlayPanel
            }
        }
        .onAppear {
            if holder.scene == nil {
                let s = GameScene(size: CGSize(width: 960, height: 600))
                s.scaleMode = .aspectFit
                s.hud = hud
                s.input = input
                holder.objectWillChange.send()
                holder.scene = s
                input.onPauseToggle = { togglePause() }
                input.onRestart = { startNewGame() }
            }
        }
    }

    private func hudBadge(label: String, value: String) -> some View {
        VStack(alignment: .trailing, spacing: 1) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
    }

    private var overlayPanel: some View {
        VStack(spacing: 18) {
            Text(overlayTitle)
                .font(.system(size: 40, weight: .black, design: .monospaced))
                .foregroundStyle(accent)

            Text(overlaySubtitle)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.88))
                .multilineTextAlignment(.center)

            if hud.mode == .gameOver || hud.mode == .victory {
                Text("FINAL SCORE: \(hud.score)   •   BEST: \(hud.highScore)")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundStyle(.yellow)
            }

            HStack(spacing: 14) {
                Button(action: primaryAction) {
                    Text(primaryButtonLabel)
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(accent, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                if hud.mode == .paused {
                    Button(action: startNewGame) {
                        Text("RESTART")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("ARROWS / WASD: Move & Climb  •  SPACE: Jump  •  Z / J: Plasma  •  X / K: Overdrive  •  P: Pause")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 6)
        }
        .padding(36)
        .background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(accent.opacity(0.7), lineWidth: 2)
        )
    }

    private var overlayTitle: String {
        switch hud.mode {
        case .title: return "APEX FOUNDRY"
        case .paused: return "PAUSED"
        case .gameOver: return "GAME OVER"
        case .victory: return "MISSION COMPLETE!"
        case .playing: return ""
        }
    }

    private var overlaySubtitle: String {
        switch hud.mode {
        case .title: return "Ascend the Spire. Blast the Swarm.\nOriginal 2026 EMA Arcade Edition for iPad & macOS"
        case .paused: return "Take a breather. Ready to jump back in?"
        case .gameOver: return "Out of lives — insert another coin and try again!"
        case .victory: return "You conquered every stage! Can you beat your high score?"
        case .playing: return ""
        }
    }

    private var primaryButtonLabel: String {
        switch hud.mode {
        case .title: return "START GAME"
        case .paused: return "RESUME"
        case .gameOver, .victory: return "PLAY AGAIN"
        case .playing: return ""
        }
    }

    private func primaryAction() {
        if hud.mode == .paused {
            togglePause()
        } else {
            startNewGame()
        }
    }

    private func startNewGame() {
        input.resetButtons()
        holder.scene?.startGame()
    }

    private func togglePause() {
        guard hud.mode == .playing || hud.mode == .paused else { return }
        holder.scene?.togglePause()
    }

    private func toggleMute() {
        hud.muted.toggle()
        SoundEngine.shared.isMuted = hud.muted
    }

    #if os(iOS)
    private var iPadControlsBar: some View {
        HStack {
            // Virtual D-Pad
            VStack(spacing: 6) {
                touchButton("▲", onChange: { input.up = $0 })
                HStack(spacing: 6) {
                    touchButton("◀", onChange: { input.left = $0 })
                    touchButton("▼", onChange: { input.down = $0 })
                    touchButton("▶", onChange: { input.right = $0 })
                }
            }
            Spacer()
            // Action Buttons
            HStack(spacing: 14) {
                touchButton("SPEC", wide: true, onChange: { input.special = $0 })
                touchButton("ACT", wide: true, onChange: { input.fire = $0 })
                touchButton("JUMP", wide: true, highlighted: true, onChange: { input.jump = $0 })
            }
        }
    }

    private func touchButton(_ title: String, wide: Bool = false, highlighted: Bool = false, onChange: @escaping (Bool) -> Void) -> some View {
        Text(title)
            .font(.system(size: wide ? 14 : 18, weight: .black, design: .monospaced))
            .foregroundStyle(highlighted ? .black : .white)
            .frame(width: wide ? 72 : 56, height: 56)
            .background((highlighted ? accent : Color.white.opacity(0.22)), in: RoundedRectangle(cornerRadius: 14))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onChange(true) }
                    .onEnded { _ in onChange(false) }
            )
    }
    #endif
}
