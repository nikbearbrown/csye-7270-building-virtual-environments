#!/usr/bin/env python3
"""Write SCRIPT.md and SHOTLIST.md for a reel from its beat_sheet.json and capture-src/media-plan.json (agent).
Beat length as the toolkit's compile.py computes it: ceil(actual_duration_s * 30) / 30."""
import json, math, sys
from pathlib import Path

reel = Path(sys.argv[1])
intro_script, intro_shot = sys.argv[2], sys.argv[3]
sheet = json.loads((reel / "beat_sheet.json").read_text(encoding="utf-8"))
plan_p = reel / "capture-src/media-plan.json"
plan = json.loads(plan_p.read_text(encoding="utf-8")) if plan_p.exists() else {}
title = sheet["metadata"]["title"]
LBL = {"real": "SCRIPTED INPUT real time", "slow": "LABELLED REPLAY", "hold": "HELD FRAME"}


def ts(t):
    return f"{int(t // 60)}:{t % 60:05.2f}"


def dur(b):
    return math.ceil(float(b["actual_duration_s"]) * 30 - 1e-8) / 30


t = 0.0
rows, script = [], []
for b in sheet["beats"]:
    d = dur(b)
    shot = b["shot"]
    if shot["type"] == "CAPTURE":
        parts = []
        for s in plan[b["beat_id"]]["segments"]:
            a, z = s["out_s"]
            if s["kind"] == "hold":
                what = f"{LBL['hold']} {s['take']} f{s['frame']}"
            else:
                sp = f" 1/{s['factor']}" if s["kind"] == "slow" else ""
                what = f"{LBL[s['kind']]}{sp} {s['take']} f{s['from']}-{s['to']}"
            if s.get("audio") == "game":
                what += " (GAME AUDIO ON)"
            parts.append(f"{a:.2f}-{z:.2f} s: {what}")
        kind, what = "CAPTURE", "; ".join(parts)
    else:
        kind = f"GRAPHIC · {shot['remotion']['pattern']}"
        what = "; ".join(e["event"] for e in shot.get("show", []))
    rows.append(f"| {b['beat_id']} | {ts(t)} | {d:.2f} s | {kind} | {what} |")
    script.append(f"## {b['beat_id']} · {b['act']} · {ts(t)} · {d:.2f} s\n\n{b['narration_text']}\n")
    t += d

(reel / "SHOTLIST.md").write_text(
    f"# SHOTLIST — {title}\n\n{intro_shot}\n\n| Beat | Start | Length | Type | What is on screen |\n|---|---|---|---|---|\n"
    + "\n".join(rows) + f"\n\nTotal: {t:.3f} s ({int(t // 60)} min {t % 60:.2f} s), {len(rows)} beats.\n", encoding="utf-8")
(reel / "SCRIPT.md").write_text(f"# SCRIPT — {title}\n\n{intro_script}\n\n" + "\n".join(script), encoding="utf-8")
print(f"{len(rows)} beats, {t:.3f} s")
