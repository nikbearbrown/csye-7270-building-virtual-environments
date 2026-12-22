#!/usr/bin/env python3
"""make_sheet.py — beat_sheet.json for the Assignment 10 Film 2 (godot-gdd, walker mode).

Body beats are GodotDesignBoard reading views (an exact GDD.md excerpt at b7b10e38, read from sources/GDD.md by
line number, beside status labels, cards and, where useful, a real engine frame or a real terminal frame), plus
three scripted-input gameplay clips and one terminal clip (media/<BID>.mp4 from prepare_media.py).
Images on boards are data URIs built by make_docs.py (docs/*.jpg). Cue phrases are resolved to seconds by
finish_audio.py after the narration is measured. Every claim is in FACTCHECK.md.
Run: python -I scripts/make_sheet.py   (keeps measured audio when the narration is unchanged)
"""
import base64
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
SLUG = "claude-liam-walker-survival-shooting-a10-gdd"
TITLE = "Why the Loop Came First"
TOPIC = "GODOT · GAME DESIGN DOCUMENT"
GAME_REV = "ea8df69b"
DOC_REV = "b7b10e38"
GDD = (REEL / "sources" / "GDD.md").read_text(encoding="utf-8").splitlines()
SPARSE = {"sparse_by_design": True, "sparse_reason": "Reading view: excerpt column + status + cards; text density is the point."}
MEDIA_QC = {"full_bleed": True,
            "contrast_regions": [{"label": "burned-in disclosure label", "box": [0.0, 0.93, 1.0, 1.0]}],
            "contrast_reason": "Edge-to-edge engine render or terminal frame; the essential text is the black disclosure strip.",
            "sparse_by_design": True,
            "sparse_reason": "Real frames of a dark subway map (the game's own lighting) or a terminal; the dark areas are the picture, not empty layout."}
EXCERPTS = []


def img(name):
    p = REEL / "docs" / f"{name}.jpg"
    if not p.exists():
        return ""
    return "data:image/jpeg;base64," + base64.b64encode(p.read_bytes()).decode()


def board(bid, line, status, dstatus, title, section, text, cards, cues=(), image=None, visual_label="", sections=()):
    excerpt = GDD[line - 1]
    EXCERPTS.append({"beat_id": bid, "start_line": line, "end_line": line, "text": excerpt})
    props = {"title": title, "section": section, "excerpt": excerpt,
             "source": f"GDD.md line {line} · course repo {DOC_REV} · game source {GAME_REV} · reconstructed reading view",
             "status": status, "visualLabel": visual_label or "Explanation (paraphrase, not a quote)",
             "excerptLabel": "GDD.md · EXACT EXCERPT", "layout": "image" if image else "cards",
             "cards": [{"label": a, "text": b} for a, b in cards]}
    if image:
        props["image"] = img(image)
    return {"beat_id": bid, "act": "BODY", "lane": "remotion", "proof_gate": "SHOW", "narration_text": text,
            "voice": "am_onyx", "engine": "kokoro", "design_status": dstatus, "qc": SPARSE,
            "gdd_sections": list(sections), "cue_phrases": list(cues), "image_name": image,
            "shot": {"type": "GRAPHIC", "source": "remotion", "visual_intent": f"Reading view of GDD.md line {line} beside {title}",
                     "show": [{"at": "0.05", "event": "excerpt and status in"}] +
                             [{"at": c, "event": f"card {i + 1} lights"} for i, c in enumerate(cues)],
                     "remotion": {"pattern": "GodotDesignBoard", "props": props}}}


def figure(bid, status, dstatus, title, text, cards, image, label, source, cues=()):
    props = {"title": title, "status": status, "image": img(image), "imageLabel": label, "source": source,
             "cards": [{"label": a, "text": b} for a, b in cards]}
    return {"beat_id": bid, "act": "BODY", "lane": "remotion", "proof_gate": "SHOW", "narration_text": text,
            "voice": "am_onyx", "engine": "kokoro", "design_status": dstatus, "qc": SPARSE,
            "cue_phrases": list(cues), "image_name": image,
            "shot": {"type": "GRAPHIC", "source": "remotion", "visual_intent": title,
                     "show": [{"at": "0.05", "event": "figure and status in"}] +
                             [{"at": c, "event": f"card {i + 1} lights"} for i, c in enumerate(cues)],
                     "remotion": {"pattern": "GodotDesignFigure", "props": props}}}


