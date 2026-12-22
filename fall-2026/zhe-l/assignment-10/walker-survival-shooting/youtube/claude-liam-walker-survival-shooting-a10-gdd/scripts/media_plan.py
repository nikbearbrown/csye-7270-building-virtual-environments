"""media_plan.py — the one place that says which real frames each media beat shows (read by finish_audio and prepare_media).

Gameplay: ranges of the Movie Maker take, never retimed; a beat with several ranges shows them one after another, each
with its own frame numbers in the disclosure strip (a visible cut). Terminal: one still document frame.
Frame numbers come from scripts/marks.json (written from the take's log by read_marks.py).
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
CAP = Path(r"<film-work>/a10/gdd-captures")
REV = "ea8df69b"
M = json.load(open(REEL / "scripts" / "marks.json", encoding="utf-8")) if (REEL / "scripts" / "marks.json").exists() else {}
TAKE = M.get("_take", "loop2")


def r(a, b):
    return (TAKE, M[a[0]] + a[1], M[b[0]] + b[1]) if a[0] in M and b[0] in M else (TAKE, 0, 0)


# (mark, offset) pairs → frame ranges
PLAY = {
    "B07": [r(("title", 0), ("stood", 80)), r(("deploy_prompt", -40), ("map_select", 74))],
    "B08": [r(("raid", 0), ("f3", 260)), r(("lock_prompt", -30), ("door_open", 60))],
    "B09": [r(("counting", -60), ("base", 30)), r(("build_menu", -20), ("placed", 70))],
}
DOCS = {"B13": ("term_save", "REAL OUTPUT · test_save_files.gd · isolated copy of ea8df69b · 2026-12-21 · headers and PASS lines only")}
