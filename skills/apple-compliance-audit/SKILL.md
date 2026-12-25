---
name: apple-compliance-audit
description: Runs automated Apple App Store Review Guidelines checks across iPadOS and macOS Xcode projects, Privacy Manifests, Entitlements, App Icons, Metadata limits, and IP originality.
---

# Apple Compliance Audit Skill

Use this skill to audit all 2026 EMA games before creating App Store Connect archives.

## Checks Enforced
1. **Xcode Project Integrity:** `.xcodeproj` present and buildable for macOS & iPadOS.
2. **Export Compliance:** `ITSAppUsesNonExemptEncryption = false` in `Info.plist`.
3. **macOS App Store Requirements:** `LSApplicationCategoryType = public.app-category.arcade-games` and `com.apple.security.app-sandbox = true`.
4. **iPadOS Requirements:** Landscape orientations declared in `UISupportedInterfaceOrientations~ipad` and `TARGETED_DEVICE_FAMILY = 2`.
5. **Privacy Manifest:** `Resources/PrivacyInfo.xcprivacy` declares `NSPrivacyTracking = false` and `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`).
6. **App Icons:** Universal 1024×1024 iPadOS icon + all 10 macOS iconset PNGs present.
7. **Metadata Limits:** Subtitle ≤ 30 chars, Promotional Text ≤ 170 chars, Keywords ≤ 100 chars.
8. **IP Originality & Private APIs:** Zero third-party trademarks, zero placeholder text, zero private API calls.

## Execution
```bash
python3 "2026 EMA/compliance-audit/run_compliance_check.py"
```
Inspect `2026 EMA/compliance-audit/COMPLIANCE_REPORT.md` and resolve any `FAIL` rows before uploading.
