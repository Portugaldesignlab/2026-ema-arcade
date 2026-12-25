# 2026 EMA — App Store Connect & Kids Category Launch Playbook (iPadOS + macOS)

This knowledge base is the single source of truth for shipping all 5 **2026 EMA** toddler musical games to the **Apple App Store** for **iPadOS** and **macOS** via **App Store Connect**.

---

## 1. Studio Identifiers & Universal Purchase Setup

All 5 apps ship as **Universal Purchases** (one App Store record covers both **iPadOS** and **macOS** — buy/download once, play on both iPad and Mac).

| # | Folder | App Name | Bundle ID | Age Band | Primary Category |
|---|---|---|---|---|---|
| 1 | `01-number-marimba` | Number Marimba | `com.ema2026.numbermarimba` | Ages 5 & Under | Kids / Education / Music |
| 2 | `02-color-kalimba-garden` | Color Kalimba Garden | `com.ema2026.colorkalimbagarden` | Ages 5 & Under | Kids / Education / Music |
| 3 | `03-shape-drum-workshop` | Shape Drum Workshop | `com.ema2026.shapedrumworkshop` | Ages 5 & Under | Kids / Education / Music |
| 4 | `04-animal-orchestra-pond` | Animal Orchestra Pond | `com.ema2026.animalorchestrapond` | Ages 5 & Under | Kids / Education / Music |
| 5 | `05-alphabet-cloud-synth` | Alphabet Cloud Synth | `com.ema2026.alphabetcloudsynth` | Ages 5 & Under | Kids / Education / Music |

> **App Bundle Opportunity**: Once all 5 apps are live, create an **App Store App Bundle** ("EMA Musical Play Complete Collection") in App Store Connect to sell all 5 together at a discounted bundle price.

---

## 2. Mandatory App Review Guideline 1.3 (Kids Category) Compliance

Apple strictly reviews every app in the **Kids Category** (Ages 5 & Under). Violating any rule below results in immediate rejection:

1. **Zero Data Collection ("Data Not Collected")**:
   - Do **not** include third-party analytics SDKs (no Firebase Analytics, no Mixpanel, no Amplitude, no Facebook SDK).
   - Do **not** include third-party advertising networks or IDFA (`NSUserTrackingUsageDescription` must NOT be requested).
   - Store all local preferences (volume, selected mode, progress) exclusively in on-device `UserDefaults` or local `SwiftData` with no PII.
   - In App Store Connect → **App Privacy**, select **"No, we do not collect data from this app."**

2. **Mandatory Parental Gate**:
   - Every single exit from the app — Privacy Policy link, Support URL, App Store "More by 2026 EMA" links, Parent Settings, and any In-App Purchase or Restore button — **MUST** be behind a Parental Gate.
   - **Approved Gate Pattern**: Adult-level randomized math challenge (e.g., *"Hold for 3 seconds, then enter: 7 + 5 = ?"* or *"Tap the numbers in order: Eight, Three, Nine"* spelled out in words so pre-readers cannot guess).
   - Never use a simple "Are you a parent? Yes/No" button — Apple rejects those.

3. **Age Rating & Made for Kids**:
   - Age Rating Questionnaire: Answer **None** to all violence, profanity, gambling, mature themes, and unrestricted web access → yields **4+**.
   - Opt into **Kids Category → Ages 5 & Under**.
   - Publish a dedicated, COPPA & GDPR-K compliant **Privacy Policy URL** (hosted on our Vercel showcase site at `/privacy`) and **Support URL** (`/support`).

4. **Zero-Friction Offline Play**:
   - All 5 games must function 100% offline with zero account creation, zero login screens, and zero required internet access.

---

## 3. Technical Targets: iPadOS 17+ & macOS 14+ (Multiplatform SwiftUI)

- **Xcode Project Type**: Multiplatform App (`iPadOS` + `macOS` native SwiftUI, or Mac Catalyst if sharing UIKit-heavy views — native Multiplatform SwiftUI is preferred for best macOS menu bar, window resizing, and Apple Silicon performance).
- **Audio Engine**: `AVAudioEngine` with `AVAudioUnitSampler` / procedural `AVAudioSourceNode` + `AVAudioUnitDynamicsProcessor` limiter so toddler taps never clip or distort.
- **Audio Session (iPadOS)**:
  - Set `AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])` so sound plays even if the iPad silent switch is toggled on (standard expectation for musical instruments).
- **Multi-Touch & Motor Accessibility**:
  - Minimum interactive target size: `64 × 64 pt` (ideally `88–120 pt` for ages 1.5–3).
  - Support simultaneous multi-touch chords on iPad AND mouse click / keyboard keys (`1–0`, `A–Z`, spacebar) on macOS.
  - Disable accidental system gestures where appropriate (`preferredScreenEdgesDeferringSystemGestures = .all` on iPad).

---

## 4. App Store Connect Submission Assets Checklist

For **each** of the 5 apps, prepare inside `<game-folder>/AppStoreAssets/`:

- **App Icon**: `1024 × 1024 px` PNG (sRGB, no alpha channel, no rounded corners — Apple applies the mask).
- **iPad Screenshots** (required for iPadOS):
  - **13-inch iPad Pro**: `2752 × 2064 px` (landscape) or `2064 × 2752 px` (portrait) — 3 to 10 screenshots.
  - **12.9-inch iPad Pro (2nd/6th gen)**: `2732 × 2048 px` (landscape).
- **macOS Screenshots** (required for macOS):
  - `2880 × 1800 px` or `1280 × 800 px` (16:10 aspect ratio) — 3 to 10 screenshots.
- **Metadata**:
  - App Name (≤ 30 chars)
  - Subtitle (≤ 30 chars)
  - Promotional Text (≤ 170 chars)
  - Description (≤ 4,000 chars — emphasize sensory benefits, Montessori pedagogy, zero ads, offline safe)
  - Keywords (≤ 100 chars, comma-separated, no spaces after commas)
  - Privacy Policy URL: `https://<your-vercel-domain>/privacy`
  - Support URL: `https://<your-vercel-domain>/support`
  - Marketing URL: `https://<your-vercel-domain>`

---

## 5. Build, TestFlight & Release Pipeline

```bash
# 1. Verify Xcode signing & archive for iPadOS
xcodebuild -scheme NumberMarimba -destination 'generic/platform=iOS' \
  -archivePath build/NumberMarimba-iOS.xcarchive archive

# 2. Archive for macOS
xcodebuild -scheme NumberMarimba -destination 'generic/platform=macOS' \
  -archivePath build/NumberMarimba-macOS.xcarchive archive

# 3. Export & upload to App Store Connect (TestFlight)
xcodebuild -exportArchive \
  -archivePath build/NumberMarimba-iOS.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/export-iOS
```

### Pre-Submission QA Gate
- [ ] Tested on physical iPad (multi-touch chords, silent switch ON, orientation lock/rotation).
- [ ] Tested on macOS (window resize, keyboard play, trackpad click, VoiceOver).
- [ ] Parental Gate verified on every external link and settings button.
- [ ] Airplane Mode test: 100% playable offline with zero error dialogs.
- [ ] TestFlight build tested by at least 2 parents/toddlers before clicking **Submit for Review**.
