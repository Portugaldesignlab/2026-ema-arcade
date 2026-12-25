# Privacy Manifest & Export Compliance Guide

## 1. Apple Privacy Manifest (`PrivacyInfo.xcprivacy`)
Every 2026 EMA title ships with `Resources/PrivacyInfo.xcprivacy` bundled directly inside the app target:
- `NSPrivacyTracking`: `false`
- `NSPrivacyTrackingDomains`: `[]`
- `NSPrivacyCollectedDataTypes`: `[]`
- `NSPrivacyAccessedAPITypes`:
  - `NSPrivacyAccessedAPICategoryUserDefaults` — Reason `CA92.1` (access info from same app only, used strictly for persisting the player's local arcade High Score).

## 2. App Store Connect Privacy Nutrition Label
Because zero personal, usage, diagnostic, or device data leaves the user's iPad or Mac:
- Select **"No, we do not collect data from this app"** in App Store Connect → App Privacy.
- Link Privacy Policy URL to `https://ema-2026-arcade.vercel.app/privacy`.

## 3. Export Compliance (`ITSAppUsesNonExemptEncryption`)
All five games set `<key>ITSAppUsesNonExemptEncryption</key><false/>` in `Config/Info.plist`. None of the games perform network calls or custom cryptography, so App Store Connect skips manual encryption review on every build upload.
