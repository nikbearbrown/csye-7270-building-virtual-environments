#!/usr/bin/env python3
"""make_sheet.py — beat_sheet.json for the Assignment 10 walkthrough film (godot-waikthrough, walker mode).

Order: B00 ClaudeComposerAsk -> B01 what was built (hesitant writer) -> gameplay B02..B23 (real scripted-input
Movie Maker takes, media/<BID>.mp4 from prepare_media.py) -> BVDT Verdict -> BTURN Your Turn -> BOUT regular outro.
Every claim is in FACTCHECK.md. Run: python -I scripts/make_sheet.py (keeps measured audio when narration is unchanged).
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
SLUG = "claude-liam-walker-survival-shooting-a10-walkthrough"
TITLE = "The Tablet Opens the Door"
TOPIC = "GODOT · EXTRACTION LOOP · WALKTHROUGH"
REV = "ea8df69b"
DOCS = "b7b10e38"
SPARSE = {"sparse_by_design": True, "sparse_reason": "Bookend card: one Claude component and a few lines on the stage. Only underfill and clustering waived."}
MEDIA_QC = {"full_bleed": True,
            "contrast_regions": [{"label": "burned-in disclosure label", "box": [0.0, 0.93, 1.0, 1.0]}],
            "contrast_reason": "Edge-to-edge engine render of a greybox level; the essential text is the black disclosure strip."}


def media(bid, act, text, intent):
    return {"beat_id": bid, "act": act, "lane": "media", "proof_gate": "SHOW", "narration_text": text,
            "voice": "am_onyx", "engine": "kokoro", "role_note": f"SCRIPTED INPUT · {REV} — not a playtest",
            "shot": {"type": "SCREEN", "class": "SHOW", "source": "own", "evidence_media": f"media/{bid}.mp4",
                     "show": [{"at": "0.0", "event": intent}]},
            "qc": MEDIA_QC}


def remotion(bid, act, text, pattern, props, show, **extra):
    b = {"beat_id": bid, "act": act, "lane": "bookend", "proof_gate": "SHOW", "narration_text": text,
         "voice": "am_onyx", "engine": "kokoro", "qc": SPARSE,
         "shot": {"type": "GRAPHIC", "source": "remotion", "show": show,
                  "remotion": {"pattern": pattern, "props": props}}}
    b.update(extra)
    return b


B = []

# ── walker opening ────────────────────────────────────────────────────────────
B.append(remotion("B00", "ASK", (
    "Ciao, this is Liam, in for Bear. The ask on screen: please use Walker to convert my game design document about "
    "a survivor who lives in a subway base and carries a military tablet into a playable Godot project. "
    "That prompt is an illustrative reconstruction, not a transcript. This game was not built with Walker. "
    "Zhe Liu designed it and made every decision; Claude Code wrote the code from those decisions."),
    "ClaudeComposerAsk",
    {"greeting": "Ciao, Liam", "topic": TOPIC, "segment": TITLE,
     "command": ("Please use Walker to convert my game design document about a survivor who lives in a subway base and "
                 "carries a military tablet into a playable Godot project: set out through a tunnel, slip past a patrol drone, "
                 "pick up materials, unlock the exit door with software on the tablet, extract, and build furniture back at base."),
     "runningText": "illustrative reconstruction · not a historical transcript",
     "output": ["Not built with Walker: designed by Zhe Liu, code written by Claude Code",
                f"Shown here: course-repo commit {REV}, Godot 4.7.2",
                "Every take below is scripted input, labelled on screen; not a playtest"],
     "folderLabel": "", "modelLabel": "Claude", "effortLabel": "Opus 5.5"},
    [{"at": "0.02", "event": "composer card in"}, {"at": "0.28", "event": "the ask types in"},
     {"at": "0.80", "event": "three disclosure lines"}],
    role_note="COLD OPEN — illustrative reconstruction of a Walker prompt; never presented as historical."))

B.append(remotion("B01", "BLUF", (
    "Here is what was built. One loop. Start in a subway base. Set out through a tunnel into a second subway map. "
    "Slip past one patrol drone, pick up materials, and unlock the exit door with Locke, a program on the tablet. "
    "Stand in the extraction point for ten seconds, go home, and build furniture. The game saves, so it is all still there "
    "next launch. And the tablet is not a menu. It is a computer: a desktop, files, a backpack app, a memo pad, and Locke. "
    "The limits: bullets do no damage and nobody dies, building costs are placeholders, there is one raid map, and no pause menu."),
    "BrutalistHesitantWriter",
    {"text": "the tablet is\na menu.", "triggerWords": "menu", "replacementWords": "computer",
     "seed": "a10-b01", "face": "serif", "fontSize": 240, "lineSpacing": 2.6, "align": "center", "charMs": 26,
     "jitter": 18, "mistakeRate": 0, "hesitateWithin": 0, "hesitateBetween": 0},
    [{"at": "0.12", "event": "'the tablet is / a menu.' types"}, {"at": "0.6", "event": "'menu' -> 'computer'"}],
    lead_silence_s=0.8, role_note="BUILT-RESULT SUMMARY — hesitant writer; the correction is the game's identity."))

# ── gameplay ──────────────────────────────────────────────────────────────────
B.append(media("B02", "PLAY", "@@B02@@", "launch, start screen, keyboard only, stand up"))
B.append(media("B03", "PLAY", "@@B03@@", "tablet one hand, two hands, put away"))
B.append(media("B04", "PLAY", "@@B04@@", "walk to the tunnel mouth, F, map select, Esc, F, Enter"))
B.append(media("B05", "PLAY", "@@B05@@", "raid map, F3, pick up the schoolbag"))
B.append(media("B06", "PLAY", "@@B06@@", "drone: ? then !, bursts"))
B.append(media("B07", "PLAY", "@@B07@@", "hide behind a column, level none, state discovered"))
B.append(media("B08", "PLAY", "@@B08@@", "drone checks, looks around, patrols"))
B.append(media("B09", "PLAY", "@@B09@@", "screws, backpack app"))
B.append(media("B10", "PLAY", "@@B10@@", "light switch off and on"))
B.append(media("B11", "PLAY", "@@B11@@", "door, This PC, Locke, capture"))
B.append(media("B12", "PLAY", "@@B12@@", "one hand, walk out, Unlock failed, back to search"))
B.append(media("B13", "PLAY", "@@B13@@", "capture again, period, cycle, four digits"))
B.append(media("B14", "PLAY", "@@B14@@", "keypad code, handle, door opens"))
B.append(media("B15", "PLAY", "@@B15@@", "extraction zone 10 s, back to base"))
B.append(media("B16", "PLAY", "@@B16@@", "build a desk and a small crate; close the window"))
B.append(media("B17", "PLAY", "@@B17@@", "run2: start screen, furniture still there"))
B.append(media("B18", "PLAY", "@@B18@@", "run, jump, aim"))
B.append(media("B19", "PLAY", "@@B19@@", "backpack, thought pad memo, red pen, save"))
B.append(media("B20", "PLAY", "@@B20@@", "run3: open the crate, dismantle it, parts crate"))
B.append(media("B21", "PLAY", "@@B21@@", "run3: memo still there; eraser, Clear ink, Don't save, rename"))
B.append(media("B22", "PLAY", "@@B22@@", "run4: Quit on the start screen"))
B.append(media("B23", "PLAY", "@@B23@@", "test room: jump with landing dust, light switch; light dust specks not visible"))

# ── close ─────────────────────────────────────────────────────────────────────
B.append(remotion("BVDT", "VERDICT", "@@BVDT@@", "ClaudeVerdictArtifact",
    {"artifactTitle": "Verdict", "artifactHeading": f"walker-survival-shooting at {REV}: what was seen, what was not",
     "artifactLines": "@@BVDT_LINES@@"},
    [{"at": "0.05", "event": "artifact card"}, {"at": "0.25", "event": "lines in one by one"}],
    role_note="VERDICT — observed working vs defects vs untested vs planned; the human judges fun."))

B.append(remotion("BTURN", "YOUR_TURN", "@@BTURN@@", "ClaudeComposerAsk",
    {"greeting": "Your turn.", "topic": "EXTRACTION LOOP · YOUR TURN", "segment": TITLE,
     "command": ("Please use Walker to convert my game design document about an extraction game where the only way out is "
                 "a program on the player's tablet into a playable Godot project: one raid map, one guard, one locked door "
                 "whose code the player reads off a signal on the tablet, ten seconds in an extraction zone, and a save that "
                 "keeps what they brought home."),
     "runningText": "paste this into Claude…",
     "output": ["Experiment: walk out of the lock's range while the program works",
                "Predict first: does the attempt fail, and how does the player get back in?"],
     "folderLabel": "", "modelLabel": "Claude", "effortLabel": "Opus 5.5"},
    [{"at": "0.02", "event": "composer in"}, {"at": "0.3", "event": "prompt types"}, {"at": "0.85", "event": "two lines"}],
    role_note="YOUR TURN — prompt read aloud and discussed; Liam signs off here."))

B.append(remotion("BOUT", "OUTRO", f"{TITLE}. At Nik Bear Brown.", "ClaudeTitleOutro",
                  {"title": TITLE, "handle": "@NikBearBrown", "subline": "", "slug": SLUG},
                  [{"at": "0.1", "event": "title"}, {"at": "0.5", "event": "@NikBearBrown"}, {"at": "0.7", "event": "mascot"}],
                  kind="outro_voice", tail_silence_s=1.0, role_note="OUTRO-LOCK — spoken title + handle, 1 s silent tail, no jingle."))

# narration written after inspecting the takes (scripts/narration.json)
NAR = json.load(open(REEL / "scripts" / "narration.json", encoding="utf-8"))
for b in B:
    if b["narration_text"].startswith("@@"):
        b["narration_text"] = NAR[b["beat_id"]]
    p = b["shot"].get("remotion", {}).get("props", {})
    if p.get("artifactLines") == "@@BVDT_LINES@@":
        p["artifactLines"] = NAR["BVDT_LINES"]

old = {}
sheet_path = REEL / "beat_sheet.json"
if sheet_path.exists():
    old = {b["beat_id"]: b for b in json.load(open(sheet_path, encoding="utf-8"))["beats"]}
for b in B:
    b["estimated_duration_s"] = round(len(b["narration_text"].split()) / 2.6, 1)
    o = old.get(b["beat_id"])
    if o and o.get("narration_text") == b["narration_text"]:
        for k in ("audio_file", "actual_duration_s", "render_duration_s", "voice_s"):
            if k in o:
                b[k] = o[k]
        if b.get("lane") == "bookend" and "durationSeconds" in (o["shot"].get("remotion", {}).get("props", {})):
            b["shot"]["remotion"]["props"]["durationSeconds"] = o["shot"]["remotion"]["props"]["durationSeconds"]

play = [b["beat_id"] for b in B if b["act"] == "PLAY"]
meta = {"slug": SLUG, "title": TITLE, "topic": TOPIC, "skill": "godot-waikthrough", "mode": "walker",
        "style_preset": "claude", "palette": "claude", "channel": "claude-liam", "channel_title": "@NikBearBrown",
        "brand": "claude-liam", "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
        "greeting": "Ciao, Liam", "voice": "am_onyx", "voice_kokoro": "am_onyx", "engine": "kokoro", "clock": "narration",
        "register": "Teardown", "fps": 30, "aspect_ratio": "16:9", "width": 3840, "height": 2160, "captions": False,
        "ground": "#FAF9F5",
        "game": {"name": "walker-survival-shooting", "author": "Zhe Liu", "source_revision": REV, "docs_revision": DOCS,
                 "engine": "Godot 4.7.2.stable.official.ed1daf0bf",
                 "build_id": "d95d3efa17c10f373968246529119defcbf034b9ab564c44c4b3a93e70507bfb",
                 "game_path": "fall-2026/zhe-l/assignment-10/walker-survival-shooting (course repo)"},
        "segments": {"opening": ["B00", "B01"], "play": play, "close": ["BVDT", "BTURN", "BOUT"]},
        "note": ("All gameplay is scripted input (not a playtest) recorded with Godot Movie Maker at native 3840x2160 from an "
                 f"isolated copy of course-repo commit {REV} (see CAPTURE.md). The B00 prompt is an illustrative reconstruction. "
                 "No upload, publish or push.")}
json.dump({"metadata": meta, "beats": B}, open(sheet_path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(f"{len(B)} beats -> {sheet_path}; est {sum(b['estimated_duration_s'] for b in B):.0f} s")
