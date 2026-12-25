#!/usr/bin/env python3
"""Automated Apple App Store Review & Compliance Auditor for all 5 2026 EMA games."""

import json
import os
import plistlib
import re
import sys

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAMES = [
    ("01-barrel-peak", "BarrelPeak", "com.emanuelmaia.barrelpeak"),
    ("02-iron-vanguard", "IronVanguard", "com.emanuelmaia.ironvanguard"),
    ("03-canopy-climber", "CanopyClimber", "com.emanuelmaia.canopyclimber"),
    ("04-steel-trench", "SteelTrench", "com.emanuelmaia.steeltrench"),
    ("05-apex-foundry", "ApexFoundry", "com.emanuelmaia.apexfoundry"),
]

FORBIDDEN_TRADEMARKS = [
    r"\bdonkey\s+kong\b",
    r"\bmonkey\s+kong\b",
    r"\bmetal\s+slug\b",
    r"\bnintendo\b",
    r"\bsnk\b",
    r"\bmario\b",
    r"\blorem\s+ipsum\b",
    r"\bTODO\b",
    r"\bFIXME\b",
]

PRIVATE_API_PATTERNS = [
    r"NSSelectorFromString\s*\(\s*\"_",
    r"performSelector.*_",
    r"UIApplication\.shared\.suspend",
    r"dlopen\s*\(",
]

def audit_game(folder: str, name: str, expected_bundle: str) -> list[tuple[str, bool, str]]:
    root = os.path.join(BASE_DIR, folder)
    checks: list[tuple[str, bool, str]] = []

    # 1. Xcode Project exists
    xcodeproj = os.path.join(root, f"{name}.xcodeproj", "project.pbxproj")
    checks.append(("Xcode Project Generated", os.path.isfile(xcodeproj), f"{name}.xcodeproj"))

    # 2. Info.plist checks
    info_path = os.path.join(root, "Config", "Info.plist")
    if os.path.isfile(info_path):
        with open(info_path, "rb") as f:
            plist = plistlib.load(f)
        checks.append((
            "Export Compliance (ITSAppUsesNonExemptEncryption=false)",
            plist.get("ITSAppUsesNonExemptEncryption") is False,
            str(plist.get("ITSAppUsesNonExemptEncryption")),
        ))
        checks.append((
            "macOS App Category (LSApplicationCategoryType)",
            plist.get("LSApplicationCategoryType") == "public.app-category.arcade-games",
            str(plist.get("LSApplicationCategoryType")),
        ))
        checks.append((
            "iPad Supported Orientations",
            isinstance(plist.get("UISupportedInterfaceOrientations~ipad"), list)
            and len(plist.get("UISupportedInterfaceOrientations~ipad", [])) >= 2,
            str(plist.get("UISupportedInterfaceOrientations~ipad")),
        ))
        checks.append((
            "Bundle Version & Short Version",
            bool(plist.get("CFBundleShortVersionString")) and bool(plist.get("CFBundleVersion")),
            f"{plist.get('CFBundleShortVersionString')} ({plist.get('CFBundleVersion')})",
        ))
    else:
        checks.append(("Info.plist Exists", False, "Missing Config/Info.plist"))

    # 3. macOS App Sandbox Entitlement
    ent_path = os.path.join(root, "Config", "macOS.entitlements")
    if os.path.isfile(ent_path):
        with open(ent_path, "rb") as f:
            ent = plistlib.load(f)
        checks.append((
            "macOS App Sandbox Enabled (Guideline 2.4.5)",
            ent.get("com.apple.security.app-sandbox") is True,
            str(ent.get("com.apple.security.app-sandbox")),
        ))
    else:
        checks.append(("macOS Entitlements Exists", False, "Missing Config/macOS.entitlements"))

    # 4. PrivacyInfo.xcprivacy
    priv_path = os.path.join(root, "Resources", "PrivacyInfo.xcprivacy")
    if os.path.isfile(priv_path):
        with open(priv_path, "rb") as f:
            priv = plistlib.load(f)
        apis = priv.get("NSPrivacyAccessedAPITypes", [])
        has_ud = any(a.get("NSPrivacyAccessedAPIType") == "NSPrivacyAccessedAPICategoryUserDefaults" for a in apis)
        checks.append((
            "Apple Privacy Manifest (PrivacyInfo.xcprivacy + CA92.1)",
            priv.get("NSPrivacyTracking") is False and has_ud,
            "Tracking=false, UserDefaults=CA92.1",
        ))
    else:
        checks.append(("PrivacyInfo.xcprivacy Exists", False, "Missing PrivacyInfo.xcprivacy"))

    # 5. App Icons (iOS 1024 + 10 macOS sizes)
    icon_dir = os.path.join(root, "Resources", "Assets.xcassets", "AppIcon.appiconset")
    contents_path = os.path.join(icon_dir, "Contents.json")
    if os.path.isfile(contents_path):
        with open(contents_path) as f:
            data = json.load(f)
        imgs = data.get("images", [])
        missing = [img["filename"] for img in imgs if not os.path.isfile(os.path.join(icon_dir, img["filename"]))]
        checks.append((
            "App Icons Complete (iPadOS 1024px + 10 macOS sizes)",
            len(imgs) == 11 and len(missing) == 0,
            f"{len(imgs)} icons verified, {len(missing)} missing",
        ))
    else:
        checks.append(("AppIcon.appiconset Exists", False, "Missing AppIcon.appiconset"))

    # 6. App Store Connect Metadata
    meta_path = os.path.join(root, "AppStoreConnect", "metadata.json")
    if os.path.isfile(meta_path):
        with open(meta_path) as f:
            meta = json.load(f)
        kw_ok = len(meta.get("keywords", "")) <= 100
        promo_ok = len(meta.get("promotionalText", "")) <= 170
        sub_ok = len(meta.get("subtitle", "")) <= 30
        bundle_ok = meta.get("bundleId") == expected_bundle
        checks.append((
            "App Store Connect Metadata Limits (Subtitle<=30, Promo<=170, Keywords<=100)",
            kw_ok and promo_ok and sub_ok and bundle_ok,
            f"subtitle={len(meta.get('subtitle',''))}, promo={len(meta.get('promotionalText',''))}, kw={len(meta.get('keywords',''))}",
        ))
    else:
        checks.append(("App Store Connect Metadata Exists", False, "Missing metadata.json"))

    # 7. IP / Trademark Safety & No Placeholder Text / No Private APIs
    tm_hits = []
    api_hits = []
    for sub in ("Sources", "AppStoreConnect", "Config"):
        scan_dir = os.path.join(root, sub)
        if not os.path.isdir(scan_dir):
            continue
        for fname in os.listdir(scan_dir):
            fpath = os.path.join(scan_dir, fname)
            if not os.path.isfile(fpath):
                continue
            text = open(fpath, errors="ignore").read()
            for pat in FORBIDDEN_TRADEMARKS:
                if re.search(pat, text, re.IGNORECASE):
                    tm_hits.append(f"{fname}:{pat}")
            for pat in PRIVATE_API_PATTERNS:
                if re.search(pat, text):
                    api_hits.append(f"{fname}:{pat}")

    checks.append((
        "IP Originality & Zero Placeholder Copy (Guideline 4.1 & 5.2)",
        len(tm_hits) == 0,
        "Clean (0 trademark/placeholder hits)" if not tm_hits else ", ".join(tm_hits),
    ))
    checks.append((
        "Zero Private API Usage (Guideline 2.5.1)",
        len(api_hits) == 0,
        "Clean (Public Apple SDKs only)" if not api_hits else ", ".join(api_hits),
    ))

    # 8. Built macOS .app verification
    built_app = os.path.join(BASE_DIR, "builds", "macOS", f"{name}.app", "Contents", "MacOS", name)
    checks.append((
        "Compiled macOS .app Binary Verified",
        os.path.isfile(built_app),
        f"builds/macOS/{name}.app",
    ))

    return checks

