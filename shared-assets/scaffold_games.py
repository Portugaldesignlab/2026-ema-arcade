#!/usr/bin/env python3
"""Scaffold XcodeGen project.yml, Info.plist, Entitlements, PrivacyInfo.xcprivacy, SoundEngine.swift, and InputController.swift for all 5 games."""

import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

GAMES = [
    {
        "folder": "01-barrel-peak",
        "name": "BarrelPeak",
        "display": "Barrel Peak",
        "bundle": "com.emanuelmaia.barrelpeak",
        "subtitle": "Climb the Foundry. Dodge the Storm.",
        "accent_r": 1.0, "accent_g": 0.35, "accent_b": 0.21,
        "controls_hint": "ARROWS / WASD: Move & Climb  •  SPACE: Jump  •  Z / J: Hammer  •  P: Pause",
    },
    {
        "folder": "02-iron-vanguard",
        "name": "IronVanguard",
        "display": "Iron Vanguard",
        "bundle": "com.emanuelmaia.ironvanguard",
        "subtitle": "Run. Gun. Break the Line.",
        "accent_r": 0.96, "accent_g": 0.64, "accent_b": 0.38,
        "controls_hint": "ARROWS / WASD: Move & Aim  •  SPACE: Jump  •  Z / J: Fire  •  X / K: Grenade  •  P: Pause",
    },
    {
        "folder": "03-canopy-climber",
        "name": "CanopyClimber",
        "display": "Canopy Climber",
        "bundle": "com.emanuelmaia.canopyclimber",
        "subtitle": "Swing High. Claim the Totem.",
        "accent_r": 0.65, "accent_g": 0.91, "accent_b": 0.19,
        "controls_hint": "ARROWS / WASD: Move & Climb Vines  •  SPACE: Leap  •  Z / J: Dash  •  P: Pause",
    },
    {
        "folder": "04-steel-trench",
        "name": "SteelTrench",
        "display": "Steel Trench",
        "bundle": "com.emanuelmaia.steeltrench",
        "subtitle": "Armor Up. Storm the Bunker.",
        "accent_r": 0.22, "accent_g": 0.74, "accent_b": 0.97,
        "controls_hint": "ARROWS / WASD: Drive / Move  •  SPACE: Jump  •  Z / J: Vulcan  •  X / K: Cannon  •  E: Eject/Board",
    },
    {
        "folder": "05-apex-foundry",
        "name": "ApexFoundry",
        "display": "Apex Foundry",
        "bundle": "com.emanuelmaia.apexfoundry",
        "subtitle": "Ascend the Spire. Blast the Swarm.",
        "accent_r": 0.93, "accent_g": 0.28, "accent_b": 0.60,
        "controls_hint": "ARROWS / WASD: Move & Climb  •  SPACE: Jump  •  Z / J: Plasma  •  X / K: Overdrive  •  P: Pause",
    },
]

PRIVACY_MANIFEST = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>NSPrivacyTracking</key>
\t<false/>
\t<key>NSPrivacyTrackingDomains</key>
\t<array/>
\t<key>NSPrivacyCollectedDataTypes</key>
\t<array/>
\t<key>NSPrivacyAccessedAPITypes</key>
\t<array>
\t\t<dict>
\t\t\t<key>NSPrivacyAccessedAPIType</key>
\t\t\t<string>NSPrivacyAccessedAPICategoryUserDefaults</string>
\t\t\t<key>NSPrivacyAccessedAPITypeReasons</key>
\t\t\t<array>
\t\t\t\t<string>CA92.1</string>
\t\t\t</array>
\t\t</dict>
\t</array>
</dict>
</plist>
"""

MACOS_ENTITLEMENTS = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>com.apple.security.app-sandbox</key>
\t<true/>
\t<key>com.apple.security.files.user-selected.read-only</key>
\t<true/>
</dict>
</plist>
"""