def media(bid, dstatus, text, intent, label):
    return {"beat_id": bid, "act": "BODY", "lane": "media", "proof_gate": "SHOW", "narration_text": text,
            "voice": "am_onyx", "engine": "kokoro", "design_status": dstatus, "role_note": label,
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
    "Ciao, this is Liam, in for Bear. The ask on screen: please use Walker to convert my game design document about a "
    "survivor with a military tablet into a playable Godot project. That prompt is an illustrative reconstruction, not a "
    "transcript. This game was not built with Walker. Zhe Liu designed it, Claude Code wrote the code, and Codex made the "
    "final walk and run animations."),
    "ClaudeComposerAsk",
    {"greeting": "Ciao, Liam", "topic": TOPIC, "segment": TITLE,
     "command": ("Please use Walker to convert my game design document about a survivor who lives in a subway base and "
                 "carries a military tablet into a playable Godot project: deploy into a raid map, avoid a patrol drone, "
                 "unlock the exit door with an app on the tablet, extract, and build furniture back at the base."),
     "runningText": "illustrative reconstruction · not a historical transcript",
     "output": ["Not built with Walker: designed by Zhe Liu; code by Claude Code; walk and run by Codex",
                f"Shown: game source {GAME_REV}, GDD.md at {DOC_REV}, Godot 4.7.2",
                "Game frames below are scripted input, labelled on screen"],
     "folderLabel": "", "modelLabel": "Claude", "effortLabel": "Opus 5.5"},
    [{"at": "0.02", "event": "composer card in"}, {"at": "0.28", "event": "the ask types in"},
     {"at": "0.80", "event": "three disclosure lines"}],
    role_note="COLD OPEN — illustrative reconstruction of a Walker prompt; never presented as historical."))

B.append(remotion("B01", "BLUF", (
    "Here is what was built: one full round of the core loop. A start screen, a base, a raid map with a patrol drone, "
    "a door you unlock with the tablet, ten seconds to extract, then furniture built back home. The design document "
    "has a hundred and thirty-eight features, and each carries one label: sixty tested, twenty implemented, forty-five "
    "proposed, thirteen waiting on a human decision. So a GDD is a ledger of claims, and we go back to it to see "
    "which claims have evidence."),
    "BrutalistHesitantWriter",
    {"text": "a GDD is a\nlist of features.", "triggerWords": "list, features", "replacementWords": "ledger, claims",
     "seed": "a10-gdd-b01", "face": "serif", "fontSize": 220, "lineSpacing": 2.6, "align": "center", "charMs": 26,
     "jitter": 18, "mistakeRate": 0, "hesitateWithin": 0, "hesitateBetween": 0},
    [{"at": "0.12", "event": "'a GDD is a / list of features.' types"}, {"at": "0.6", "event": "'list' -> 'ledger', 'features' -> 'claims'"}],
    lead_silence_s=0.8, role_note="BUILT-RESULT SUMMARY — hesitant writer; the correction is the film's core idea."))

# ── the GDD walk ──────────────────────────────────────────────────────────────
B.append(board("B02", 16, "FOUR LABELS · tested · implemented · proposed · human decision pending", "comparison",
    "One label per feature", "GDD · Status labels", (
    "Start with the labels, because the whole document hangs on them. Tested means in the game and covered by an "
    "automated test, named with its check count. Implemented means in the game, checked only by hand or by screenshot. "
    "Proposed means written down, not built. Human decision pending means the design itself is not settled. The excerpt "
    "says how the tested label was given: by searching the tests folder, not by guessing. And tests prove the assertions, "
    "not whether it is fun."),
    [("tested · 60", "in the game + an automated test (file, check count)"),
     ("implemented · 20", "in the game; hand test or screenshot only"),
     ("proposed · 45", "written in the design document, not in the game"),
     ("human decision pending · 13", "the design itself is not decided")],
    cues=["Tested means", "Implemented means", "Proposed means", "Human decision pending"],
    sections=["Status labels (one per feature)"]))

