---
name: app-store-launch
description: End-to-end workflow for preparing, building, verifying, and submitting 2026 EMA iPadOS and macOS games to App Store Connect.
---

# App Store Launch Skill (iPadOS & macOS)

Use this skill whenever preparing one or more 2026 EMA games for TestFlight or App Store Connect submission.

## Procedure

1. **Regenerate Xcode Projects (if `project.yml` changed):**
   ```bash
   xcodegen generate --spec "2026 EMA/<game-folder>/project.yml" --project "2026 EMA/<game-folder>"
   ```
2. **Verify macOS & iPadOS Compilation:**
   - macOS: `xcodebuild -project <Game>.xcodeproj -scheme <Game>_macOS -configuration Release build`
   - iPadOS: `xcodebuild -project <Game>.xcodeproj -scheme <Game>_iPadOS -sdk iphonesimulator -configuration Release CODE_SIGNING_ALLOWED=NO build`
3. **Run Automated Compliance Audit:**
   ```bash
   python3 "2026 EMA/compliance-audit/run_compliance_check.py"
   ```
   Confirm `100% PASS` in `2026 EMA/compliance-audit/COMPLIANCE_REPORT.md`.
4. **Verify Live URLs:**
   Confirm `https://ema-2026-arcade.vercel.app/privacy` and `/support` return HTTP 200 before submitting to App Review.
5. **Archive & Upload:**
   Follow `2026 EMA/knowledge-base/02-app-store-connect-launch-playbook.md` to archive and upload both iPadOS and macOS builds to App Store Connect.