def make_info_plist(g: dict) -> str:
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>CFBundleDevelopmentRegion</key>
\t<string>$(DEVELOPMENT_LANGUAGE)</string>
\t<key>CFBundleDisplayName</key>
\t<string>{g['display']}</string>
\t<key>CFBundleExecutable</key>
\t<string>$(EXECUTABLE_NAME)</string>
\t<key>CFBundleIdentifier</key>
\t<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
\t<key>CFBundleInfoDictionaryVersion</key>
\t<string>6.0</string>
\t<key>CFBundleName</key>
\t<string>{g['display']}</string>
\t<key>CFBundlePackageType</key>
\t<string>APPL</string>
\t<key>CFBundleShortVersionString</key>
\t<string>1.0.0</string>
\t<key>CFBundleVersion</key>
\t<string>1</string>
\t<key>ITSAppUsesNonExemptEncryption</key>
\t<false/>
\t<key>LSApplicationCategoryType</key>
\t<string>public.app-category.arcade-games</string>
\t<key>NSHumanReadableCopyright</key>
\t<string>Copyright © 2026 EMA Studio. All rights reserved.</string>
\t<key>UIApplicationSceneManifest</key>
\t<dict>
\t\t<key>UIApplicationSupportsMultipleScenes</key>
\t\t<false/>
\t</dict>
\t<key>UIRequiresFullScreen</key>
\t<true/>
\t<key>UISupportedInterfaceOrientations~ipad</key>
\t<array>
\t\t<string>UIInterfaceOrientationLandscapeLeft</string>
\t\t<string>UIInterfaceOrientationLandscapeRight</string>
\t</array>
\t<key>UILaunchScreen</key>
\t<dict>
\t\t<key>UIColorName</key>
\t\t<string></string>
\t</dict>
</dict>
</plist>
"""

def make_project_yml(g: dict) -> str:
    return f"""name: {g['name']}
options:
  bundleIdPrefix: com.emanuelmaia
  deploymentTarget:
    iOS: "17.0"
    macOS: "14.0"
  xcodeVersion: "16.0"
  createIntermediateGroups: true

settings:
  base:
    SWIFT_VERSION: "5.0"
    MARKETING_VERSION: "1.0.0"
    CURRENT_PROJECT_VERSION: "1"
    ENABLE_HARDENED_RUNTIME: YES
    ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
    CODE_SIGN_STYLE: Automatic

targets:
  {g['name']}_macOS:
    type: application
    platform: macOS
    deploymentTarget: "14.0"
    sources:
      - path: Sources
      - path: Resources
    settings:
      base:
        PRODUCT_NAME: "{g['name']}"
        PRODUCT_BUNDLE_IDENTIFIER: "{g['bundle']}"
        INFOPLIST_FILE: Config/Info.plist
        CODE_SIGN_ENTITLEMENTS: Config/macOS.entitlements
        COMBINE_HIDPI_IMAGES: YES
        LD_RUNPATH_SEARCH_PATHS: "$(inherited) @executable_path/../Frameworks"
    scheme:
      testTargets: []

  {g['name']}_iPadOS:
    type: application
    platform: iOS
    deploymentTarget: "17.0"
    sources:
      - path: Sources
      - path: Resources
    settings:
      base:
        PRODUCT_NAME: "{g['name']}"
        PRODUCT_BUNDLE_IDENTIFIER: "{g['bundle']}"
        INFOPLIST_FILE: Config/Info.plist
        TARGETED_DEVICE_FAMILY: "2"
        SUPPORTS_MACCATALYST: NO
    scheme:
      testTargets: []
"""

SOUND_ENGINE_SWIFT = """import AVFoundation
import Foundation