B.append(board("B03", 36, "HUMAN DECISION PENDING · all four gates", "pending",
    "Who signs off: four human gates", "GDD §1 Metadata", (
    "Section one is the metadata: Godot four point seven point two, an extraction shooter seen over the shoulder, "
    "Windows desktop as the export target, single player first and host-based co-op later. Then four human gates: "
    "vision, systems, world and scope. A Claude draft does not count as sign-off, and all four gates are still marked "
    "human decision pending. The one scope that is decided is this assignment's: on December twentieth, Zhe Liu chose "
    "the resource loop."),
    [("Metadata", "Godot 4.7.2 · third person · Windows desktop · single player first, co-op later"),
     ("Vision · Systems · World", "[to confirm] — the .docx sections 8.1 and 8.2 are still empty"),
     ("Scope", "Assignment 10 scope decided 2026-12-20: the resource loop; whole game [to confirm]")],
    cues=["Section one", "four human gates", "The one scope"],
    sections=["1. Metadata"]))

B.append(board("B04", 48, "COMPARISON · vision (proposed) vs this build (implemented)", "comparison",
    "The vision, and what this version plays", "GDD §2 Vision", (
    "The vision, in one sentence from the original design document: in a post-apocalyptic city, live hidden in the subway, build a "
    "stronghold, use a tablet to gather information and reach other people, then raid, pick up gear and extract. What this "
    "version lets you play is narrower, and the document says so in the same section: the protagonist cannot fire, the "
    "drone's bullets do no damage, and there is no death."),
    [("Playable in Assignment 10", "start screen → base → raid → Locke door → extract → build"),
     ("Not in this build", "the protagonist cannot fire; drone bullets do no damage; no death")],
    cues=["What this version", "cannot fire"], sections=["2. Vision"]))

B.append(board("B05", 58, "P-1 IMPLEMENTED · P-2 IMPLEMENTED · P-3 NOT YET · P-4 PARTIAL", "comparison",
    "Four pillars, one of them the core", "GDD §3 Design pillars", (
    "Four pillars. The first is the one this game is built around: the tablet is gameplay, not a menu, and different "
    "software changes what you can do. In this build that is the thought pad, the backpack software, and Locke, which "
    "you need to open the exit door. Pillar two, scavenging with little money, shows up as the resource loop. Pillar "
    "three, finding things as progression, has nothing in the game yet. Pillar four, loadout freedom, is four "
    "equipment slots and a grid backpack so far."),
    [("P-1 tablet is gameplay", "thought pad, backpack software, Locke opens the exit door"),
     ("P-2 extraction, supplies", "resource loop: pick up → extract → build; no currency"),
     ("P-3 finding = progression", "[to fill in] no progression system now"),
     ("P-4 loadout freedom", "four equipment slots, grid backpack; the rest not yet")],
    cues=["The first is", "Pillar two", "Pillar three", "Pillar four"],
    sections=["3. Design pillars"]))

B.append(board("B06", 66, "TESTED · raid, scavenge, extract, build — PROPOSED · tasks, trade — PENDING · death", "comparison",
    "The core loop, step by step", "GDD §4 Core loop", (
    "The core loop: prepare in the base, raid, explore, fight, scavenge, extract or die, then use the gains back at base. "
    "Assignment 10 built one full round of it. The table marks each step. Raid, scavenging, extraction and building "
    "are tested by the game-loop test, a hundred and twenty-five checks. Fighting is partial: only the drone fires. "
    "Tasks and trading are proposed. And death is a human decision still pending, because the medical system is not "
    "designed yet."),
    [("tested", "raid · scavenge · extraction · build (test_game_loop.gd, 125)"),
     ("partial", "fight: only the drone fires; base preparation: no loadout screen"),
     ("proposed", "tasks / trade (.docx 6.5, 8.5)"),
     ("human decision pending", "death (game-loop.md §4)")],
    cues=["Raid, scavenging", "Fighting is partial", "Tasks and trading", "And death"],
    sections=["4. Core loop"]))

S = f"SCRIPTED INPUT · NOT A PLAYTEST · {GAME_REV}"
B.append(media("B07", "observed", "@@B07@@", "take loop: start screen, stand up, walk to the SouthLeft tunnel, F: Deploy, map choice", S))
B.append(media("B08", "observed", "@@B08@@", "take loop: raid map with F3, walk to the Locke door, lock panel, keypad, handle, door opens", S))
B.append(media("B09", "observed", "@@B09@@", "take loop: extraction countdown, back at base, B build menu, ghost, placed", S))

