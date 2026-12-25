---
name: apple-kids-appstore-launch
description: Audit, package, and submit 2026 EMA toddler musical games (iPadOS + macOS) to App Store Connect under Apple's Kids Category (Guideline 1.3).
---

# Apple Kids App Store Launch Skill

Use this skill whenever preparing, auditing, or submitting any of the 5 **2026 EMA** iPadOS/macOS games to App Store Connect.

## Step 1: Guideline 1.3 Kids Compliance Audit
Verify all items before archiving:
1. **No Third-Party SDKs**: Inspect `Package.swift` / Xcode dependencies to confirm zero ad networks, zero third-party analytics, and zero tracking frameworks.
2. **Parental Gate Coverage**: Confirm every external URL (`privacy`, `support`, `website`), settings sheet, and purchase/restore action is wrapped in `ParentalGateView`.
3. **Offline First**: Confirm the app makes zero network calls during normal toddler gameplay.
4. **App Privacy**: Confirm `PrivacyInfo.xcprivacy` declares `NSPrivacyTracking = false` and empty `NSPrivacyCollectedDataTypes`.

## Step 2: Universal Multiplatform Verification (iPadOS + macOS)
1. Confirm `Info.plist` supports iPad orientations and macOS Apple Silicon + Intel universal binary.
2. Confirm `AVAudioSession` uses `.playback` category on iPadOS so instruments play regardless of the hardware mute switch.
3. Confirm keyboard shortcuts and pointer hover states work cleanly on macOS.

## Step 3: Metadata & Screenshot Package
Verify `<game>/AppStoreAssets/` contains:
- `AppIcon-1024.png` (no alpha channel)
- `plate-hero.png` (rendered musical plate)
- iPad 13" landscape screenshots (`2752x2064`)
- macOS screenshots (`2880x1800`)
- `metadata.json` with Name (<=30 chars), Subtitle (<=30 chars), Keywords (<=100 chars), Description, Privacy URL, Support URL.

## Step 4: Archive & Upload to TestFlight
Run `xcodebuild archive` for both `generic/platform=iOS` and `generic/platform=macOS`, export with App Store distribution profile, and upload via `xcrun altool` or Xcode Organizer to App Store Connect.