final class SoundEngine {
    static let shared = SoundEngine()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isStarted = false
    var isMuted: Bool = false

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 22050, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.25
    }

    private func ensureStarted() {
        guard !isStarted else { return }
        do {
            try engine.start()
            player.play()
            isStarted = true
        } catch {
            // Audio unavailable in headless environments; fail gracefully
        }
    }

    enum Effect {
        case jump, shoot, explosion, pickup, hit, climb, victory, powerup, cannon
    }

    func play(_ effect: Effect) {
        guard !isMuted else { return }
        ensureStarted()
        guard isStarted else { return }

        let buffer: AVAudioPCMBuffer
        switch effect {
        case .jump:
            buffer = synthSweep(f0: 240, f1: 620, duration: 0.12, square: true)
        case .shoot:
            buffer = synthSweep(f0: 880, f1: 220, duration: 0.08, square: true)
        case .cannon:
            buffer = synthNoise(duration: 0.22, lowpass: 0.25)
        case .explosion:
            buffer = synthNoise(duration: 0.28, lowpass: 0.15)
        case .pickup:
            buffer = synthArp(freqs: [523, 659, 784], step: 0.055)
        case .powerup:
            buffer = synthArp(freqs: [440, 554, 659, 880], step: 0.06)
        case .hit:
            buffer = synthSweep(f0: 190, f1: 70, duration: 0.18, square: true)
        case .climb:
            buffer = synthSweep(f0: 320, f1: 360, duration: 0.04, square: false)
        case .victory:
            buffer = synthArp(freqs: [523, 659, 784, 1046], step: 0.09)
        }
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    private func synthSweep(f0: Double, f1: Double, duration: Double, square: Bool) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let count = AVAudioFrameCount(sr * duration)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var phase = 0.0
        for i in 0..<Int(count) {
            let t = Double(i) / Double(count)
            let freq = f0 + (f1 - f0) * t
            phase += 2.0 * .pi * freq / sr
            let env = Float(1.0 - t)
            let sample: Float = square ? (sin(phase) >= 0 ? 0.5 : -0.5) : Float(sin(phase) * 0.6)
            data[i] = sample * env
        }
        return buf
    }

    private func synthArp(freqs: [Double], step: Double) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let totalDur = Double(freqs.count) * step
        let count = AVAudioFrameCount(sr * totalDur)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var phase = 0.0
        for i in 0..<Int(count) {
            let t = Double(i) / sr
            let idx = min(freqs.count - 1, Int(t / step))
            let localT = (t - Double(idx) * step) / step
            phase += 2.0 * .pi * freqs[idx] / sr
            let env = Float(max(0.0, 1.0 - localT * 0.7))
            data[i] = (sin(phase) >= 0 ? 0.45 : -0.45) * env
        }
        return buf
    }

    private func synthNoise(duration: Double, lowpass: Float) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let count = AVAudioFrameCount(sr * duration)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var last: Float = 0
        for i in 0..<Int(count) {
            let t = Float(i) / Float(count)
            let white = Float.random(in: -1...1)
            last = last + lowpass * (white - last)
            data[i] = last * (1.0 - t) * 0.9
        }
        return buf
    }
}
"""

INPUT_CONTROLLER_SWIFT = """import Combine
import Foundation
import GameController
#if os(macOS)
import AppKit
#endif

final class ArcadeInput: ObservableObject {
    var left = false
    var right = false
    var up = false
    var down = false
    var jump = false
    var fire = false
    var special = false
    var interact = false

    var onPauseToggle: (() -> Void)?
    var onRestart: (() -> Void)?

    #if os(macOS)
    private var keyDownMonitor: Any?
    private var keyUpMonitor: Any?
    #endif

    init() {
        setupGameControllers()
        #if os(macOS)
        installKeyboardMonitors()
        #endif
    }

    deinit {
        #if os(macOS)
        if let m = keyDownMonitor { NSEvent.removeMonitor(m) }
        if let m = keyUpMonitor { NSEvent.removeMonitor(m) }
        #endif
    }

    func resetButtons() {
        left = false; right = false; up = false; down = false
        jump = false; fire = false; special = false; interact = false
    }

    private func setupGameControllers() {
        NotificationCenter.default.addObserver(
            forName: .GCControllerDidConnect,
            object: nil,
            queue: .main
        ) { [weak self] note in
            if let controller = note.object as? GCController {
                self?.bind(controller)
            }
        }
        for controller in GCController.controllers() {
            bind(controller)
        }
    }