B.append(board("B10", 386, "TESTED · test_drone_brain.gd 51 · test_drone_audit.gd 14 · cost_drone_brains.gd 6", "implemented",
    "The technique: the drone's state machine", "GDD §12 · F-92 · ASSIGNMENT 9 TECHNIQUE", (
    "Now the technique from Assignment 9, as it works in the finished game. The drone is a finite state machine with "
    "three states: Patrol; Suspicious, with a question mark; Discovered, with an exclamation mark and three-round bursts. "
    "Seeing is three checks in order: distance, angle, then rays to nine points on the body. And it does not flicker: "
    "once Discovered, it counts ten seconds out of sight, then flies to the last place it saw you, stays three "
    "seconds, and only then returns to Patrol."),
    [("Patrol → Suspicious", "a glimpse, or a footstep within 10 m: question mark"),
     ("Suspicious → Discovered", "a clear sighting: exclamation mark and three-round bursts"),
     ("Discovered → Suspicious", "10 s fully out of sight: fly to check"),
     ("Suspicious → Patrol", "3 s at the last confirmed position")],
    cues=["Patrol;", "Discovered, with", "once Discovered", "stays three"],
    sections=["6. Mechanics"]))

B.append(board("B11", 163, "TESTED · audit test_drone_audit.gd 14 PASS (real run, isolated copy)", "observed",
    "The audit: hidden on screen, still seen", "GDD §6 M-10 edge cases", (
    "What may its tests read? The test contract in the change brief says: only the drone's read-only get-state, "
    "and the positions of the drone and the player. Then the audit, "
    "a case Assignment 9 never met: at a lock panel the game hides your body on your own screen. Does that hide you "
    "from the drone? Predicted: no. At six and a half metres, panel open, every point stayed exposed and the drone went "
    "to Discovered."),
    [("Panel closed", "6.53 m · exposed 1.000 · level 2 (discovered)"),
     ("Panel open", "6.53 m · exposed 1.000 · level 2 · brain enters discovered")],
    cues=["Predicted: no", "panel open"], image="term_audit",
    visual_label="REAL OUTPUT · test_drone_audit.gd · isolated copy of " + GAME_REV + " · 2026-12-21"))

B.append(board("B12", 411, "TESTED · test_save_files.gd 83 · test_game_loop.gd (save moments)", "implemented",
    "Save rules, written before the code", "GDD §12 · F-113 (rules: CHANGE-BRIEF §3)", (
    "Saving. These rules were written into the change brief before any save code existed. Four JSON files. Each writes "
    "its version first, and loading reads the version before anything else. A broken file is renamed dot corrupt and "
    "kept. A file from a newer version is never read and never overwritten. Every file is written to a temp file first, "
    "and only when all of them succeed are they renamed into place. Nothing is saved in the raid map. In the exported "
    "game, the saves sit beside the exe."),
    [("version first", "read before any other field; newer → never overwritten"),
     ("corrupt", "renamed <name>.json.corrupt and kept; defaults used"),
     ("temp, then rename", "every .tmp written; all succeed → renamed one by one"),
     ("where and when", "base only (leave, extract, 10 min, close) · save\\ beside the exe")],
    cues=["writes its version", "A broken file", "temp file first", "Nothing is saved"],
    sections=[]))

B.append(media("B13", "observed", "@@B13@@", "terminal: real run of test_save_files.gd in the isolated copy", "REAL OUTPUT"))

B.append(board("B14", 274, "TESTED · test_game_loop.gd 125 (focus, seat, camera) — the look: human", "comparison",
    "The start screen, changed by a human eye", "GDD §12 · F-12", (
    "The start screen. The document records a change. The character first sat on the platform edge, legs hanging. On "
    "December twenty-first Zhe Liu looked at it, called it ugly, and moved the seat to the steps, where standing "
    "straight up looks natural. The test checks that focus starts on Start game, that the character sits in the seat, "
    "and that the camera turns behind. It could not say the pose looked wrong."),
    [("Judged by a person", "platform-edge pose rejected; steps chosen (2026-12-21)"),
     ("Tested", "focus on Start game · seated · camera turns behind in about 1 s")],
    cues=["December twenty-first", "The test checks"]))

B.append(board("B15", 205, "TESTED · S-1 body + brain · S-6 test_layer_boundaries.gd 48", "implemented",
    "Systems: body, brain, backend, layers", "GDD §7 · SYSTEMS", (
    "Underneath sit the systems. Every character is a body and a brain: the brain fills in an intent each physics "
    "frame, and the body carries it out. The player and future human enemies share one body. A backend holds files, "
    "gear and furniture as plain data with unique IDs, and other code only sends it requests. Apps on the tablet may "
    "not touch the game window; a layer-boundary test with forty-eight checks guards that."),
    [("S-1 body and brain", "the brain fills in an intent each physics frame; the body carries it out"),
     ("S-2, S-3 backend", "files, gear, furniture as plain data + unique IDs"),
     ("S-6 three layers", "host, system and app; test_layer_boundaries.gd 48 checks")],
    cues=["body and a brain", "A backend", "Apps on the tablet"],
    sections=["7. Systems"]))

