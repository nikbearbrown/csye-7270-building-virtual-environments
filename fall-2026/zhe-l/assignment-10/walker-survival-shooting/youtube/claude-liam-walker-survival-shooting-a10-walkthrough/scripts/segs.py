#!/usr/bin/env python3
"""segs.py — the gameplay segments of the film, as frame ranges of the real Movie Maker takes.

Each gameplay beat is one whole, contiguous piece of one take: (take, first frame, last frame). Boundaries are given
as a mark from the take's own input log plus an offset, so they always follow the recorded run. Pieces never overlap
and are never retimed; frames between two beats' pieces are cut (CAPTURE.md lists every cut).
Shared by finish_audio.py, prepare_media.py and make_coverage.py.
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
CAP = Path(r"<film-work>/a10/captures")
REV = "ea8df69b"


def marks(take):
    m = {}
    for line in open(REEL / "capture" / f"{take}-inputs.jsonl", encoding="utf-8"):
        d = json.loads(line)
        if d.get("event") == "mark":
            m.setdefault(d["name"], d["frame"])
    return m


def take_len(take):
    return len(list((CAP / take).glob("frame*.png")))


# beat: (take, (mark, offset) or int, (mark, offset) or "end", strip text)
SPEC = {
    "B02": ("run1", 0, ("free", 45), "take run1 · launch · start screen by keyboard"),
    "B03": ("run1", ("one_hand", -12), ("put_away", 40), "take run1 · the tablet: one hand, two hands, put away"),
    "B04": ("run1", ("deploy_prompt", -150), ("map_enter", 12), "take run1 · deploy from the base's tunnel mouth"),
    "B05": ("run1", ("map_enter", 13), ("bag_picked", 150), "take run1 · raid map 1 · F3 on · pick up"),
    "B06": ("run1", ("seen", -120), ("discovered", 90), "take run1 · the drone: Suspicious, then Discovered"),
    "B07": ("run1", ("discovered", 91), ("checking", -1), "take run1 · hide behind a column"),
    "B08": ("run1", ("checking", 0), ("back_to_patrol", 40), "take run1 · the drone checks, then patrols"),
    "B09": ("run1", ("screw_prompt", -30), ("backpack_open", 195), "take run1 · materials · the backpack app"),
    "B10": ("run1", ("switch_prompt", -20), ("lights_on", 60), "take run1 · the light switch"),
    "B11": ("run1", ("at_door", -30), ("analyzer_1", -1), "take run1 · the exit door · Locke"),
    "B12": ("run1", ("analyzer_1", 0), ("back_to_search", 60), "take run1 · failure: walked out of range"),
    "B13": ("run1", ("back_to_search", 61), ("code_read", 20), "take run1 · recovery: capture again, read the code"),
    "B14": ("run1", ("code_read", 21), ("door_open", 80), "take run1 · the keypad · the door opens"),
    "B15": ("run1", ("door_open", 81), ("back_in_base", 60), "take run1 · extraction: 10 s in the zone"),
    "B16": ("run1", ("build_menu", -30), "end", "take run1 · building in the base (B) · closing the window saves"),
    "B17": ("run2", 0, ("furniture_view", 120), "take run2 · a new engine run, same save folder"),
    "B18": ("run2", ("furniture_view", 121), ("aimed", 30), "take run2 · run, jump, aim"),
    "B19": ("run2", ("backpack_open", -40), ("memo_saved", 40), "take run2 · backpack · thought pad"),
    "B20": ("run3", ("crate_prompt", -60), ("dismantled", 100), "take run3 · a third engine run, same save folder"),
    "B21": ("run3", ("memo_open", -30), ("renamed", 60), "take run3 · the memo from run2 · eraser, Clear ink, rename"),
    "B22": ("run4", 0, "end", "take run4 · a fourth engine run · Quit on the start screen"),
    "B23": ("layers", 0, "end", "take layers · test room maps/test_all/base.tscn · not reachable from the menus"),
}


def resolve():
    out = {}
    cache = {}
    for bid, (take, a, b, text) in SPEC.items():
        if take not in cache:
            cache[take] = (marks(take), take_len(take))
        m, n = cache[take]
        fa = a if isinstance(a, int) else m[a[0]] + a[1]
        fb = n - 2 if b == "end" else m[b[0]] + b[1]
        out[bid] = (take, fa, fb, f"SCRIPTED INPUT · {REV} · {text}")
    return out


if __name__ == "__main__":
    for k, v in resolve().items():
        print(k, v[0], v[1], v[2], f"{(v[2] - v[1] + 1) / 30:.1f}s")
