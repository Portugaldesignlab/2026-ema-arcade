# Apple App Store Review Guidelines — 2026 EMA Arcade Reference

This knowledge base document maps the key Apple App Store Review Guidelines to all five 2026 EMA iPadOS & macOS titles (`Barrel Peak`, `Iron Vanguard`, `Canopy Climber`, `Steel Trench`, `Apex Foundry`).

## 1. Safety & Content (Section 1)
- **Age Ratings:**
  - `Barrel Peak` & `Canopy Climber`: **4+** (no realistic violence, cartoon arcade hazard dodging).
  - `Iron Vanguard`, `Steel Trench`, `Apex Foundry`: **9+** (Infrequent/Mild Cartoon or Fantasy Violence — retro arcade lasers/projectiles against robots/tanks/troopers).
- **No User-Generated Content / Chat:** Single-player offline arcade titles require zero moderation pipelines.

## 2. Performance & Completeness (Section 2)
- **2.1 App Completeness:** Every game launches directly to an interactive Title Screen, plays 3 full escalating stages with win/loss states, pause/resume, audio mute, and local high-score persistence. Zero "Coming Soon", placeholder text, or dead buttons.
- **2.4.1 / 2.4.5 iPad & macOS Hardware Compatibility:**
  - **iPadOS:** Native `TARGETED_DEVICE_FAMILY = 2`, landscape orientations (`LandscapeLeft`, `LandscapeRight`), full-screen arcade layout (`UIRequiresFullScreen = true`), on-screen tactile touch controls + `GCController` support.
  - **macOS:** Native AppKit/SwiftUI windowing (`minWidth: 960, minHeight: 600`), **App Sandbox enabled** (`com.apple.security.app-sandbox = true`), `LSApplicationCategoryType = public.app-category.arcade-games`, full keyboard (`Arrows`/`WASD`/`Space`/`Z`/`X`/`P`/`R`) + `GCController` support.
- **2.5.1 Public APIs Only:** Uses only Apple first-party frameworks (`SwiftUI`, `SpriteKit`, `AVFoundation`, `GameController`, `Combine`). Zero private APIs or dynamic code loading.

## 3. Business (Section 3)
- Zero third-party payment links, zero hidden subscriptions, zero ad SDKs. Suitable for either Free release or Paid Premium App Store tier.

## 4. Design & Originality (Section 4)
- **4.1 Copycats:** All 5 titles feature 100% original names, bespoke procedural pixel-art icons, custom SpriteKit visuals, synthesized chiptune audio, and original stage mechanics. Zero Nintendo or SNK trademarks or copyrighted assets.
- **4.2 Minimum Functionality:** Each game is a standalone native Swift/SpriteKit binary (not a web wrapper) with dedicated mechanics, bosses, power-ups, and multi-stage progression.

## 5. Legal, Privacy & Export Compliance (Section 5)
- **5.1.1 Privacy Policy:** Live Privacy Policy hosted at `https://ema-2026-arcade.vercel.app/privacy`.
- **5.1.2 Privacy Manifest (`PrivacyInfo.xcprivacy`):** Bundled in every app target declaring `NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []`, and `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1` (local high-score storage).
- **Export Compliance:** `ITSAppUsesNonExemptEncryption = false` set in `Info.plist` for every target, exempting from BIS encryption documentation.
- **5.2 Intellectual Property:** Verified clean by `compliance-audit/run_compliance_check.py`.
