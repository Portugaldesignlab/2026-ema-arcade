# App Store Connect Launch Playbook (iPadOS & macOS)

Step-by-step release procedure to submit all 5 **2026 EMA** games through App Store Connect.

## Prerequisites
1. **Apple Developer Program Membership** (active Team ID).
2. **Xcode 16+** (verified on Xcode 27.2) signed into your Apple ID (`Xcode > Settings > Accounts`).
3. **Live Support & Privacy URLs** deployed on Vercel (`https://ema-2026-arcade.vercel.app/privacy` and `/support`).

## Step 1 — Register App IDs in Apple Developer Portal
Register these 5 explicit App IDs (enable both iOS/iPadOS and macOS):
1. `com.emanuelmaia.barrelpeak` — Barrel Peak
2. `com.emanuelmaia.ironvanguard` — Iron Vanguard
3. `com.emanuelmaia.canopyclimber` — Canopy Climber
4. `com.emanuelmaia.steeltrench` — Steel Trench
5. `com.emanuelmaia.apexfoundry` — Apex Foundry

## Step 2 — Create App Records in App Store Connect
For each game:
1. Go to **App Store Connect → My Apps → + New App**.
2. Check both **iOS** (iPadOS) and **macOS** platforms.
3. Enter the exact Name, Bundle ID, and SKU from `<game-folder>/AppStoreConnect/metadata.json`.
4. Paste Promotional Text, Description, Keywords, Support URL, Marketing URL, and Privacy Policy URL from `<game-folder>/AppStoreConnect/app-store-listing.md`.
5. Complete **App Privacy**: select **"No, we do not collect data from this app."**
6. Complete **Age Rating** questionnaire (4+ for Barrel Peak & Canopy Climber; 9+ for Iron Vanguard, Steel Trench, Apex Foundry).

## Step 3 — Archive & Upload from Xcode
For each `.xcodeproj`:
1. Open `<GameName>.xcodeproj` in Xcode.
2. Select your **Development Team** under Signing & Capabilities for both `<GameName>_iPadOS` and `<GameName>_macOS` targets.
3. Archive iPadOS: select scheme `<GameName>_iPadOS` → Destination **Any iOS Device (arm64)** → **Product → Archive** → **Distribute App → App Store Connect → Upload**.
4. Archive macOS: select scheme `<GameName>_macOS` → Destination **Any Mac (Apple Silicon, Intel)** → **Product → Archive** → **Distribute App → App Store Connect → Upload**.

## Step 4 — Screenshots & Review Submission
- **iPad Pro (13-inch / 12.9-inch) Landscape:** `2752 × 2064` or `2732 × 2048` PNG/JPEG (3–5 gameplay screenshots).
- **macOS:** `2560 × 1600` or `2880 × 1800` PNG/JPEG (3–5 gameplay screenshots).
- Paste `<game-folder>/AppStoreConnect/review-notes.md` into **App Review Information → Notes**.
- Run `python3 "2026 EMA/compliance-audit/run_compliance_check.py"` to confirm 100% PASS before clicking **Add for Review**.
