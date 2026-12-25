#!/usr/bin/env python3
"""Generate complete App Store Connect metadata, listings, and review notes for all 5 2026 EMA games."""

import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SITE_URL = "https://ema-2026-arcade.vercel.app"

GAMES = [
    {
        "folder": "01-barrel-peak",
        "name": "Barrel Peak",
        "subtitle": "Retro Foundry Vertical Climber",
        "bundle": "com.emanuelmaia.barrelpeak",
        "slug": "barrel-peak",
        "age_rating": "4+",
        "price_tier": "Free (or $2.99 Premium Arcade)",
        "primary_cat": "Games > Arcade",
        "secondary_cat": "Games > Action",
        "promo": "Climb steel girders, dodge rolling oil drums, grab the Power Hammer, and rescue the golden canary across 3 escalating foundry stages!",
        "keywords": "arcade,platformer,retro,climber,foundry,barrels,ladders,ipad,macos,controller,offline,pixel",
        "description": (
            "Barrel Peak is a pure, skill-driven vertical arcade platformer crafted natively for iPad and macOS.\n\n"
            "Ascend slanted steel girders and cyan foundry ladders while the Goliath Automaton hurls rolling oil drums down the tower. "
            "Time your jumps for +100 leap bonuses, grab the glowing Power Hammer to smash drums into sparks, and reach the Mechanical Canary at the summit!\n\n"
            "FEATURES:\n"
            "• 3 Escalating Foundry Stages with steeper girders and faster barrel storms\n"
            "• Native 60 FPS SpriteKit gameplay with procedural chiptune audio\n"
            "• Full Keyboard, Game Controller (MFi / PlayStation / Xbox), and iPad Touch Arcade Pad support\n"
            "• 100% Offline — zero ads, zero tracking, zero data collection\n"
            "• Local High Score persistence"
        ),
        "controls": "Keyboard: Arrow Keys or WASD to move/climb, Space to Jump, P/Esc to Pause, R to Restart. iPad: On-screen arcade D-pad and action buttons. Controllers: Standard Extended Gamepad supported.",
    },
    {
        "folder": "02-iron-vanguard",
        "name": "Iron Vanguard",
        "subtitle": "Classic Run-and-Gun Arcade",
        "bundle": "com.emanuelmaia.ironvanguard",
        "slug": "iron-vanguard",
        "age_rating": "9+ (Infrequent/Mild Cartoon or Fantasy Violence)",
        "price_tier": "Free (or $2.99 Premium Arcade)",
        "primary_cat": "Games > Action",
        "secondary_cat": "Games > Arcade",
        "promo": "Lock and load! Blast through desert trenches, grab Heavy Machine Gun crates, toss arc grenades, and topple the Iron Walker Boss!",
        "keywords": "run and gun,shooter,arcade,retro,action,side scroller,boss,ipad,macos,controller,offline",
        "description": (
            "Iron Vanguard delivers relentless side-scrolling run-and-gun action built natively for iPad and macOS.\n\n"
            "Advance across war-torn desert trenches and industrial strongholds, collect Heavy Machine Gun supply crates, "
            "lob arc grenades over enemy lines, and dismantle the colossal Iron Walker at the end of every sector.\n\n"
            "FEATURES:\n"
            "• 3 Intense Combat Sectors culminating in multi-pattern Iron Walker boss battles\n"
            "• Rapid-fire weapon pickups, directional aiming, and arc grenades\n"
            "• Procedural retro sound effects & particle explosions at 60 FPS\n"
            "• Keyboard, Game Controller, and iPad Touch Controls\n"
            "• 100% Offline — no ads, no trackers, no IAPs"
        ),
        "controls": "Keyboard: Arrow Keys or WASD to move & aim up, Space to Jump, Z/J to Fire, X/K for Grenade, P/Esc to Pause. iPad: On-screen arcade pad. Controllers supported.",
    },
    {
        "folder": "03-canopy-climber",
        "name": "Canopy Climber",
        "subtitle": "Jungle Vine & Totem Arcade",
        "bundle": "com.emanuelmaia.canopyclimber",
        "slug": "canopy-climber",
        "age_rating": "4+",
        "price_tier": "Free (or $2.99 Premium Arcade)",
        "primary_cat": "Games > Arcade",
        "secondary_cat": "Games > Family",
        "promo": "Swing across jungle vines, dash past snapping beetles, collect golden coconuts, and claim the Sun Idol Shrine!",
        "keywords": "jungle,vine,climber,platformer,arcade,retro,totem,family,ipad,macos,offline",
        "description": (
            "Canopy Climber is an energetic treetop vine-climbing arcade platformer designed for iPad and macOS.\n\n"
            "Scale towering jungle vines, leap across ancient wooden totems, dodge patrolling beetles and falling spiky pods, "
            "and use your air-dash to reach hidden golden coconuts on your way to the Sun Idol Shrine.\n\n"
            "FEATURES:\n"
            "• 3 Lush Treetop Temples with increasing speed and vertical hazards\n"
            "• Fluid vine-climbing, leap-off momentum, and mid-air dash\n"
            "• Crisp procedural retro visuals and chiptune audio\n"
            "• Keyboard, Game Controller, and iPad Touch Arcade Controls\n"
            "• Privacy-first: zero analytics, zero ads, works completely offline"
        ),
        "controls": "Keyboard: Arrow Keys or WASD to move & climb vines, Space to Leap, Z/J to Dash, P/Esc to Pause. iPad: On-screen touch controls. Controllers supported.",
    },
    {
        "folder": "04-steel-trench",
        "name": "Steel Trench",
        "subtitle": "Armored Mini-Tank Assault",
        "bundle": "com.emanuelmaia.steeltrench",
        "slug": "steel-trench",
        "age_rating": "9+ (Infrequent/Mild Cartoon or Fantasy Violence)",
        "price_tier": "Free (or $2.99 Premium Arcade)",
        "primary_cat": "Games > Action",
        "secondary_cat": "Games > Arcade",
        "promo": "Pilot the nimble Iron Beetle mini-tank or eject on foot to rescue captive engineers and demolish the Rail-Cannon Boss Train!",
        "keywords": "tank,arcade,action,retro,mech,shooter,bunker,boss,ipad,macos,controller,offline",
        "description": (
            "Steel Trench puts you in the cockpit of the Iron Beetle — an agile, jumping mini-tank armed with a Vulcan turret and heavy arc cannon.\n\n"
            "Storm subterranean artillery trenches, rescue captive engineers for bonus shells and armor repairs, eject on foot with a single button for nimble dodging, "
            "and face the armored Rail-Cannon Train at the end of every trench!\n\n"
            "FEATURES:\n"
            "• Unique Tank + On-Foot Eject/Board gameplay mechanic\n"
            "• 3 Armored Trench Stages with Gun Bunkers, Scout Drones, and Rail-Cannon Boss Trains\n"
            "• 60 FPS SpriteKit engine with synthesized arcade audio\n"
            "• Full Keyboard, Controller, and iPad Touch Arcade Pad support\n"
            "• Zero ads, zero tracking, 100% offline"
        ),
        "controls": "Keyboard: Arrows/WASD to drive/move, Space to Hop/Jump, Z/J for Vulcan Fire, X/K for Heavy Cannon, E to Eject/Board Tank, P/Esc to Pause.",
    },
    {
        "folder": "05-apex-foundry",
        "name": "Apex Foundry",
        "subtitle": "Vertical Run-and-Gun Spire",
        "bundle": "com.emanuelmaia.apexfoundry",
        "slug": "apex-foundry",
        "age_rating": "9+ (Infrequent/Mild Cartoon or Fantasy Violence)",
        "price_tier": "Free (or $2.99 Premium Arcade)",
        "primary_cat": "Games > Arcade",
        "secondary_cat": "Games > Action",
        "promo": "Conveyor girders meet plasma firepower! Climb the neon clockwork spire, launch off spring pads, and shatter the Core Sentinel!",
        "keywords": "arcade,platformer,shooter,vertical,retro,cyber,foundry,boss,ipad,macos,offline",
        "description": (
            "Apex Foundry fuses vertical tower climbing with high-energy run-and-gun combat, built natively for iPad and macOS.\n\n"
            "Battle your way upward across moving conveyor decks, bounce off high-velocity spring pads, unleash Overdrive EMP shockwaves against hovering drone swarms, "
            "and destroy the Core Sentinel guarding the spire crown.\n\n"
            "FEATURES:\n"
            "• Hybrid vertical platforming + plasma run-and-gun combat\n"
            "• Moving conveyor girders, spring pads, and Overdrive EMP shockwave special\n"
            "• 3 Escalating Clockwork Spire Floors\n"
            "• Keyboard, Game Controller, and iPad Touch Arcade Pad support\n"
            "• 100% Offline, privacy-first, no ads or in-app purchases"
        ),
        "controls": "Keyboard: Arrows/WASD to move & climb, Space to Jump, Z/J for Plasma Rifle, X/K for Overdrive EMP, P/Esc to Pause.",
    },
]

