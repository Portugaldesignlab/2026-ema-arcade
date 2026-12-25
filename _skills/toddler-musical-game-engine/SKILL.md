---
name: toddler-musical-game-engine
description: Architecture and implementation skill for building zero-latency SwiftUI + AVAudioEngine toddler musical plates for iPadOS and macOS.
---

# Toddler Musical Game Engine Skill

Use this skill when building or extending any of the 5 **2026 EMA** SwiftUI musical games.

## Core Architecture
1. **Audio Engine (`MusicalAudioEngine`)**:
   - Singleton `ObservableObject` wrapping `AVAudioEngine` + `AVAudioMixerNode` + `AVAudioUnitDynamicsProcessor` (brickwall limiter).
   - Synthesizes warm, zero-latency polyphonic voices (marimba, kalimba, drums, orchestral tones, celesta) using `AVAudioSourceNode` or bundled `.sf2` / `.caf` acoustic samples.
   - Always snaps melodic pitches to a harmonious pentatonic scale so multi-touch mashing sounds musical.
2. **Interactive Musical Plate (`MusicalPlateView`)**:
   - Responsive `GeometryReader` layout adapting smoothly from iPad 10.9"/13" touchscreens to macOS desktop windows.
   - Spring animations (`Animation.spring(response: 0.28, dampingFraction: 0.55)`) + particle ripples on every note trigger.
   - Multi-touch friendly on iPadOS; mouse + keyboard playable on macOS.
3. **Parental Gate (`ParentalGateView`)**:
   - Spelled-out word math or 3-second long-press + sum gate protecting Settings, Privacy Policy, and Support links.
4. **Spoken Educational Voice**:
   - Uses `AVSpeechSynthesizer` (or pre-recorded warm studio voiceovers) to speak numbers, colors, shapes, animal names, and phonics clearly after a brief musical flourish.