    private func bind(_ controller: GCController) {
        guard let gp = controller.extendedGamepad else { return }
        gp.dpad.valueChangedHandler = { [weak self] _, x, y in
            self?.left = x < -0.25
            self?.right = x > 0.25
            self?.up = y > 0.25
            self?.down = y < -0.25
        }
        gp.leftThumbstick.valueChangedHandler = { [weak self] _, x, y in
            self?.left = x < -0.35
            self?.right = x > 0.35
            self?.up = y > 0.35
            self?.down = y < -0.35
        }
        gp.buttonA.valueChangedHandler = { [weak self] _, _, pressed in self?.jump = pressed }
        gp.buttonX.valueChangedHandler = { [weak self] _, _, pressed in self?.fire = pressed }
        gp.buttonB.valueChangedHandler = { [weak self] _, _, pressed in self?.special = pressed }
        gp.buttonY.valueChangedHandler = { [weak self] _, _, pressed in self?.interact = pressed }
        gp.buttonMenu.valueChangedHandler = { [weak self] _, _, pressed in
            if pressed { self?.onPauseToggle?() }
        }
    }

    #if os(macOS)
    private func installKeyboardMonitors() {
        keyDownMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if self.handleKey(event.keyCode, pressed: true, isRepeat: event.isARepeat) {
                return nil
            }
            return event
        }
        keyUpMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyUp) { [weak self] event in
            guard let self else { return event }
            if self.handleKey(event.keyCode, pressed: false, isRepeat: false) {
                return nil
            }
            return event
        }
    }

    private func handleKey(_ code: UInt16, pressed: Bool, isRepeat: Bool) -> Bool {
        switch code {
        case 123, 0: left = pressed; return true           // Left Arrow, A
        case 124, 2: right = pressed; return true          // Right Arrow, D
        case 126, 13: up = pressed; return true            // Up Arrow, W
        case 125, 1: down = pressed; return true           // Down Arrow, S
        case 49: jump = pressed; return true               // Space
        case 6, 38, 3, 36: fire = pressed; return true     // Z, J, F, Return
        case 7, 40, 5: special = pressed; return true      // X, K, G
        case 14: interact = pressed; return true           // E
        case 35, 53:                                       // P, Esc
            if pressed && !isRepeat { onPauseToggle?() }
            return true
        case 15:                                           // R
            if pressed && !isRepeat { onRestart?() }
            return true
        default:
            return false
        }
    }
    #endif
}

final class GameHUDState: ObservableObject {
    @Published var score: Int = 0
    @Published var highScore: Int = 0
    @Published var lives: Int = 3
    @Published var health: Int = 100
    @Published var maxHealth: Int = 100
    @Published var stage: Int = 1
    @Published var specialCount: Int = 3
    @Published var statusBanner: String = ""
    @Published var mode: Mode = .title
    @Published var muted: Bool = false

    enum Mode: Equatable {
        case title, playing, paused, gameOver, victory
    }

    let highScoreKey: String

    init(highScoreKey: String) {
        self.highScoreKey = highScoreKey
        self.highScore = UserDefaults.standard.integer(forKey: highScoreKey)
    }

    func updateHighScoreIfNeeded() {
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: highScoreKey)
        }
    }
}
"""

def make_app_swift(g: dict) -> str:
    return f"""import SwiftUI

@main
struct {g['name']}App: App {{
    var body: some Scene {{
        WindowGroup {{
            ContentView()
                #if os(macOS)
                .frame(minWidth: 960, minHeight: 600)
                #endif
        }}
        #if os(macOS)
        .defaultSize(width: 1120, height: 680)
        #endif
    }}
}}
"""

def make_content_view(g: dict) -> str:
    return f"""import SpriteKit
import SwiftUI

final class SceneHolder: ObservableObject {{
    var scene: GameScene?
}}

struct ContentView: View {{
    @StateObject private var hud = GameHUDState(highScoreKey: "{g['bundle']}.highScore")
    @StateObject private var input = ArcadeInput()
    @StateObject private var holder = SceneHolder()

