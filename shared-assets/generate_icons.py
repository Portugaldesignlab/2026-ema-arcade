#!/usr/bin/env python3
"""Generate crisp retro pixel-art App Icons (iOS/iPadOS + macOS) for all 5 2026 EMA games."""

import json
import os
import struct
import zlib

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def write_png(path: str, width: int, height: int, rgba_rows: list[bytes]) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + row for row in rgba_rows)
    ihdr = struct.pack("!IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)

def parse_hex(c: str) -> tuple[int, int, int, int]:
    c = c.lstrip("#")
    if len(c) == 6:
        return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), 255)
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), int(c[6:8], 16))

def render_icon(grid: list[str], palette: dict[str, str], bg_top: str, bg_bot: str, accent: str, size: int) -> list[bytes]:
    bt = parse_hex(bg_top)
    bb = parse_hex(bg_bot)
    ac = parse_hex(accent)
    pal = {k: parse_hex(v) for k, v in palette.items()}
    gh = len(grid)
    gw = len(grid[0])
    pad = int(size * 0.12)
    inner = size - 2 * pad
    border = max(2, size // 32)

    rows = []
    for y in range(size):
        t = y / max(1, size - 1)
        br = int(bt[0] + (bb[0] - bt[0]) * t)
        bg = int(bt[1] + (bb[1] - bt[1]) * t)
        bbl = int(bt[2] + (bb[2] - bt[2]) * t)
        # subtle CRT scanline effect
        if (y // max(1, size // 64)) % 2 == 0:
            br = max(0, br - 6)
            bg = max(0, bg - 6)
            bbl = max(0, bbl - 6)

        row = bytearray(size * 4)
        for x in range(size):
            # Outer arcade bezel frame
            if x < border or x >= size - border or y < border or y >= size - border:
                r, g, b, a = ac[0], ac[1], ac[2], 255
            elif x < border * 2 or x >= size - border * 2 or y < border * 2 or y >= size - border * 2:
                r, g, b, a = 15, 18, 28, 255
            else:
                r, g, b, a = br, bg, bbl, 255
                if pad <= x < size - pad and pad <= y < size - pad:
                    gx = int((x - pad) * gw / inner)
                    gy = int((y - pad) * gh / inner)
                    ch = grid[gy][gx]
                    if ch in pal:
                        r, g, b, a = pal[ch]
            idx = x * 4
            row[idx] = r
            row[idx + 1] = g
            row[idx + 2] = b
            row[idx + 3] = a
        rows.append(bytes(row))
    return rows

GAMES = {
    "01-barrel-peak": {
        "bg_top": "#1B1226",
        "bg_bot": "#3B1822",
        "accent": "#FF5A36",
        "palette": {
            "R": "#E63946",  # steel girder red
            "O": "#FF9F1C",  # barrel orange
            "B": "#8D4E2A",  # barrel wood
            "Y": "#FFD166",  # spark / canary gold
            "C": "#4CC9F0",  # ladder cyan
            "W": "#F8F9FA",  # highlight
            "D": "#2B2D42",  # dark metal
        },
        "grid": [
            "......YYYY......",
            ".....YYWWYY.....",
            "......YYYY......",
            "..RRRRRRRRRRRR..",
            "..R..CC......R..",
            ".....CC..OOOO...",
            ".....CC.OBBBBO..",
            ".....CC.OBWWBO..",
            ".....CC..OOOO...",
            "..RRRRRRRRRRRR..",
            "..R......CC..R..",
            "...OOOO..CC.....",
            "..OBBBBO.CC.....",
            "..OBWWBO.CC.....",
            "..RRRRRRRRRRRR..",
            "................",
        ],
    },
    "02-iron-vanguard": {
        "bg_top": "#1A261B",
        "bg_bot": "#3E301F",
        "accent": "#F4A261",
        "palette": {
            "G": "#588157",  # olive helmet/armor
            "L": "#A3B18A",  # light olive
            "S": "#E9C46A",  # skin / muzzle flash
            "F": "#FF595E",  # explosion red
            "M": "#6C757D",  # gunmetal
            "D": "#212529",  # dark iron
            "W": "#FFFFFF",  # flash core
        },
        "grid": [
            "................",
            "....GGGGGG......",
            "...GLLLLLLG.....",
            "...GDDDDDDG.....",
            "....SSDDSS......",
            "....SSSSSS......",
            "...GGGGGGGG.....",
            "..GLLGGGGMMMMM..",
            "..GLLGGGDMMMMMWS",
            "...GGGGGGDDDD.SF",
            "....DDDDDD....FF",
            "...GG....GG.....",
            "...GG....GG.....",
            "..DDD....DDD....",
            "................",
            "................",
        ],
    },
    "03-canopy-climber": {
        "bg_top": "#0D2B24",
        "bg_bot": "#1E5631",
        "accent": "#A7E831",
        "palette": {
            "V": "#52B788",  # vine green
            "L": "#95D5B2",  # light vine
            "Y": "#FFD60A",  # golden coconut/banana crest
            "O": "#FCA311",  # warm gold
            "B": "#7F4F24",  # totem bark
            "T": "#B08968",  # light bark
            "W": "#FFF3B0",  # shine
        },
        "grid": [
            "...VL......VL...",
            "...VL......VL...",
            "...VL.YYYY.VL...",
            "...VLYWWWOYVL...",
            "...VLYOOOOYVL...",
            "...VL.YYYY.VL...",
            "...VL......VL...",
            "..BBBBBBBBBBBB..",
            "..BTTTBBBBTTTB..",
            "..BBBBBBBBBBBB..",
            "...VL......VL...",
            "...VL..YY..VL...",
            "...VL.YOOY.VL...",
            "..BBBBBBBBBBBB..",
            "..BTTTBBBBTTTB..",
            "................",
        ],
    },
    "04-steel-trench": {
        "bg_top": "#16202A",
        "bg_bot": "#2D3A45",
        "accent": "#38BDF8",
        "palette": {
            "S": "#94A3B8",  # steel hull
            "L": "#E2E8F0",  # hull highlight
            "D": "#334155",  # dark armor
            "K": "#0F172A",  # treads
            "C": "#38BDF8",  # visor cyan
            "F": "#F97316",  # cannon fire
            "Y": "#FACC15",  # flash yellow
        },
        "grid": [
            "................",
            "................",
            ".....SSSSSS.....",
            "....SLLLLLLS....",
            "....SSCCCCSSSSSS",
            "...SSDDDDDDSSSYF",
            "..SSSSSSSSSSSSFF",
            "..SLLLLLLLLLLS..",
            "..SDDDDDDDDDDS..",
            ".KKKKKKKKKKKKKK.",
            ".KSSKSSKSSKSSKK.",
            ".KDDKDDKDDKDDKK.",
            "..KKKKKKKKKKKK..",
            "................",
            "................",
            "................",
        ],
    },
    "05-apex-foundry": {
        "bg_top": "#141024",
        "bg_bot": "#2C1638",
        "accent": "#EC4899",
        "palette": {
            "P": "#EC4899",  # neon plasma
            "C": "#22D3EE",  # laser cyan
            "W": "#F8FAFC",  # core white
            "S": "#64748B",  # steel
            "D": "#1E293B",  # dark chassis
            "Y": "#FBBF24",  # hazard amber
        },
        "grid": [
            "......CCCC......",
            ".....CWWWWC.....",
            "....CCPPPPCC....",
            ".....CCCCCC.....",
            "..SSSSSSSSSSSS..",
            "..SYDYDYDYDYDS..",
            ".....SS..SS.....",
            "....SPPWWPPS....",
            "...SPPPWWPPPS...",
            "....SPPWWPPS....",
            "..SSSSSSSSSSSS..",
            "..SDDDDDDDDDDS..",
            "...SS..CC..SS...",
            "..SSS..CC..SSS..",
            "..SSSSSSSSSSSS..",
            "................",
        ],
    },
}

MAC_SIZES = [
    ("icon_16x16.png", 16, "16x16", "1x"),
    ("icon_16x16@2x.png", 32, "16x16", "2x"),
    ("icon_32x32.png", 32, "32x32", "1x"),
    ("icon_32x32@2x.png", 64, "32x32", "2x"),
    ("icon_128x128.png", 128, "128x128", "1x"),
    ("icon_128x128@2x.png", 256, "128x128", "2x"),
    ("icon_256x256.png", 256, "256x256", "1x"),
    ("icon_256x256@2x.png", 512, "256x256", "2x"),
    ("icon_512x512.png", 512, "512x512", "1x"),
    ("icon_512x512@2x.png", 1024, "512x512", "2x"),
]

def main() -> None:
    web_icons_dir = os.path.join(BASE_DIR, "website", "public", "icons")
    os.makedirs(web_icons_dir, exist_ok=True)

    for folder, cfg in GAMES.items():
        xcassets = os.path.join(BASE_DIR, folder, "Resources", "Assets.xcassets")
        appicon = os.path.join(xcassets, "AppIcon.appiconset")
        os.makedirs(appicon, exist_ok=True)

        # Root Assets.xcassets Contents.json
        with open(os.path.join(xcassets, "Contents.json"), "w") as f:
            json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)

        # Universal 1024x1024 for iOS/iPadOS
        rows_1024 = render_icon(cfg["grid"], cfg["palette"], cfg["bg_top"], cfg["bg_bot"], cfg["accent"], 1024)
        write_png(os.path.join(appicon, "AppIcon-1024.png"), 1024, 1024, rows_1024)

        # Also save a crisp 512x512 copy for the showcase website
        rows_512 = render_icon(cfg["grid"], cfg["palette"], cfg["bg_top"], cfg["bg_bot"], cfg["accent"], 512)
        write_png(os.path.join(web_icons_dir, f"{folder}.png"), 512, 512, rows_512)

        images = [
            {
                "filename": "AppIcon-1024.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024",
            }
        ]

        for filename, px, size_str, scale in MAC_SIZES:
            rows = rows_1024 if px == 1024 else (rows_512 if px == 512 else render_icon(cfg["grid"], cfg["palette"], cfg["bg_top"], cfg["bg_bot"], cfg["accent"], px))
            write_png(os.path.join(appicon, filename), px, px, rows)
            images.append({
                "filename": filename,
                "idiom": "mac",
                "scale": scale,
                "size": size_str,
            })

        with open(os.path.join(appicon, "Contents.json"), "w") as f:
            json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, f, indent=2)

        print(f"Generated icons for {folder}")

if __name__ == "__main__":
    main()
