#!/usr/bin/env python3
"""Build the static 2026 EMA Arcade Showcase Website (Landing, 5 Game Pages, Privacy Policy, Support, vercel.json)."""

import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_DIR = os.path.join(BASE_DIR, "website")

GAMES = [
    {
        "folder": "01-barrel-peak",
        "slug": "barrel-peak",
        "name": "Barrel Peak",
        "subtitle": "Retro Foundry Vertical Climber",
        "accent": "#FF5A36",
        "age": "4+",
        "bundle": "com.emanuelmaia.barrelpeak",
        "tagline": "Climb steel girders, dodge rolling oil drums, smash hazards with the Power Hammer, and rescue the golden canary.",
        "controls": "Arrows / WASD: Move & Climb · Space: Jump · P / Esc: Pause · R: Restart",
        "highlights": [
            "3 escalating foundry tower stages with steeper girders & faster barrel storms",
            "Power Hammer pickup to smash incoming drums for +300 bonus points",
            "Jump-over-barrel timing bonuses (+100) and local High Score tracking",
            "Full Keyboard, MFi/Console Controller, and iPad Touch Arcade Pad support",
        ],
    },
    {
        "folder": "02-iron-vanguard",
        "slug": "iron-vanguard",
        "name": "Iron Vanguard",
        "subtitle": "Classic Run-and-Gun Arcade",
        "accent": "#F4A261",
        "age": "9+",
        "bundle": "com.emanuelmaia.ironvanguard",
        "tagline": "Advance through desert trenches, grab Heavy Machine Gun supply crates, arc grenades, and topple the Iron Walker Boss.",
        "controls": "Arrows / WASD: Move & Aim Up · Space: Jump · Z / J: Fire · X / K: Grenade",
        "highlights": [
            "3 high-intensity combat sectors ending in multi-pattern Iron Walker boss fights",
            "Heavy Machine Gun [H] supply drops & parabolic arc grenades",
            "60 FPS SpriteKit particle explosions and real-time synthesized chiptune SFX",
            "Native iPadOS & macOS builds with zero ads or in-app purchases",
        ],
    },
    {
        "folder": "03-canopy-climber",
        "slug": "canopy-climber",
        "name": "Canopy Climber",
        "subtitle": "Jungle Vine & Totem Arcade",
        "accent": "#A7E831",
        "age": "4+",
        "bundle": "com.emanuelmaia.canopyclimber",
        "tagline": "Scale hanging jungle vines, air-dash past snapping beetles, collect golden coconuts, and claim the Sun Idol Shrine.",
        "controls": "Arrows / WASD: Move & Climb Vines · Space: Leap · Z / J: Air Dash",
        "highlights": [
            "3 lush treetop temple stages with patrolling beetles & falling spiky pods",
            "Responsive vine-climbing with momentum leap-offs and air-dash mobility",
            "Collectible Golden Coconuts (+150) tucked across upper canopy ledges",
            "Family-friendly 4+ rating, 100% offline, zero tracking",
        ],
    },
    {
        "folder": "04-steel-trench",
        "slug": "steel-trench",
        "name": "Steel Trench",
        "subtitle": "Armored Mini-Tank Assault",
        "accent": "#38BDF8",
        "age": "9+",
        "bundle": "com.emanuelmaia.steeltrench",
        "tagline": "Pilot the hopping Iron Beetle mini-tank or eject on foot to rescue captive engineers and demolish the Rail-Cannon Boss Train.",
        "controls": "Arrows / WASD: Drive · Space: Hop · Z / J: Vulcan · X / K: Cannon · E: Eject/Board",
        "highlights": [
            "Signature Tank + On-Foot Eject/Board tactical gameplay",
            "Rescue captive engineers for +500 score, hull repair, and heavy cannon shells",
            "3 subterranean artillery trenches culminating in the Rail-Cannon Train boss",
            "Supports Keyboard, iPad Touch Arcade Pad, and Extended Game Controllers",
        ],
    },
    {
        "folder": "05-apex-foundry",
        "slug": "apex-foundry",
        "name": "Apex Foundry",
        "subtitle": "Vertical Run-and-Gun Spire",
        "accent": "#EC4899",
        "age": "9+",
        "bundle": "com.emanuelmaia.apexfoundry",
        "tagline": "Vertical platforming meets plasma firepower! Ride conveyor decks, launch off spring pads, and shatter the Core Sentinel.",
        "controls": "Arrows / WASD: Move & Climb · Space: Jump · Z / J: Plasma · X / K: Overdrive EMP",
        "highlights": [
            "Hybrid vertical climber + run-and-gun shooter across 5-tier clockwork spires",
            "Moving conveyor girders, high-velocity spring pads, and Overdrive EMP shockwaves",
            "3 escalating spire floors guarded by hovering security drones & the Core Sentinel",
            "100% original SwiftUI + SpriteKit universal app for iPad and Mac",
        ],
    },
]