B.append(board("B16", 467, "TECHNICAL · tests vs human judgement kept apart · R-10 on record", "comparison",
    "What a test cannot prove", "GDD §14 Technical · §15 Risks", (
    "The technical section ends with a rule worth keeping: human judgment and automated tests stay apart. Picture, "
    "feel and fun can only be judged by a person. The risks section says it again, about its own tests: the game-loop "
    "test places the character directly at positions, so it cannot prove you can walk there, or that the picture is "
    "right. That one was covered by Zhe Liu playing it."),
    [("Engine", "Godot 4.7.2 · Forward+ · Jolt · D3D12 · 1 unit = 1 m"),
     ("R-10", "the test places the protagonist directly: cannot prove 'can walk there'"),
     ("Handled by", "Zhe Liu playing it (2026-12-21)")],
    cues=["human judgment", "The risks section", "That one was covered"],
    sections=["14. Technical", "15. Risks"]))

B.append(board("B17", 232, "IMPLEMENTED · raid map 1 (material positions [to confirm])", "implemented",
    "World and characters", "GDD §9 World · §11 Characters", (
    "The world is two copies of one subway station: the base, and raid map one, which is the Assignment 9 drone test "
    "map used as it is. One drone patrols an eleven by thirteen metre rectangle, and the positions of the materials are "
    "placeholders. The characters section is just as plain: the item spreadsheet gives the drone health twenty and "
    "armour, but in the game the drone has no health, and the protagonist cannot fire."),
    [("World", "base + raid map 1 (the A9 map), both subway stations"),
     ("Characters", "spreadsheet: patrol_UAV health 20; game: no health, cannot be destroyed")],
    cues=["One drone patrols", "The characters section"],
    sections=["9. World", "11. Characters"]))

B.append(board("B18", 219, "PROPOSED · progression G-1–G-5 · PENDING · G-6 curve, factions", "proposed",
    "Empty on purpose: progression and story", "GDD §8 Progression · §10 Narrative", (
    "Progression: none at all in the game now. Narrative: the original document has a background, a system built "
    "to restrain AI, called the Scarecrow's Gun, and a virus that broke society into small strongholds, but there is no story text in "
    "the game. On December twentieth Zhe Liu postponed story and factions. These sections are empty by decision. They "
    "are not gaps for a draft to fill."),
    [("Progression", "no progression system; G-1–G-5 proposed, curve pending"),
     ("Narrative", "background in .docx 2.1; story postponed 2026-12-20"),
     ("Not invented", "Claude added no faction, story or numbers (GDD header)")],
    cues=["Progression", "Narrative", "empty by decision"],
    sections=["8. Progression", "10. Narrative"]))

B.append(board("B19", 80, "HUMAN DECISION PENDING · PX-1 to PX-6 [to confirm]", "pending",
    "Experience goals, still to confirm", "GDD §5 Player experience goals", (
    "The experience goals carry a flag as well. The original document has no such section. Claude laid out six from "
    "Zhe Liu's own words: raids are tense, the world does not pause while the tablet is open, players connect the clues "
    "themselves with no waypoints, the puzzles are hard on purpose. Whether these are the goals is marked to confirm."),
    [("PX-2", "the game does not pause when the tablet is open (.docx 5.8)"),
     ("PX-4", "players connect the clues themselves, no waypoints"),
     ("PX-5", "hardcore puzzles; the difficulty is intentional")],
    cues=["does not pause", "connect the clues", "hard on purpose"],
    sections=["5. Player experience goals"]))

B.append(board("B20", 94, "FEEL VALUES · exported variables, not measured 'good' values", "implemented",
    "Mechanics: numbers are feel values", "GDD §6 Mechanics", (
    "Each mechanic lists purpose, input, state, rules, output, at least three edge cases, scope, and evidence. The "
    "numbers are feel values from exported variables, not measured good values. Walking at one and a half metres a "
    "second, running at six. A lock that sends its code as a looping signal, which you read on the tablet in Locke. "
    "Extraction after a full ten seconds behind the open door."),
    [("M-01 move", "walk 1.5 m/s · run 6 m/s · footsteps = 10 m noise"),
     ("M-09 Locke", "FSK signal, one frequency per digit; pick the period"),
     ("M-11 extraction", "door open + a full 10 s in the extraction point")],
    cues=["Walking at", "A lock that", "Extraction after"]))

