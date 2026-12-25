# iPadOS & macOS Universal Arcade Engineering Checklist

## Architecture
- **Shared SwiftUI + SpriteKit Core:** Identical `GameScene.swift`, `SoundEngine.swift`, `InputController.swift`, and `ContentView.swift` compiled for both `iPadOS 17+` and `macOS 14+`.
- **Zero External Dependencies:** Pure Apple SDKs (`SwiftUI`, `SpriteKit`, `AVFoundation`, `GameController`, `Combine`) keep app binaries under 2 MB and eliminate third-party SDK privacy/signing issues.

## Input Parity Matrix
| Control | macOS Keyboard | iPadOS Touch | Game Controller (MFi / PS / Xbox) |
| :--- | :--- | :--- | :--- |
| Move / Climb | Arrow Keys or `W A S D` | On-screen Arcade D-Pad | D-Pad or Left Thumbstick |
| Jump / Leap | `Space` | `JUMP` Button | Button A / Cross |
| Fire / Action / Dash | `Z`, `J`, `F`, or `Enter` | `ACT` Button | Button X / Square |
| Grenade / Cannon / EMP | `X`, `K`, or `G` | `SPEC` Button | Button B / Circle |
| Eject / Board Tank | `E` | `ACT` / Controller Y | Button Y / Triangle |
| Pause / Resume | `P` or `Esc` | Top-right Pause Icon | Menu Button |
| Instant Restart | `R` | Overlay Button | — |

## Pre-Submission QA Checklist
- [ ] Launch `.app` on macOS and verify immediate keyboard focus without clicking inside the canvas.
- [ ] Verify audio mute toggle silences all `AVAudioEngine` sound effects immediately.
- [ ] Verify high score persists after quitting and relaunching the app.
- [ ] Verify Pause (`P` / `Esc`) freezes physics and resumes cleanly without delta-time jumps.
- [ ] Verify iPad Simulator landscape layout keeps HUD and touch controls unobstructed.