def main():
    for g in GAMES:
        out_dir = os.path.join(BASE_DIR, g["folder"], "AppStoreConnect")
        os.makedirs(out_dir, exist_ok=True)

        meta = {
            "appName": g["name"],
            "subtitle": g["subtitle"],
            "bundleId": g["bundle"],
            "sku": f"EMA2026-{g['slug'].upper()}",
            "version": "1.0.0",
            "buildNumber": "1",
            "platforms": ["iPadOS 17.0+", "macOS 14.0+"],
            "primaryCategory": g["primary_cat"],
            "secondaryCategory": g["secondary_cat"],
            "ageRating": g["age_rating"],
            "priceTier": g["price_tier"],
            "promotionalText": g["promo"],
            "keywords": g["keywords"],
            "description": g["description"],
            "urls": {
                "marketingUrl": f"{SITE_URL}/games/{g['slug']}",
                "supportUrl": f"{SITE_URL}/support",
                "privacyPolicyUrl": f"{SITE_URL}/privacy",
            },
            "appPrivacy": {
                "dataNotCollected": True,
                "tracking": False,
                "accessedApiCategories": ["NSPrivacyAccessedAPICategoryUserDefaults (CA92.1 - Local High Scores)"],
            },
            "exportCompliance": {
                "usesEncryption": False,
                "itsAppUsesNonExemptEncryption": False,
            },
            "copyright": "2026 EMA Studio",
        }

        with open(os.path.join(out_dir, "metadata.json"), "w") as f:
            json.dump(meta, f, indent=2)

        listing_md = f"""# App Store Connect Listing — {g['name']}

- **App Name:** {g['name']}
- **Subtitle:** {g['subtitle']}
- **Bundle ID:** `{g['bundle']}`
- **SKU:** `{meta['sku']}`
- **Platforms:** iPadOS 17.0+ & macOS 14.0+
- **Primary Category:** {g['primary_cat']}
- **Secondary Category:** {g['secondary_cat']}
- **Age Rating:** {g['age_rating']}
- **Copyright:** © 2026 EMA Studio

## URLs (Live on Vercel Showcase)
- **Marketing URL:** {meta['urls']['marketingUrl']}
- **Support URL:** {meta['urls']['supportUrl']}
- **Privacy Policy URL:** {meta['urls']['privacyPolicyUrl']}

## Promotional Text (170 chars max)
{g['promo']}

## Keywords (100 chars max)
`{g['keywords']}`

## Description
{g['description']}

## App Privacy Nutrition Label
- **Data Not Collected:** Yes (0 data types collected, 0 third-party SDKs, 0 tracking)
- **Privacy Manifest (`PrivacyInfo.xcprivacy`):** Included, declaring `UserDefaults` (`CA92.1`) solely for local high-score storage.

## Export Compliance
- `ITSAppUsesNonExemptEncryption` = `NO` (Game uses no encryption or networking).
"""
        with open(os.path.join(out_dir, "app-store-listing.md"), "w") as f:
            f.write(listing_md)

        review_md = f"""# App Review Information — {g['name']}

- **Sign-in Required:** No (100% offline single-player arcade game; no account needed)
- **In-App Purchases / Subscriptions:** None
- **Network Access:** None required

## Reviewer Testing Instructions
1. Launch **{g['name']}** on iPad or macOS.
2. Click **START GAME** on the title overlay.
3. Controls:
   - {g['controls']}
4. Test pausing via the top-right Pause button (or `P`/`Esc`), muting audio via the speaker button, and verifying high score persistence across restarts.

## Originality & IP Attestation
{g['name']} is a 100% original arcade game authored by EMA Studio with custom procedural SpriteKit visuals, custom synthesized audio, and original characters, titles, and level layouts. No third-party trademarks or copyrighted assets are used.
"""
        with open(os.path.join(out_dir, "review-notes.md"), "w") as f:
            f.write(review_md)

        print(f"Generated App Store Connect package for {g['folder']}")

if __name__ == "__main__":
    main()