B.append(board("B21", 442, "TOTALS · 60 tested · 20 implemented · 45 proposed · 13 pending = 138", "comparison",
    "The feature list and its appendices", "GDD §12 · Appendix A · Appendix B", (
    "The feature list gives every row one label. Sixty tested, twenty implemented, forty-five proposed, thirteen "
    "pending: a hundred and thirty-eight in all. Appendix A lists the test files and their counts from the final runs, "
    "and Appendix B lists which feature carries which label. A passing suite closes the tested rows only. It does not "
    "close the forty-five proposed ones, or the thirteen decisions."),
    [("Appendix A", "29 game test files, run twice before repacking, identical"),
     ("Appendix B", "every F-number under its label"),
     ("Still open", "45 proposed + 13 human decisions")],
    cues=["Appendix A", "Appendix B", "A passing suite"],
    sections=["12. Feature list (one label per feature)", "Appendix A: test list (2026-12-21, `after-pack/summary.tsv`, the whole suite run twice before repacking, runs 1 and 2 identical)",
              "Appendix B: feature IDs by status"]))

B.append(board("B22", 451, "NON-GOAL · no pause (design decision, multiplayer)", "comparison",
    "A non-goal is a design decision", "GDD §13 Non-goals", (
    "Non-goals are design too: no open world, no PvP, no pausing. The assignment's menu line said start, play, pause "
    "and quit. Zhe Liu's answer is in the test report: the game has been designed with multiplayer in mind from the start, and if it "
    "is multiplayer, how would you change different people's time? So there is a start menu and no pause menu."),
    [("Not doing", "open world · PvP · pausing · base NPCs (for now)"),
     ("Not this time", "bullet damage · death · crafting bench · carried weight · factions"),
     ("Menu", "start screen with Start / Quit; quit in the base saves first")],
    cues=["no open world", "Zhe Liu's answer", "So there is"],
    sections=["13. Non-goals"]))

B.append(board("B23", 440, "DECLARED: EXPORT-READY · F-138 stays 'implemented' (not in the automated tests)", "observed",
    "The export state, and its evidence", "GDD §12 · F-138 (TEST-REPORT §8)", (
    "The declared state is export-ready. One Windows Desktop preset that leaves out the tests folder. The pack lists "
    "four hundred eighty-two files, none from tests. Thirty-seven scenes have identical node counts in the project and "
    "in the pack. That check exists because the first export silently dropped fifty-nine nodes, the tablet and the "
    "drone's sight points among them, while every test in the editor passed. The exported build starts with zero "
    "errors, and Zhe Liu played a whole round of it."),
    [("Pack", "482 files · 0 in tests/ · 37 scenes, node counts identical"),
     ("Human check", "a full round of the exported build, played by Zhe Liu")],
    cues=["four hundred eighty-two", "played a whole round"], image="term_export",
    visual_label="REAL FILES · export-logs/ at " + GAME_REV + " (sha256.txt, pack_listing.tsv, node counts)"))

B.append(figure("B24", "PITCH LEDGER · Assignment 8 said 'will exist' → 3 delivered · 2 changed · 1 dropped", "comparison",
    "The pitch ledger", (
    "Now the pitch ledger. The Assignment 8 pitch listed six things that would exist. Delivered: the thought pad, "
    "though its undo became clear screen, because the eraser is small and one stroke can be long; file operations; and "
    "the Windows build with a test report. Changed: the world-changing app became Locke, the unlock minigame, and "
    "walking with the tablet raised works one-handed only. Dropped for now: the faction testimony and the quest, "
    "because there is no story yet."),
    [("Delivered · 3", "thought pad · file ops · build + report"),
     ("Changed · 2", "Locke instead of USB · tablet one-handed"),
     ("Dropped · 1", "faction testimony + quest, postponed")],
    "doc_ledger", "DOCUMENT · TEST-REPORT.md §10 at " + DOC_REV,
    "Sources: assignment-8/pitch/PROJECT-BRIEF.md 'Will exist' · assignment-10 TEST-REPORT.md §10 · README.md · course repo " + DOC_REV,
    cues=["Delivered:", "Changed:", "Dropped for now"]))

