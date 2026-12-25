import Combine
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