CSS = """*, *::before, *::after { box-sizing: border-box; }
:root {
  color-scheme: dark;
  --bg: #0b0d17;
  --surface: #141829;
  --surface-2: #1c2238;
  --text: #f3f5fc;
  --muted: #9aa4c2;
  --accent: #ff5a36;
  --accent-2: #38bdf8;
  --border: rgba(255, 255, 255, 0.1);
}
html { font-family: ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: var(--bg); color: var(--text); scroll-behavior: smooth; }
body { margin: 0; line-height: 1.6; background: radial-gradient(circle at 20% 0%, #1c1433 0%, var(--bg) 55%); min-height: 100vh; }
a { color: var(--accent-2); text-decoration: none; }
a:hover { text-decoration: underline; }
.wrap { max-width: 1120px; margin: 0 auto; padding: 0 24px; }
header.nav { position: sticky; top: 0; z-index: 20; backdrop-filter: blur(12px); background: rgba(11, 13, 23, 0.84); border-bottom: 1px solid var(--border); }
.nav-inner { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 14px 0; }
.brand { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-weight: 900; letter-spacing: 0.08em; color: var(--text); font-size: 1.05rem; }
.brand span { color: var(--accent); }
.nav-links { display: flex; gap: 20px; font-size: 0.92rem; font-weight: 600; }
.nav-links a { color: var(--muted); }
.nav-links a:hover { color: var(--text); text-decoration: none; }
.hero { padding: 72px 0 48px; text-align: center; }
.pill { display: inline-block; font-family: ui-monospace, Menlo, monospace; font-size: 0.78rem; font-weight: 700; letter-spacing: 0.08em; padding: 6px 14px; border-radius: 999px; background: rgba(255, 90, 54, 0.14); border: 1px solid rgba(255, 90, 54, 0.45); color: #ff8e75; margin-bottom: 18px; }
h1 { font-size: clamp(2.1rem, 5vw, 3.6rem); line-height: 1.1; margin: 0 0 18px; letter-spacing: -0.02em; }
.hero p { max-width: 680px; margin: 0 auto 28px; color: var(--muted); font-size: 1.08rem; }
.cta-row { display: flex; justify-content: center; gap: 14px; flex-wrap: wrap; }
.btn { display: inline-flex; align-items: center; justify-content: center; padding: 12px 22px; border-radius: 10px; font-weight: 700; font-size: 0.95rem; transition: transform 140ms ease, opacity 140ms ease; }
.btn:hover { transform: translateY(-2px); text-decoration: none; }
.btn-primary { background: var(--accent); color: #0b0d17; }
.btn-ghost { background: var(--surface-2); color: var(--text); border: 1px solid var(--border); }
.grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 22px; padding: 24px 0 56px; }
.card { background: var(--surface); border: 1px solid var(--border); border-radius: 18px; padding: 24px; display: flex; flex-direction: column; gap: 14px; transition: border-color 160ms ease, transform 160ms ease; }
.card:hover { transform: translateY(-4px); border-color: rgba(255, 255, 255, 0.28); }
.card-head { display: flex; align-items: center; gap: 16px; }
.icon { width: 72px; height: 72px; border-radius: 16px; image-rendering: pixelated; border: 2px solid rgba(255, 255, 255, 0.14); flex-shrink: 0; }
.card h2 { margin: 0; font-size: 1.25rem; }
.sub { color: var(--muted); font-size: 0.88rem; margin: 2px 0 0; }
.meta-row { display: flex; gap: 8px; flex-wrap: wrap; font-family: ui-monospace, Menlo, monospace; font-size: 0.74rem; }
.tag { padding: 3px 9px; border-radius: 6px; background: var(--surface-2); color: var(--muted); border: 1px solid var(--border); }
.controls-box { font-family: ui-monospace, Menlo, monospace; font-size: 0.78rem; background: rgba(0,0,0,0.32); padding: 10px 12px; border-radius: 10px; color: #dbe5ff; border: 1px solid var(--border); }
.section { padding: 40px 0; border-top: 1px solid var(--border); }
.section h2 { font-size: 1.7rem; margin: 0 0 12px; }
.specs-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-top: 20px; }
.spec { background: var(--surface); border: 1px solid var(--border); border-radius: 14px; padding: 18px; }
.spec strong { display: block; margin-bottom: 6px; color: var(--text); }
.spec span { color: var(--muted); font-size: 0.9rem; }
.prose { max-width: 780px; margin: 40px auto 72px; background: var(--surface); border: 1px solid var(--border); border-radius: 18px; padding: 36px; }
.prose h1 { font-size: 2rem; }
.prose h2 { font-size: 1.25rem; margin-top: 28px; color: var(--accent-2); }
.prose ul { padding-left: 20px; color: var(--muted); }
footer { border-top: 1px solid var(--border); padding: 32px 0 48px; color: var(--muted); font-size: 0.88rem; }
.foot-inner { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px; }
"""