B.append(board("B25", 488, "HUMAN DECISION PENDING · 40 open questions in §16", "pending",
    "Decisions only a person can make", "GDD §16 Open questions", (
    "Section sixteen lists forty open questions, and its first line is the rule: all of them are Zhe Liu's design, "
    "and Claude does not answer them. Who the target players are. What is lost on death, and where you respawn. How "
    "many extraction points, and what they cost. Which factions exist. They stay blank in this film too."),
    [("1 · target players", ".docx 1.2 [to fill in]"),
     ("20 · death", "what is lost, where to respawn [to confirm]"),
     ("2 · extraction points", "number, positions, conditions [to fill in]"),
     ("19 · factions", "GDD 2.2 [to fill in]")],
    cues=["target players", "lost on death", "extraction points", "Which factions"],
    sections=["16. Open questions"]))

B.append(board("B26", 585, "COMPARISON · 16 disagreements listed, the .docx left unchanged", "comparison",
    "Where the document and the game disagree", "GDD Appendix C · Revision history", (
    "Last, Appendix C lists sixteen places where the original document and the game disagree, without fixing either. "
    "One example: the original enemy design has five states, normal, questioning, alert, spotted and engaging. The "
    "game has three; search and alert come later. The revision history says this is version one, drafted by Claude "
    "from Zhe Liu's documents on December twenty-first, to be settled after review."),
    [("Appendix C", "16 items: pillars, drive letters, health, weight, AI states…"),
     ("Revision history", "version 1, 2026-12-21, drafted by Claude, to be settled after review")],
    cues=["One example", "The revision history"],
    sections=["Appendix C: places where the .docx and the current game disagree (listed for me; Claude did not change the .docx)", "Revision history"]))

# ── verdict, your turn, outro ─────────────────────────────────────────────────
B.append(remotion("BVDT", "VERDICT", (
    "The verdict. The checks settle the tested rows, and nothing else; purpose, scope and whether it is worth playing "
    "stay human. Five supervisory capacities, from Zhe Liu's own records, with the citation on screen. Problem "
    "formulation: the save rules went into the change brief, commit D eight E eight six E nine five, before any save "
    "code; saving only in the safe base keeps the raid dangerous. Tool orchestration: stages in order, Claude on code, "
    "Codex on animation; after Claude overwrote a Blender file Codex had saved, restored from a backup, records and "
    "scoped prompts mattered more. Plausibility auditing: the first run animation passed every walk test, yet in play "
    "the legs bent backwards; the fixed animation is in commit E A eight D F six nine B. Interpretive judgment: the "
    "start pose moved to the steps, and the rail collision went, because people step over rails. Executive "
    "integration: one game since Assignment 2, the tablet as its core in the Assignment 8 pitch, and the loop before "
    "the story."),
    "ClaudeVerdictArtifact",
    {"artifactTitle": "Verdict",
     "artifactHeading": f"Five supervisory capacities · game source {GAME_REV} · docs {DOC_REV}",
     "artifactLines": [
         "PF · Save rules written in CHANGE-BRIEF and committed before any save code (d8e86e95); no saving in the raid keeps the danger.",
         "TO · Ordered stages, Claude on code, Codex on animation; Claude overwrote Codex's xz_anim5.blend, restored from backup (2026-12-21).",
         "PA · The first run animation passed every walk test; in play the legs bent backwards; fixed by xz_anim13 (ea8df69b).",
         "IJ · Start pose moved to the steps; rail collision removed because people step over rails (ea8df69b).",
         "EI · One game since Assignment 2 (f0f1f37); tablet as core (zhe-l-a8); the resource loop before story (A10)."]},
    [{"at": "0.05", "event": "artifact card"}, {"at": "0.2", "event": "five capacity lines in, one by one"}],
    role_note="VERDICT — the five supervisory capacities, each cited by commit or tag; the user's own records."))

YT = ("Please use Walker to convert my game design document about a survivor who runs every raid from a tablet into a "
      "playable Godot project. Then revise one design hypothesis: players can find the extraction point without a "
      "marker. Specify its test: one new player, one round, what we watch, and which result rejects it.")
