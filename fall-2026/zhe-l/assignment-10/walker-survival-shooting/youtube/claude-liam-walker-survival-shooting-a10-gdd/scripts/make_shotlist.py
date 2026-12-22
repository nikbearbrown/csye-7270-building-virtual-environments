#!/usr/bin/env python3
"""make_shotlist.py — SHOTLIST.md from beat_sheet.json. Run: python -I scripts/make_shotlist.py"""
import json
from pathlib import Path
REEL = Path(__file__).resolve().parents[1]
s = json.load(open(REEL / "beat_sheet.json", encoding="utf-8"))
seg = lambda b: {"ASK": "opening", "BLUF": "opening", "VERDICT": "close", "YOUR_TURN": "close", "OUTRO": "close"}.get(b["act"], "body")
rows = ["# SHOTLIST — Why the Loop Came First", "",
        "One landscape film, 3840 × 2160, 30 fps. Opening (B00–B01), GDD walk (B02–B26: boards, three gameplay clips, one terminal clip), close (BVDT, BHTF, BOUT). Clocks are the measured narration, padded with silence where real footage is longer. No ShowTellCard is used.",
        "", "| Beat | Segment | Seconds | Status | Picture | Label on screen |", "|---|---|---|---|---|---|"]
for b in s["beats"]:
    sh = b["shot"]; rem = sh.get("remotion")
    if rem:
        p = rem["props"]; pic = f"Remotion `{rem['pattern']}`"
        if rem["pattern"] == "GodotDesignBoard":
            pic += f": GDD line excerpt + {len(p['cards'])} cards" + (" + real image" if p.get("image") else "")
            lab = p["visualLabel"] if p.get("image") else "Reconstructed reading view · exact excerpt"
        elif rem["pattern"] == "GodotDesignFigure":
            lab = p["imageLabel"]
        else:
            lab = "illustrative reconstruction" if b["beat_id"] == "B00" else "—"
    else:
        pic = sh["show"][0]["event"]; lab = b.get("role_note", "")
    rows.append(f"| {b['beat_id']} | {seg(b)} | {b['actual_duration_s']:.2f} | {b.get('design_status', '—')} | {pic} | {lab} |")
rows.append(f"\nTotal: {sum(b['actual_duration_s'] for b in s['beats']):.2f} s.")
(REEL / "SHOTLIST.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
print(rows[-1])
