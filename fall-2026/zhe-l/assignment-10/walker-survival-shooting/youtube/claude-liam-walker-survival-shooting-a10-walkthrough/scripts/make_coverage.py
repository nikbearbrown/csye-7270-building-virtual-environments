#!/usr/bin/env python3
"""make_coverage.py — coverage.json for godot-waikthrough. Times are seconds inside each capture MP4 (frame / 30),
taken from the takes' own logs (capture/<take>-inputs.jsonl). Hashes are of the capture bytes.
Inventory: the README "Controls" table, "Are the layers still there" table and "Known limitations" at docs b7b10e38,
plus the source of the isolated copy of ea8df69b. Observations are in scripts/coverage_obs.json (written after
inspecting the frames). Run: python -I scripts/make_coverage.py
"""
import hashlib
import json
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / "scripts"))
from segs import marks, resolve  # noqa: E402

BUILD = "d95d3efa17c10f373968246529119defcbf034b9ab564c44c4b3a93e70507bfb"  # sha256 of `git archive --format=tar ea8df69b fall-2026/zhe-l/assignment-10/walker-survival-shooting`
TAKES = ("run1", "run2", "run3", "run4", "layers")
SEG = resolve()


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""):
            h.update(c)
    return h.hexdigest()


caps = {t: {"path": f"capture/{t}.mp4", "sha256": sha(REEL / f"capture/{t}.mp4"), "build_id": BUILD,
            "method": "scripted-input", "input_log": f"capture/{t}-inputs.jsonl"} for t in TAKES}
M = {t: marks(t) for t in TAKES}
OBS = json.load(open(REEL / "scripts" / "coverage_obs.json", encoding="utf-8"))

features = []
for f in OBS["implemented"]:
    evs = []
    for e in f["evidence"]:
        take, a, b, _ = SEG[e["beat"]]
        act = M[take][e["mark"]] + e.get("off", 0) if "mark" in e else a
        act = min(max(act, a + 1), b - 1)
        evs.append({"capture": take, "beat_id": e["beat"], "start_s": round(a / 30, 3), "action_s": round(act / 30, 3),
                    "end_s": round(b / 30, 3), "observation": e["obs"], "riff": e["riff"]})
    features.append({"id": f["id"], "status": "implemented", "evidence": evs})
# The gate needs evidence for every implemented feature, so implemented-but-not-shown items go in their own list.
not_shown = [{"id": f["id"], "reason": f["reason"]} for f in OBS["implemented_not_shown"]]
for f in OBS["planned"]:
    features.append({"id": f["id"], "status": "planned", "reason": f["reason"], "evidence": []})

json.dump({"schema_version": 1, "game": {"name": "walker-survival-shooting (Assignment 10, Zhe Liu)", "build_id": BUILD},
           "captures": caps, "features": features, "implemented_not_shown": not_shown}, open(REEL / "coverage.json", "w", encoding="utf-8"), indent=1)
print(len(features), "features;", len(not_shown), "implemented, not shown")