B.append(remotion("BHTF", "YOUR_TURN", (
    "Your turn. Here is the prompt; read it with me. " + YT + " That last part is the point. In this game the "
    "hypothesis failed the first time Zhe Liu played: every test passed, but there was no way to tell where the "
    "extraction point was. Write "
    "down what result would prove you wrong before you watch anyone play. Liam, in for Bear."),
    "ClaudeComposerAsk",
    {"greeting": "Your turn.", "topic": "GAME DESIGN · YOUR TURN", "segment": TITLE, "command": YT,
     "runningText": "paste this into Claude…",
     "output": ["Before play: write the result that would reject the hypothesis",
                "After play: keep the test's verdict apart from your own judgement"],
     "folderLabel": "", "modelLabel": "Claude", "effortLabel": "Opus 5.5"},
    [{"at": "0.02", "event": "composer in"}, {"at": "0.3", "event": "prompt types"}, {"at": "0.85", "event": "two checks"}],
    role_note="YOUR TURN — prompt read aloud and discussed; Liam signs off here."))

B.append(remotion("BOUT", "OUTRO", f"{TITLE}. At Nik Bear Brown.", "ClaudeTitleOutro",
                  {"title": TITLE, "handle": "@NikBearBrown", "subline": "", "slug": SLUG},
                  [{"at": "0.1", "event": "title"}, {"at": "0.5", "event": "@NikBearBrown"}, {"at": "0.7", "event": "mascot"}],
                  kind="outro_voice", tail_silence_s=1.0, role_note="OUTRO-LOCK — spoken title + handle, 1 s silent tail, no jingle."))

FILL = json.load(open(REEL / "scripts" / "fill.json", encoding="utf-8")) if (REEL / "scripts" / "fill.json").exists() else {}
for b in B:
    if b["narration_text"].startswith("@@"):
        b["narration_text"] = FILL.get(b["beat_id"], "PLACEHOLDER")

old = {}
sheet_path = REEL / "beat_sheet.json"
if sheet_path.exists():
    old = {b["beat_id"]: b for b in json.load(open(sheet_path, encoding="utf-8"))["beats"]}
for b in B:
    b["estimated_duration_s"] = round(len(b["narration_text"].split()) / 2.6, 1)
    o = old.get(b["beat_id"])
    if o and o.get("narration_text") == b["narration_text"]:
        for k in ("audio_file", "actual_duration_s", "voice_s"):
            if k in o:
                b[k] = o[k]
        rem_o = o["shot"].get("remotion", {}).get("props", {})
        rem = b["shot"].get("remotion")
        if rem and "durationSeconds" in rem_o:
            rem["props"]["durationSeconds"] = rem_o["durationSeconds"]
            if "cues" in rem_o:
                rem["props"]["cues"] = rem_o["cues"]

meta = {"slug": SLUG, "title": TITLE, "topic": TOPIC, "skill": "godot-gdd", "mode": "walker",
        "style_preset": "claude", "palette": "claude", "channel": "claude-liam", "channel_title": "@NikBearBrown",
        "brand": "claude-liam", "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
        "greeting": "Ciao, Liam", "voice": "am_onyx", "voice_kokoro": "am_onyx", "engine": "kokoro", "clock": "narration",
        "register": "Teardown", "fps": 30, "aspect_ratio": "16:9", "width": 3840, "height": 2160, "captions": False,
        "ground": "#FAF9F5",
        "game": {"name": "walker-survival-shooting", "source_revision": GAME_REV, "docs_revision": DOC_REV,
                 "engine": "Godot 4.7.2.stable.official.ed1daf0bf",
                 "game_path": "fall-2026/zhe-l/assignment-10/walker-survival-shooting (course repo)",
                 "gdd": "GDD.md at " + DOC_REV},
        "note": ("Gameplay is scripted input recorded with Godot Movie Maker at native 3840x2160 from an isolated copy of "
                 "course-repo commit ea8df69b (see CAPTURE.md). Terminal output is from real runs on 2026-12-21 in that copy. "
                 "Boards are reconstructed reading views of GDD.md at b7b10e38 with exact excerpts. The B00 prompt is an "
                 "illustrative reconstruction. No upload, publish or push.")}
json.dump({"metadata": meta, "beats": B}, open(sheet_path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(EXCERPTS, open(REEL / "scripts" / "excerpts.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(f"{len(B)} beats -> {sheet_path}; est {sum(b['estimated_duration_s'] for b in B):.0f} s; words {sum(len(b['narration_text'].split()) for b in B)}")