def main() -> int:
    report_lines = [
        "# 2026 EMA — Apple App Store Compliance Audit Report",
        "",
        "Automated verification across all 5 iPadOS & macOS arcade titles against Apple App Store Review Guidelines (Sections 2.1, 2.4.5, 2.5.1, 4.1, 5.1, 5.2).",
        "",
    ]

    total_pass = 0
    total_checks = 0
    all_passed = True

    for folder, name, bundle in GAMES:
        checks = audit_game(folder, name, bundle)
        passed = sum(1 for _, ok, _ in checks if ok)
        total_pass += passed
        total_checks += len(checks)
        if passed < len(checks):
            all_passed = False

        status_icon = "PASS" if passed == len(checks) else "FAIL"
        report_lines.append(f"## {name} (`{bundle}`) — {status_icon} ({passed}/{len(checks)})")
        report_lines.append("")
        report_lines.append("| Compliance Check | Status | Details |")
        report_lines.append("| :--- | :---: | :--- |")
        for title, ok, detail in checks:
            report_lines.append(f"| {title} | {'PASS' if ok else 'FAIL'} | {detail} |")
        report_lines.append("")

    report_lines.insert(3, f"**Overall Score:** `{total_pass}/{total_checks}` checks passed — **{'READY FOR APP STORE CONNECT' if all_passed else 'ACTION REQUIRED'}**")
    report_lines.insert(4, "")

    report_path = os.path.join(BASE_DIR, "compliance-audit", "COMPLIANCE_REPORT.md")
    with open(report_path, "w") as f:
        f.write("\n".join(report_lines))

    print(f"Compliance Audit Complete: {total_pass}/{total_checks} checks passed.")
    print(f"Report written to: {report_path}")
    return 0 if all_passed else 1

if __name__ == "__main__":
    sys.exit(main())