    private let accent = Color(red: {g['accent_r']}, green: {g['accent_g']}, blue: {g['accent_b']})

    var body: some View {{
        ZStack {{
            Color(red: 0.06, green: 0.07, blue: 0.11).ignoresSafeArea()

            if let scene = holder.scene {{
                SpriteView(scene: scene)
                    .ignoresSafeArea()
            }}

            // Top Arcade HUD
            VStack {{
                HStack(spacing: 16) {{
                    VStack(alignment: .leading, spacing: 2) {{
                        Text("{g['display'].upper()}")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundStyle(accent)
                        Text("STAGE \\(hud.stage)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.8))
                    }}

                    Spacer()

                    hudBadge(label: "SCORE", value: String(format: "%06d", hud.score))
                    hudBadge(label: "BEST", value: String(format: "%06d", hud.highScore))
                    hudBadge(label: "LIVES", value: String(repeating: "★", count: max(0, hud.lives)))
                    hudBadge(label: "HP", value: "\\(hud.health)%")
                    hudBadge(label: "SPEC", value: "\\(hud.specialCount)")

                    Button(action: toggleMute) {{
                        Image(systemName: hud.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                    }}
                    .buttonStyle(.plain)

                    if hud.mode == .playing || hud.mode == .paused {{
                        Button(action: togglePause) {{
                            Image(systemName: hud.mode == .paused ? "play.fill" : "pause.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                        }}
                        .buttonStyle(.plain)
                    }}
                }}
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.black.opacity(0.55))

                if !hud.statusBanner.isEmpty {{
                    Text(hud.statusBanner)
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(accent, in: Capsule())
                        .padding(.top, 6)
                }}

                Spacer()

                #if os(iOS)
                if hud.mode == .playing {{
                    iPadControlsBar
                        .padding(.horizontal, 24)
                        .padding(.bottom, 18)
                }}
                #endif
            }}

            // Title / Pause / GameOver / Victory Overlays
            if hud.mode != .playing {{
                overlayPanel
            }}
        }}
        .onAppear {{
            if holder.scene == nil {{
                let s = GameScene(size: CGSize(width: 960, height: 600))
                s.scaleMode = .aspectFit
                s.hud = hud
                s.input = input
                holder.objectWillChange.send()
                holder.scene = s
                input.onPauseToggle = {{ togglePause() }}
                input.onRestart = {{ startNewGame() }}
            }}
        }}
    }}

    private func hudBadge(label: String, value: String) -> some View {{
        VStack(alignment: .trailing, spacing: 1) {{
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white)
        }}
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
    }}

    private var overlayPanel: some View {{
        VStack(spacing: 18) {{
            Text(overlayTitle)
                .font(.system(size: 40, weight: .black, design: .monospaced))
                .foregroundStyle(accent)

            Text(overlaySubtitle)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.88))
                .multilineTextAlignment(.center)

            if hud.mode == .gameOver || hud.mode == .victory {{
                Text("FINAL SCORE: \\(hud.score)   •   BEST: \\(hud.highScore)")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundStyle(.yellow)
            }}

            HStack(spacing: 14) {{
                Button(action: primaryAction) {{
                    Text(primaryButtonLabel)
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(accent, in: RoundedRectangle(cornerRadius: 10))
                }}
                .buttonStyle(.plain)

                if hud.mode == .paused {{
                    Button(action: startNewGame) {{
                        Text("RESTART")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                    }}
                    .buttonStyle(.plain)
                }}
            }}

            Text("{g['controls_hint']}")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 6)
        }}
        .padding(36)
        .background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(accent.opacity(0.7), lineWidth: 2)
        )
    }}

    private var overlayTitle: String {{
        switch hud.mode {{
        case .title: return "{g['display'].upper()}"
        case .paused: return "PAUSED"
        case .gameOver: return "GAME OVER"
        case .victory: return "MISSION COMPLETE!"
        case .playing: return ""
        }}
    }}