def page_shell(title: str, body: str, active: str = "") -> str:
    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>{title} — 2026 EMA Arcade</title>
  <link rel="stylesheet" href="/styles.css" />
</head>
<body>
  <header class="nav">
    <div class="wrap nav-inner">
      <a class="brand" href="/">2026 <span>EMA</span> ARCADE</a>
      <nav class="nav-links" aria-label="Primary">
        <a href="/#games">5 Games</a>
        <a href="/support">Support &amp; Controls</a>
        <a href="/privacy">Privacy Policy</a>
      </nav>
    </div>
  </header>
  <main>{body}</main>
  <footer>
    <div class="wrap foot-inner">
      <div>© 2026 EMA Studio. All 5 titles are 100% original native iPadOS &amp; macOS arcade games.</div>
      <div style="display:flex;gap:18px;">
        <a href="/privacy">Privacy Policy</a>
        <a href="/support">Support</a>
      </div>
    </div>
  </footer>
</body>
</html>
"""

def write_file(rel_path: str, content: str) -> None:
    full = os.path.join(WEB_DIR, rel_path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w") as f:
        f.write(content)

def main() -> None:
    # Copy 512x512 icons from each game's AppIcon.appiconset into website/icons/
    dst_icons = os.path.join(WEB_DIR, "icons")
    os.makedirs(dst_icons, exist_ok=True)
    for g in GAMES:
        src_icon = os.path.join(BASE_DIR, g["folder"], "Resources", "Assets.xcassets", "AppIcon.appiconset", "icon_512x512.png")
        if os.path.isfile(src_icon):
            with open(src_icon, "rb") as rf, open(os.path.join(dst_icons, f"{g['folder']}.png"), "wb") as wf:
                wf.write(rf.read())

    write_file("styles.css", CSS)

    # vercel.json
    vercel_cfg = {
        "cleanUrls": True,
        "trailingSlash": False,
        "headers": [
            {
                "source": "/(.*)",
                "headers": [
                    {"key": "X-Content-Type-Options", "value": "nosniff"},
                    {"key": "Referrer-Policy", "value": "strict-origin-when-cross-origin"},
                ],
            }
        ],
    }
    write_file("vercel.json", json.dumps(vercel_cfg, indent=2))

    # Home page
    cards_html = []
    for g in GAMES:
        cards_html.append(f"""
        <article class="card">
          <div class="card-head">
            <img class="icon" src="/icons/{g['folder']}.png" alt="{g['name']} App Icon" width="72" height="72" />
            <div>
              <h2 style="color:{g['accent']}">{g['name']}</h2>
              <p class="sub">{g['subtitle']}</p>
            </div>
          </div>
          <p style="margin:0;color:var(--muted);font-size:0.95rem;">{g['tagline']}</p>
          <div class="meta-row">
            <span class="tag">iPadOS 17+</span>
            <span class="tag">macOS 14+</span>
            <span class="tag">Age {g['age']}</span>
            <span class="tag">100% Offline</span>
          </div>
          <div class="controls-box">{g['controls']}</div>
          <div style="margin-top:auto;padding-top:6px;">
            <a class="btn btn-ghost" style="width:100%;" href="/games/{g['slug']}">View Game &amp; App Store Specs →</a>
          </div>
        </article>""")

    home_body = f"""
    <section class="wrap hero">
      <div class="pill">APP STORE READY · IPADOS 17+ &amp; MACOS 14+</div>
      <h1>Five Original Nostalgic<br/>Arcade Platformers</h1>
      <p>Built natively in SwiftUI &amp; SpriteKit with zero ads, zero tracking, 60 FPS gameplay, procedural chiptune audio, and full Keyboard, iPad Touch, and Game Controller support.</p>
      <div class="cta-row">
        <a class="btn btn-primary" href="#games">Explore All 5 Games</a>
        <a class="btn btn-ghost" href="/support">Controls &amp; Support</a>
      </div>
    </section>

    <section id="games" class="wrap">
      <div class="grid">
        {''.join(cards_html)}
      </div>
    </section>

    <section class="wrap section">
      <h2>Engineered for Apple App Store Compliance</h2>
      <p style="color:var(--muted);max-width:700px;">Every title in the 2026 EMA Arcade Collection ships with native Xcode projects, Apple Privacy Manifests, macOS App Sandbox entitlements, and automated compliance verification.</p>
      <div class="specs-grid">
        <div class="spec"><strong>Privacy First (Data Not Collected)</strong><span>Zero analytics, zero third-party SDKs, and explicit PrivacyInfo.xcprivacy (CA92.1) for local high scores only.</span></div>
        <div class="spec"><strong>Universal Input Parity</strong><span>Play seamlessly with macOS keyboards, iPad touch arcade controls, or MFi / PlayStation / Xbox controllers.</span></div>
        <div class="spec"><strong>Export Compliance Ready</strong><span>ITSAppUsesNonExemptEncryption set to NO across all 5 bundles for streamlined App Store Connect uploads.</span></div>
        <div class="spec"><strong>100% Original IP &amp; Audio</strong><span>Custom procedural pixel-art icons, SpriteKit graphics, and real-time AVAudioEngine retro sound synthesis.</span></div>
      </div>
    </section>
    """
    write_file("index.html", page_shell("Home", home_body))

    # Per-game pages
    for g in GAMES:
        bullets = "".join(f"<li>{item}</li>" for item in g["highlights"])
        g_body = f"""
        <div class="wrap">
          <article class="prose">
            <p><a href="/">← Back to All 5 Games</a></p>
            <div class="card-head" style="margin:18px 0 24px;">
              <img class="icon" src="/icons/{g['folder']}.png" alt="{g['name']} Icon" width="84" height="84" style="width:84px;height:84px;" />
              <div>
                <h1 style="margin:0;color:{g['accent']}">{g['name']}</h1>
                <p class="sub" style="font-size:1rem;">{g['subtitle']}</p>
              </div>
            </div>
            <p style="font-size:1.05rem;">{g['tagline']}</p>
            <div class="meta-row" style="margin:16px 0 24px;">
              <span class="tag">Bundle ID: {g['bundle']}</span>
              <span class="tag">iPadOS 17.0+</span>
              <span class="tag">macOS 14.0+</span>
              <span class="tag">Age Rating: {g['age']}</span>
              <span class="tag">Privacy: Data Not Collected</span>
            </div>
            <h2>Gameplay Highlights</h2>
            <ul>{bullets}</ul>
            <h2>Controls</h2>
            <div class="controls-box">{g['controls']}</div>
            <p style="color:var(--muted);margin-top:12px;">On iPadOS, responsive on-screen arcade controls appear automatically during play. Extended Game Controllers (MFi, PlayStation, Xbox) are supported on both iPad and Mac.</p>
            <h2>Privacy &amp; Support</h2>
            <p style="color:var(--muted);">This game operates 100% offline and collects zero personal data. See our <a href="/privacy">Privacy Policy</a> or visit <a href="/support">Support</a>.</p>
          </article>
        </div>
        """
        write_file(f"games/{g['slug']}/index.html", page_shell(g["name"], g_body))

    # Privacy Policy page (App Store Connect Privacy Policy URL)
    privacy_body = """
    <div class="wrap">
      <article class="prose">
        <h1>Privacy Policy</h1>
        <p style="color:var(--muted);"><strong>Effective Date:</strong> December 2026 · <strong>Publisher:</strong> EMA Studio</p>
        <p>This Privacy Policy applies to all five 2026 EMA Arcade Collection applications for iPadOS and macOS: <strong>Barrel Peak</strong>, <strong>Iron Vanguard</strong>, <strong>Canopy Climber</strong>, <strong>Steel Trench</strong>, and <strong>Apex Foundry</strong>.</p>
        <h2>1. Data Not Collected</h2>
        <p>We do <strong>not</strong> collect, store, transmit, sell, or share any personal data, device identifiers, location data, analytics, crash logs, or usage telemetry. All five games run 100% offline on your iPad or Mac.</p>
        <h2>2. Local High-Score Storage</h2>
        <p>Each game uses Apple's local <code>UserDefaults</code> API exclusively to save your personal arcade High Score on your own device (declared in each app's <code>PrivacyInfo.xcprivacy</code> manifest under Apple Required Reason API code <code>CA92.1</code>). This data never leaves your device.</p>
        <h2>3. Third-Party SDKs &amp; Advertising</h2>
        <p>Our games contain zero third-party SDKs, zero advertisements, and zero cross-app tracking.</p>
        <h2>4. Children's Privacy</h2>
        <p>Because our apps collect no personal information of any kind, they comply with COPPA and global children's privacy regulations.</p>
        <h2>5. Contact</h2>
        <p>For privacy inquiries, please reach out via our <a href="/support">Support Page</a>.</p>
      </article>
    </div>
    """
    write_file("privacy/index.html", page_shell("Privacy Policy", privacy_body))

    # Support page (App Store Connect Support URL)
    support_body = """
    <div class="wrap">
      <article class="prose">
        <h1>Support &amp; Controls Guide</h1>
        <p style="color:var(--muted);">Official support portal for the 2026 EMA Arcade Collection (iPadOS 17+ &amp; macOS 14+).</p>
        <h2>Universal Controls</h2>
        <ul>
          <li><strong>macOS Keyboard:</strong> Arrow Keys or <code>WASD</code> to move/climb, <code>Space</code> to Jump, <code>Z</code> / <code>J</code> / <code>F</code> to Fire or Action, <code>X</code> / <code>K</code> / <code>G</code> for Grenade / Heavy Cannon / EMP, <code>E</code> to Eject/Board Mini-Tank (Steel Trench), <code>P</code> or <code>Esc</code> to Pause, <code>R</code> to Restart.</li>
          <li><strong>iPadOS Touch:</strong> On-screen arcade D-Pad and Action buttons appear automatically during gameplay in landscape orientation.</li>
          <li><strong>Game Controllers:</strong> Pair any MFi, PlayStation DualSense/DualShock, or Xbox controller via Bluetooth in macOS or iPadOS Settings — controls bind automatically.</li>
        </ul>
        <h2>Troubleshooting</h2>
        <ul>
          <li><strong>No Audio?</strong> Check the speaker toggle icon in the top-right HUD bar and confirm your Mac or iPad is not muted.</li>
          <li><strong>Resetting High Scores:</strong> High scores are stored locally on your device. Reinstalling the app clears local high-score data.</li>
        </ul>
        <h2>Contact Support</h2>
        <p>Need help with a game or want to report a bug? Open an issue on our GitHub repository or email <strong>support@ema2026arcade.example</strong> (update with your preferred support email before public launch).</p>
      </article>
    </div>
    """
    write_file("support/index.html", page_shell("Support", support_body))

    print("Website built successfully in:", WEB_DIR)

if __name__ == "__main__":
    main()
