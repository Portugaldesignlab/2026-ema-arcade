# 2026 EMA Arcade Collection — iPadOS & macOS

Five original nostalgic arcade & platformer games built natively with **SwiftUI + SpriteKit** for **iPadOS 17+** and **macOS 14+**, complete with Xcode projects, App Store Connect submission packages, automated compliance auditing, reusable agent skills, knowledge base, and a live showcase website deployed on Vercel.

## The 5 Original Games
| # | Game | Folder | Bundle ID | Genre Direction |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Barrel Peak** | `01-barrel-peak/` | `com.emanuelmaia.barrelpeak` | Vertical Foundry Climber (girders, ladders, rolling drums, power hammer) |
| 2 | **Iron Vanguard** | `02-iron-vanguard/` | `com.emanuelmaia.ironvanguard` | Side-Scrolling Run-and-Gun (heavy MG crates, grenades, Iron Walker boss) |
| 3 | **Canopy Climber** | `03-canopy-climber/` | `com.emanuelmaia.canopyclimber` | Jungle Vine & Totem Climber (vines, air-dash, beetles, golden coconuts) |
| 4 | **Steel Trench** | `04-steel-trench/` | `com.emanuelmaia.steeltrench` | Armored Mini-Tank Assault (Iron Beetle tank + eject on foot + Rail-Cannon boss) |
| 5 | **Apex Foundry** | `05-apex-foundry/` | `com.emanuelmaia.apexfoundry` | Hybrid Vertical Run-and-Gun Spire (conveyors, spring pads, EMP, Core Sentinel) |

## Test All 5 Games on macOS Immediately
Pre-built native macOS `.app` bundles are located in `builds/macOS/`:
```bash
open "2026 EMA/builds/macOS/BarrelPeak.app"
open "2026 EMA/builds/macOS/IronVanguard.app"
open "2026 EMA/builds/macOS/CanopyClimber.app"
open "2026 EMA/builds/macOS/SteelTrench.app"
open "2026 EMA/builds/macOS/ApexFoundry.app"
```

## Compliance & App Store Connect
Run the automated Apple App Store compliance auditor:
```bash
python3 "2026 EMA/compliance-audit/run_compliance_check.py"
```
See `compliance-audit/COMPLIANCE_REPORT.md` and `knowledge-base/02-app-store-connect-launch-playbook.md` for full submission steps.