    private var overlaySubtitle: String {{
        switch hud.mode {{
        case .title: return "{g['subtitle']}\\nOriginal 2026 EMA Arcade Edition for iPad & macOS"
        case .paused: return "Take a breather. Ready to jump back in?"
        case .gameOver: return "Out of lives — insert another coin and try again!"
        case .victory: return "You conquered every stage! Can you beat your high score?"
        case .playing: return ""
        }}
    }}

    private var primaryButtonLabel: String {{
        switch hud.mode {{
        case .title: return "START GAME"
        case .paused: return "RESUME"
        case .gameOver, .victory: return "PLAY AGAIN"
        case .playing: return ""
        }}
    }}

    private func primaryAction() {{
        if hud.mode == .paused {{
            togglePause()
        }} else {{
            startNewGame()
        }}
    }}

    private func startNewGame() {{
        input.resetButtons()
        holder.scene?.startGame()
    }}

    private func togglePause() {{
        guard hud.mode == .playing || hud.mode == .paused else {{ return }}
        holder.scene?.togglePause()
    }}

    private func toggleMute() {{
        hud.muted.toggle()
        SoundEngine.shared.isMuted = hud.muted
    }}

    #if os(iOS)
    private var iPadControlsBar: some View {{
        HStack {{
            // Virtual D-Pad
            VStack(spacing: 6) {{
                touchButton("▲", onChange: {{ input.up = $0 }})
                HStack(spacing: 6) {{
                    touchButton("◀", onChange: {{ input.left = $0 }})
                    touchButton("▼", onChange: {{ input.down = $0 }})
                    touchButton("▶", onChange: {{ input.right = $0 }})
                }}
            }}
            Spacer()
            // Action Buttons
            HStack(spacing: 14) {{
                touchButton("SPEC", wide: true, onChange: {{ input.special = $0 }})
                touchButton("ACT", wide: true, onChange: {{ input.fire = $0 }})
                touchButton("JUMP", wide: true, highlighted: true, onChange: {{ input.jump = $0 }})
            }}
        }}
    }}

    private func touchButton(_ title: String, wide: Bool = false, highlighted: Bool = false, onChange: @escaping (Bool) -> Void) -> some View {{
        Text(title)
            .font(.system(size: wide ? 14 : 18, weight: .black, design: .monospaced))
            .foregroundStyle(highlighted ? .black : .white)
            .frame(width: wide ? 72 : 56, height: 56)
            .background((highlighted ? accent : Color.white.opacity(0.22)), in: RoundedRectangle(cornerRadius: 14))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged {{ _ in onChange(true) }}
                    .onEnded {{ _ in onChange(false) }}
            )
    }}
    #endif
}}
"""

def main():
    for g in GAMES:
        root = os.path.join(BASE_DIR, g["folder"])
        with open(os.path.join(root, "project.yml"), "w") as f:
            f.write(make_project_yml(g))
        with open(os.path.join(root, "Config", "Info.plist"), "w") as f:
            f.write(make_info_plist(g))
        with open(os.path.join(root, "Config", "macOS.entitlements"), "w") as f:
            f.write(MACOS_ENTITLEMENTS)
        with open(os.path.join(root, "Resources", "PrivacyInfo.xcprivacy"), "w") as f:
            f.write(PRIVACY_MANIFEST)
        with open(os.path.join(root, "Sources", "SoundEngine.swift"), "w") as f:
            f.write(SOUND_ENGINE_SWIFT)
        with open(os.path.join(root, "Sources", "InputController.swift"), "w") as f:
            f.write(INPUT_CONTROLLER_SWIFT)
        with open(os.path.join(root, "Sources", f"{g['name']}App.swift"), "w") as f:
            f.write(make_app_swift(g))
        with open(os.path.join(root, "Sources", "ContentView.swift"), "w") as f:
            f.write(make_content_view(g))
        print(f"Scaffolded common project files for {g['folder']}")

if __name__ == "__main__":
    main()
