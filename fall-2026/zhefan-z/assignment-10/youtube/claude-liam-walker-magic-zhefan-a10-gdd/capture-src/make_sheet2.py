#!/usr/bin/env python3
"""Author film 2's beat_sheet.json (agent): godot-gdd, walker. Excerpts are read from GDD.md by line number, verbatim.
Keeps audio/render fields of beats whose narration (and props) did not change, matched by narration text."""
import json, re, sys
from pathlib import Path

REEL = Path(sys.argv[1])
GDD = Path(sys.argv[2])
LINES = GDD.read_text(encoding="utf-8").splitlines()
TITLE = "The Little Flame Witch: Why It Is Built This Way"
SLUG = "claude-liam-walker-magic-zhefan-a10-gdd"
REV = "57df00642"


def ex(a, b):
    return "\n".join(LINES[a - 1:b])


EXCERPTS = []


def board(bid, status_word, design_status, note, text, section, lines, status, label, cards, cues, src, est,
          layout="cards"):
    a, b = lines
    EXCERPTS.append({"beat_id": bid, "start_line": a, "end_line": b, "text": ex(a, b)})
    return {"beat_id": bid, "act": "BODY", "design_status": design_status, "role_note": note,
            "narration_text": text, "voice": "am_onyx", "engine": "kokoro", "estimated_duration_s": est,
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion",
                     "show": [{"at": "0.0", "event": f"excerpt GDD.md:{a}-{b}"},
                              {"at": "0.2", "event": f"status: {status}"}] +
                             [],
                     "remotion": {"pattern": "GodotDesignBoard", "props": {
                         "title": status_word, "section": section, "excerpt": ex(a, b), "source": src,
                         "status": status, "visualLabel": label, "layout": layout,
                         "cards": [{"label": l, "text": t} for l, t in cards], "cues": cues,
                         "durationSeconds": est}}}}


def g(bid, act, note, text, pattern, props, show, est):
    return {"beat_id": bid, "act": act, "role_note": note, "narration_text": text, "voice": "am_onyx",
            "engine": "kokoro", "estimated_duration_s": est,
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion",
                     "show": [{"at": a, "event": e} for a, e in show],
                     "remotion": {"pattern": pattern, "props": props}}}


QC = {"full_bleed": True,
      "contrast_regions": [{"label": "segment label (scripted input / replay / held frame, take, frames, revision, "
                                     "scratch save)", "box": [0.66, 0.085, 0.93, 0.185]}],
      "contrast_reason": "Gameplay is the game's own dark 640x360 canvas scaled x6, not a flat card: the whole-frame "
                         "average-ink heuristic measures the dark cave. The essential text this film adds is the "
                         "segment label; its box is measured here. Game text is inspected by eye (_qc/REPORT.md)."}


def cap(bid, note, text, segs, show, est):
    return {"beat_id": bid, "act": "BODY", "design_status": "observed", "role_note": note, "narration_text": text,
            "voice": "am_onyx", "engine": "kokoro", "estimated_duration_s": est,
            "shot": {"type": "CAPTURE", "class": "SHOW", "source": "capture", "treatment": "none",
                     "show": [{"at": a, "event": e} for a, e in show],
                     "capture": {"segments": segs, "features": []}},
            "qc": QC}


def R(take, a, b):
    return dict(kind="real", take=take, **{"from": a, "to": b})


def S(take, a, b, f):
    return dict(kind="slow", take=take, factor=f, **{"from": a, "to": b})


def H(take, f):
    return dict(kind="hold", take=take, frame=f)


CAPNOTE = ("Game evidence: the same-revision captures of film 1 (scripted input, Movie Maker, rev 57df00642), reused "
           "with their hashes (gdd-evidence.json); segments labelled on screen; built by capture-src/build_media.py.")


WORDS = {}
_wp = REEL / "mp3" / "words.json"
if _wp.exists():
    _w = json.loads(_wp.read_text(encoding="utf-8"))
    WORDS = {k: [(w["text"], w["startFrame"] / _w["fps"]) for w in v] for k, v in _w["beats"].items()}
CUE_NOTE = {}


def _norm(t):
    return re.sub(r"[^a-z0-9]", "", t.lower())


def cue(*pairs):
    """Each card is lit on the first word of its phrase, at the word's aligned start (runtime/scripts/align.py,
    mp3/words.json), 0.1 s early. Before alignment exists, cues are spread evenly (placeholder)."""
    return [{"at": p, "card": c} for p, c in pairs]


def bind_cues(bid, props):
    words = WORDS.get(bid)
    out, start = [], 0
    for c in props["cues"]:
        ph = [_norm(x) for x in c["at"].split()] if isinstance(c["at"], str) else None
        if ph is None:
            out.append(c); continue
        at = None
        if words:
            toks = [_norm(w) for w, _ in words]
            for i in range(start, len(toks) - len(ph) + 1):
                if toks[i:i + len(ph)] == ph:
                    at, start = max(0.0, round(words[i][1] - 0.1, 2)), i + 1
                    break
            if at is None:
                raise SystemExit(f"{bid}: cue phrase not found in aligned words: {c['at']!r}")
        else:
            at = round(2.0 + 4.0 * c["card"], 2)
        CUE_NOTE.setdefault(bid, []).append((c["at"], at))
        out.append({"at": at, "card": c["card"]})
    props["cues"] = out


beats = [
    g("B00", "ASK", "Walker B00 - ClaudeComposerAsk, an illustrative reconstruction (labelled), not a transcript; the "
      "real inputs were GDD.md (version 2.0 and its A10 update) and CHANGE-BRIEF.md. Output lines are counts from the "
      "committed records.",
      "Jambo, this is Liam, in for Bear. Today, the design behind a finished student game: Zhefan's Assignment Ten, "
      "The Little Flame Witch. The first film showed what the game does. This one walks its game design document: "
      "why it is specified that way, and what the evidence says. The prompt on screen is an illustrative "
      "reconstruction, not a transcript.",
      "ClaudeComposerAsk",
      {"greeting": "Jambo, Liam", "topic": "WALKER · GODOT GDD", "segment": "Illustrative reconstruction, not a transcript",
       "command": "Please use Walker to convert my game design document about The Little Flame Witch, an HD-2D cave "
                  "action game where a young witch aims fireballs through a cold cave to reach the great wolf that "
                  "guards it, into a playable Godot project, and tell me which of its promises the build keeps.",
       "runningText": "illustrative reconstruction · the real input was GDD.md and CHANGE-BRIEF.md",
       "folderLabel": "walker-magic-zhefan", "modelLabel": "Claude", "effortLabel": "High",
       "output": ["GDD: version 2.0 (2026-11-21) and its A10 update.",
                  "Pitch ledger: 4 delivered, 4 changed, 3 dropped; 4 added.",
                  "Every section mapped; proposed kept apart from tested."]},
      [("0.02", "composer card"), ("0.12", "greeting 'Jambo, Liam'"), ("0.28", "the reconstructed ask types"),
       ("0.75", "three lines from the records")], 22),

    g("B01", "BLUF", "Walker summary - built, proposed, why return to the GDD. Hesitant writer corrects 'shipped' to "
      "'revised'.",
      "What was built: two rooms, level one and the great wolf's den, played in 2D in front of a real 3D cave; a "
      "title, a pause menu, three story scenes, a saved best time, and a Windows export that Zhefan played. What "
      "remains proposed: a boss theme and three more sounds. What was dropped: the heal spell, the traps, the "
      "campfire. Why return to the document? Because a pitch is a set of hypotheses, and this film keeps proposed, "
      "implemented, tested, and human decisions apart.",
      "BrutalistHesitantWriter",
      {"contextTitle": "Why return to the GDD",
       "text": "The pitch was shipped.\nFour delivered, four changed, three dropped.\nA proposal is not a passing test.",
       "triggerWords": "shipped", "replacementWords": "revised", "fontSize": 80, "lineSpacing": 2.6,
       "align": "center", "seed": "SEED", "mistakeRate": 2, "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8,
       "durationSeconds": 30, "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5"},
      [("0.1", "'The pitch was shipped.' types"), ("0.35", "'shipped' struck, 'revised' typed"),
       ("0.7", "the ledger line and the rule settle")], 30),

    board("B02", "Six Labels", "comparison", "The A10 update's label vocabulary, used on every beat after this one.",
          "First, the vocabulary. The document's Assignment Ten update labels every item by its evidence. Proposed: in "
          "the design, not built. Implemented: in the code and scenes, with no automated check of its own. Tested: "
          "checked by a committed test through the real game loop. Human-checked: Zhefan played it and recorded it. "
          "Human decision pending: it waits on Zhefan. And dropped: decided against, with the reason given. Everything "
          "above that update is version two point oh, kept as written.",
          "Assignment 10 update · Labels", (144, 147), "COMPARISON · SIX LABELS, KEPT APART",
          "The labels this film uses for every claim", [
              ("Proposed", "in the design, not built"),
              ("Implemented", "in code and scenes; no check of its own"),
              ("Tested", "a committed test, through the real game loop"),
              ("Human-checked / pending / dropped", "Zhefan played and recorded it / it waits on Zhefan / decided against, with the reason")],
          cue(('Proposed', 0), ('Implemented', 1), ('Tested', 2), ('Human-checked', 3)), "GDD.md:136-147 (A10 update, added by Claude Code at Zhefan's "
          "request; above it, version 2.0 as written)", 26),

    board("B03", "The Vision", "comparison", "Vision: proposed vs implemented vs tested vs the human verdict.",
          "The vision, in one sentence: a short action run for players who like aiming and reading enemies; a small "
          "fire in a big dark; wolves that warn before they strike. Version two point oh promised two to three levels, "
          "and campfires to restart from. What exists is two rooms, and a fall or zero HP reloads the room. The run "
          "from title to end screen is tested by input. Whether it delivers the feeling is Zhefan's to say; after "
          "playing the exported game, Zhefan's words were: feels good.",
          "Vision (the game in brief)", (11, 11), "COMPARISON · IMPLEMENTED, TESTED; THE FEELING IS ZHEFAN'S",
          "What was promised, what exists, who judges it", [
              ("Proposed (v2.0)", "two to three levels; back to the level start or the last campfire"),
              ("Implemented", "two rooms; a pit or 0 HP reloads the room"),
              ("Tested", "test_session: title to end screen, by input"),
              ("Human-checked", "the exported game: \"feels good\" (Zhefan's words, translated in the record)")],
          cue(('Version two point oh promised', 0), ('What exists', 1), ('tested by input', 2), ("Zhefan's to say", 3)), "GDD.md:9-11 · test_session (9 checks) · "
          "PLAYTEST-2026-12-12.md, third session", 28),

    board("B04", "Design Pillars", "comparison", "Pillars 2 and 3 quoted; each pillar's rule and evidence.",
          "The pillars. Every failure is fair: so every attack warns first. The great wolf's wind-up lasts forty-five "
          "ticks, red when a hit can interrupt it, gold when it is armoured, and the rules test checks it at three "
          "frame rates. Readable at a glance, even muted: so the warnings, INTERRUPT, ARMOURED and the two cooldown "
          "bars are visual, and Zhefan checked them with the sound off. The other two, fire as the only warmth and a "
          "small witch against a big threat, are implemented in the look and the sizes, and judged by eye.",
          "1. Design pillars", (16, 17), "COMPARISON · TWO TESTED, TWO JUDGED BY EYE",
          "Each pillar, the rule it produced, and its evidence", [
              ("2 · Every failure is fair", "45-tick red or gold wind-up · test_boss_rules R2, 36 checks × 30/60/144"),
              ("3 · Readable, even muted", "INTERRUPT!, ARMOURED, two bars · human-checked, sound off"),
              ("1 · Fire is the only warmth", "warm lights on a cold cave · implemented, judged by eye"),
              ("4 · Small witch, big threat", "the great wolf at twice the size · implemented")],
          cue(('Every failure is fair', 0), ('Readable at a glance', 1), ('fire as the only warmth', 2), ('a small witch', 3)), "GDD.md:13-18 · test_boss_rules · test_move_feedback · "
          "PLAYTEST-2026-12-12.md, third session", 30),

    board("B05", "The Core Loop", "comparison", "Loop: moment to moment tested; the sitting and the reason to replay "
          "changed.",
          "The core loop. Moment to moment: move, jump, aim and fire, and read a wolf's growl. That is built and "
          "tested: a hit during the small wolf's growl cancels its lunge, and a hit during the great wolf's red "
          "wind-up staggers it. In one sitting, the plan ran through a campfire and a chest; both were dropped, so "
          "level one leads straight to the great wolf. And the reason to come back changed: version two point oh had "
          "no save, and now a best time is saved.",
          "2. Core gameplay loop", (22, 22), "COMPARISON · TESTED; CHANGED",
          "The loop at three time scales", [
              ("Moment to moment", "tested: growl cancel (S1), red interrupt (R3)"),
              ("In one sitting", "changed: no campfire or chest; level 1 → the great wolf"),
              ("Why come back", "changed: a saved best time (S4), new in A10")],
          cue(('Moment to moment', 0), ('In one sitting', 1), ('the reason to come back', 2)), "GDD.md:20-24 · test_wolf · test_pin_behaviour · test_boss_rules", 26),

    board("B06", "Experience Goals", "comparison", "G1-G4 with their A10 statuses; G3 still a pending human judgement.",
          "Four experience goals, four different answers. Small but capable, when a fireball cancels a lunge: tested, "
          "and human-checked. Safe and warm at a campfire: dropped with the campfire. Tension at the great wolf's "
          "entrance: implemented, with a before scene, but no person has recorded whether it creates tension; that is "
          "pending. Relief when it falls: implemented, and human-checked in part.",
          "3. Player experience goals", (28, 31), "COMPARISON · TESTED, DROPPED, PENDING",
          "A10.2: one goal per card", [
              ("G1 Small but capable", "tested; human-checked"),
              ("G2 Safe and warm", "dropped, with the campfire"),
              ("G3 Tension at the entrance", "implemented; human decision pending"),
              ("G4 Relief at the end", "implemented; human-checked in part")],
          cue(('Small but capable', 0), ('Safe and warm', 1), ('Tension at', 2), ('Relief when', 3)), "GDD.md:26-31 · GDD.md A10.2 (lines 159-166)", 24),

    board("B07", "Core Mechanics", "comparison", "Mechanics: the cast row quoted; the changed interval, the added dash, "
          "the hiding place, the dropped two.",
          "The mechanics. Cast was built in Assignment Seven, as quoted. Two things changed after Zhefan's playtests. "
          "In the boss room the fireball interval is doubled, from point three five to point seven seconds, because "
          "in Zhefan's first playtest, holding attack won. And a dash was added on Shift: a tenth of a second, sixty pixels, no damage while "
          "it lasts, two seconds to recover. The rock became a hiding place that stops her fireballs and the wolf's "
          "body. Heal and interact were dropped.",
          "4. Core mechanics", (40, 40), "COMPARISON · TESTED; CHANGED; ADDED; DROPPED",
          "A10.3: M3, M4, M5 and the dropped two", [
              ("M3 Cast", "0.35 s in level 1 · 0.70 s in the boss room (revision 4) · test_boss_cooldown"),
              ("M4 Dash, added", "6 ticks, 60 px, invulnerable, 2.0 s cooldown · test_dash, 14 checks × 3 rates"),
              ("M5 Hide behind the rock", "stops her fireballs and the wolf's body · test_rock_hiding"),
              ("M6 Heal, M7 Interact", "dropped (time)")],
          cue(('Cast was built', 0), ('a dash was added', 1), ('The rock became', 2), ('Heal and interact', 3)), "GDD.md:33-43 · GDD.md A10.3 (lines 168-183) · "
          "CHANGE-BRIEF revisions 4-6", 30),

    cap("B08", CAPNOTE, "The two moves that make the fight, observed in a scripted take from the first film. A hit during "
        "the red wind-up: a stagger, and INTERRUPT. And the dash: on the wind-up's forty-third tick, through the wolf "
        "as its lunge begins, with no damage. Both are tested at three frame rates. Whether the dash makes the game "
        "easy again is still open in the document.",
        [S("session", 2990, 3050, 4), R("session", 3050, 3240), S("session", 3240, 3330, 4), H("session", 3329)],
        [("0.0", "replay at 1/4: red wind-up, hit, INTERRUPT!"), ("0.25", "real time: gold, ARMOURED, behind the rock"), ("0.45", "replay at 1/4: the dash through the lunge")],
        20),

    board("B09", "The Great Wolf", "comparison", "Systems: the boss as proposed vs as built (a behaviour tree), tested, "
          "human-checked.",
          "The systems. Version two point oh proposed the great wolf as the small wolves' state machine, scaled up. "
          "It became a behaviour tree, written from scratch in Assignment Nine, in priority order: die, stagger, "
          "attack, the hit chase, the sight chase, patrol. Its rules, R one to R eight, are thirty-six checks at "
          "three frame rates. And Zhefan checked it in play: at the edge of its sight, and coming out during a chase, "
          "it reacted as expected.",
          "5. Systems", (48, 48), "COMPARISON · PROPOSED → IMPLEMENTED, TESTED, HUMAN-CHECKED",
          "From the proposed state machine to the tree in the game", [
              ("Proposed (v2.0)", "the same state machine, scaled up"),
              ("Implemented (A9)", "a behaviour tree: Die › Stagger › Attack › Hit chase › Sight chase › Patrol"),
              ("Tested", "test_boss_rules R1–R8: 36 checks × 30/60/144"),
              ("Human-checked", "\"it reacted as I expected\" (third session)")],
          cue(('proposed the great wolf', 0), ('It became a behaviour tree', 1), ('Its rules', 2), ('Zhefan checked it', 3)), "GDD.md:45-52 · great_wolf_tree.gd · PLAYTEST-2026-12-12.md",
          28, layout="flow"),

    cap("B10", CAPNOTE, "Here it is in the finished game, from a third scripted launch with the debug view on. Hidden "
        "behind the rock, it patrols. Seen beyond its range: a seeded pause, the chase, the wind-up, and the lunge "
        "stops at the rock. Then hit: it chases without sight, reaches the rock, and never attacks a player it cannot "
        "see. Then it patrols again.",
        [R("chase", 1240, 1290), S("chase", 1290, 1470, 2), S("chase", 1650, 1720, 2), R("chase", 1720, 1900), H("chase", 1899)],
        [("0.0", "sight chase: pause, chase, wind-up, the lunge stops at the rock"),
         ("0.45", "hit chase: on to the rock, no wind-up, patrol")], 18),

    board("B11", "The Audit", "comparison", "The audit: Zhefan's prediction, the run-2 finding, the fix, the "
          "prediction holding after (HANDOFF runs 2-3).",
          "Zhefan's audit. Before any fix, Zhefan predicted that after a hit, with the witch hidden behind the rock, the "
          "wolf would stand by without attacking. The audit, run on the Assignment Nine code, said no: the wolf walked "
          "into the rock, its eye ended up inside the rock's box, and a ray that starts inside a shape ignores it, so "
          "it saw through and wound up at tick ninety-six. Zhefan decided the fix: the rock blocks sight even from "
          "inside, and stops the great wolf's body. Rerun after the fix: a hundred and eighty ticks of chase, no "
          "wind-up, then patrol. The prediction holds.",
          "Assignment 10 update · S2", (190, 190), "COMPARISON · PREDICTED, FAILED, FIXED, HELD",
          "The audit's before and after (audit_hide_after_hit, 60 fps)", [
              ("Prediction (Zhefan, brief §7)", "hit, then hide: it stands by, no attack"),
              ("Audit, run 2: did not hold", "into the rock, eye inside its box, saw through: TELEGRAPH@96 from 143 px"),
              ("Fix (Zhefan's decision, revisions 2-3)", "sight blocked from inside; the rock stops its body · "
               "fc0919d74; six A9 checks rewritten, approved (e89ff9546)"),
              ("After: held", "CHASE@36 ×180, PATROL@216 · test_boss_rock_sight, 12 checks × 3")],
          cue(('Zhefan predicted', 0), ('The audit', 1), ('Zhefan decided the fix', 2), ('Rerun after the fix', 3)), "logs/a10-run2/…/audit_hide_after_hit · "
          "logs/a10-run3/audit_hide_after_hit_rock-stops-wolf · HANDOFF runs 2-3 · CHANGE-BRIEF revisions 2-3", 36,
          layout="flow"),

    board("B12", "World and Progression", "comparison", "Sections 6 and 7: two rooms, the heal spell dropped, the "
          "world's one rule kept.",
          "The world and its progression. One cold cave, told in two to three short levels, the plan said, with a heal "
          "spell found in a chest at the end of level one. What exists: level one, with a pit and a small wolf, and "
          "the great wolf's den. The heal spell, the traps and a third level were dropped for time; the chest stands "
          "in the 3D Gallery instead. The world's one rule stays: warmth comes only from fire.",
          "6. Progression · 7. World and environment", (60, 60), "COMPARISON · CHANGED; DROPPED; KEPT",
          "Planned course vs built rooms (a diagram, not a level screenshot)", [
              ("Proposed", "cave mouth → deeper tunnels → the den; a heal spell in a chest"),
              ("Built", "level 1 (a pit, a small wolf) → the den; the 3D Gallery"),
              ("Dropped (time)", "heal spell, spikes and boulder, a third level"),
              ("Kept", "warmth comes only from fire")],
          cue(('two to three short levels', 0), ('What exists', 1), ('were dropped', 2), ("The world's one rule", 3)), "GDD.md:54-66 · CHANGE-BRIEF section 6", 26),

    board("B13", "Story and Characters", "comparison", "Sections 8 and 9: three scenes plus the tips card; characters "
          "implemented.",
          "The story, as quoted, planned four short scenes. Three were built: the opening, the great wolf telling her to "
          "turn back, and the wolf letting her pass. The campfire scene went with the campfire. A tips card was added "
          "before the boss. All of them are skippable, and tested by input. The characters are implemented: the "
          "witch's sprites, the wolves, and the great wolf at twice the size, with Zhefan's generated portraits.",
          "8. Narrative · 9. Characters", (70, 70), "COMPARISON · CHANGED; ADDED; TESTED",
          "Four planned scenes, three built, one card added", [
              ("Built", "opening · before · after · test_story_scenes (10 checks)"),
              ("Dropped", "the campfire scene, with the campfire"),
              ("Added (revision 6)", "the tips card · test_tips_card (7 checks × 3)"),
              ("Characters", "sprites (A2), the great wolf ×2, portraits generated (A8 art)")],
          cue(('Three were built', 0), ('The campfire scene', 1), ('A tips card', 2), ('The characters are implemented', 3)), "GDD.md:68-76 · GDD.md A10.5", 24),

    board("B14", "Art Direction", "comparison", "Art: the HD-2D style changed to a backdrop by Zhefan's decision; the "
          "look implemented; two items dropped.",
          "The art direction asked for sprites standing in a lit, low-poly 3D cave. Section fifteen named the risk, and "
          "the fallback: keep the 2D gameplay, and make the cave a backdrop. Zhefan chose the fallback, and insisted "
          "the cave stay, calling it this game's feature. So the 3D cave is drawn behind both rooms and the title, with "
          "depth of field, fog, light shafts, fire light and the Assignment Three props. Hit-stop and a boss title "
          "card were dropped.",
          "10. Art direction", (80, 80), "COMPARISON · CHANGED (ZHEFAN'S DECISION); IMPLEMENTED; DROPPED",
          "From the planned style to the built look", [
              ("Proposed", "sprites in a 3D cave, tilted camera"),
              ("Changed", "the 3D cave behind the 2D play (the section-15 fallback)"),
              ("Implemented", "DOF, fog, shafts, fire light, the A3 props · human-checked look"),
              ("Dropped", "hit-stop, a boss title card")],
          cue(('asked for sprites', 0), ('the fallback', 1), ('So the 3D cave', 2), ('Hit-stop', 3)), "GDD.md:78-84 · GDD.md A10.6 · CHANGE-BRIEF 4b, revision 5",
          30),

    cap("B15", CAPNOTE, "The backdrop, observed in the first film's take. In level one, the cave moves behind the 2D "
        "layer as she walks, with the crystals and the chest in it. In the boss room, the rock is the Assignment "
        "Three rock, matching its collider.",
        [R("session", 990, 1240), R("session", 2860, 3100), H("session", 3099)],
        [("0.0", "level 1: parallax behind the 2D layer"), ("0.5", "the boss room and the rock")], 12),

    board("B16", "Sound and Music", "comparison", "Sound: SND1 tested and heard; SND2 proposed; sound follows state.",
          "Sound. The quoted rule is that sound follows game state and never decides it, and that each event sounds "
          "different. The music loop and five effects from Assignment Two are in, tested, and Zhefan played the "
          "exported game with the sound on. The boss theme, the growl, the boulder's rumble and the campfire crackle "
          "are still proposed, not built.",
          "11. Sound and music", (90, 90), "COMPARISON · TESTED; PROPOSED",
          "What is heard, and what is only planned", [
              ("Tested", "music loop, five effects · test_audio 13, test_sound_triggers 11"),
              ("Human-checked", "played with the sound on (third session)"),
              ("Proposed, not built", "boss theme, growl, boulder rumble, campfire crackle")],
          cue(('and five effects', 0), ('Zhefan played', 1), ('The boss theme', 2)), "GDD.md:86-90 · GDD.md A10.6 SND1-SND2", 20),

    board("B17", "Ledger: Delivered", "comparison", "Pitch ledger, delivered items with evidence.",
          "Now the pitch ledger, item by item. Four were delivered. The great wolf boss, tested and played. A title and "
          "an end screen, tested by input from the title to the end. The Windows export, played by Zhefan. And a test "
          "report for the slice, which a stranger can rerun with one script.",
          "12. Feature list · ledger", (235, 235), "DELIVERED · 4 OF 11",
          "The A8 pitch's 'will exist' list: delivered", [
              ("The great-wolf boss", "test_boss_*; playtests"),
              ("A title and an end screen", "test_title_menu 13, test_end_screen 7, test_session 9"),
              ("The Windows export", "release built; played by Zhefan"),
              ("A test report", "TEST-REPORT.md; scripts/run-all.sh")],
          cue(('The great wolf boss', 0), ('A title and an end screen', 1), ('The Windows export', 2), ('a test report', 3)), "CHANGE-BRIEF section 6 · README ledger · GDD.md A10.7", 18),

    board("B18", "Ledger: Changed", "comparison", "Pitch ledger, changed items with the reason.",
          "Four changed. The two to three 3D cave levels became two rooms, 2D in front of a 3D cave. The sprites placed "
          "in 3D stand in front of it instead, and inside it only in the 3D Gallery. The look kept depth of field, fog, "
          "light and sparks, and dropped hit-stop and the title card. And the four story scenes became three, plus "
          "a tips card.",
          "12. Feature list · ledger", (231, 231), "CHANGED · 4 OF 11",
          "Changed, with the reason", [
              ("3D cave levels, HD-2D camera", "two rooms; a 3D cave behind (the risk's fallback)"),
              ("Sprites placed in 3D", "in front of the cave; inside only in the Gallery"),
              ("The look", "DOF, fog, light, sparks, shake; no hit-stop, no title card"),
              ("Four story scenes", "three, plus the tips card")],
          cue(('two to three 3D cave levels', 0), ('The sprites placed', 1), ('The look kept', 2), ('four story scenes', 3)), "CHANGE-BRIEF section 6 · FRICTIONAL A10 'Changed pitch "
          "items'", 22),

    board("B19", "Ledger: Dropped and Added", "comparison", "Pitch ledger, dropped items (reason: time) and the four "
          "additions not in the pitch.",
          "Three were dropped, all for time: the heal spell, the spikes and boulder, and the chest-and-campfire rest "
          "point, though the chest appears in the 3D Gallery. And four things were added that the pitch never named, "
          "after Zhefan found the game read well but played thin: the dash, the read-the-move text, two cooldown bars, "
          "and the tips card.",
          "12. Feature list · ledger", (248, 248), "DROPPED · 3 OF 11 · ADDED · 4",
          "Dropped (reason), and added (not in the pitch)", [
              ("Dropped: the heal spell", "time"),
              ("Dropped: spikes and a rolling boulder", "time"),
              ("Dropped: chest-and-campfire rest", "time; the chest is in the 3D Gallery"),
              ("Added (revision 6)", "dash · INTERRUPT!/ARMOURED · two bars · tips card")],
          cue(('the heal spell', 0), ('the spikes', 1), ('the chest-and-campfire', 2), ('four things were added', 3)), "CHANGE-BRIEF section 6, revision 6 · GDD.md A10.7", 20),

    board("B20", "Out of Scope, Revised", "comparison", "Section 13: 'no save system' revised by Zhefan's decision; the "
          "rules written before the code (PF).",
          "Out of scope, version two point oh said: no save system. Zhefan revised that: save exactly one thing, the "
          "best time to defeat the great wolf. And the save rules were written into the brief before any save code "
          "existed: the brief commit first, the save code a run later. Everything else stays out: multiplayer, "
          "levelling, a web export, and saving progress.",
          "13. Out of scope", (109, 109), "COMPARISON · REVISED BY ZHEFAN'S DECISION",
          "From 'no save' to one saved number", [
              ("v2.0", "no save system"),
              ("Zhefan's decision (brief §3)", "save one thing: the best fight time"),
              ("Rules before code", "3e434ba75 (brief) before e868a4379 (save code)"),
              ("Still out", "multiplayer · levelling · web export · saving progress")],
          cue(('no save system', 0), ('Zhefan revised', 1), ('the save rules were written', 2), ('Everything else stays out', 3)), "GDD.md:106-112 · CHANGE-BRIEF section 3 · git log", 22),

    board("B21", "The Save Rules", "comparison", "Save rules and their tests; the real folder untouched (hash lists); "
          "human-checked quit and relaunch.",
          "The rules. One file, version one, the best time in whole physics ticks, so nothing rounds. Version is read "
          "first. A missing file means no best time. A corrupt one warns, is kept under another name, and is treated "
          "as none. A newer version is never overwritten. An unwritable folder keeps the best in memory. Seven suites, "
          "fifty-six checks, test those cases. Every run points the app data folder at a scratch folder, and the real "
          "save folder's ninety-six files hash the same before and after. Zhefan quit, relaunched, and saw the best "
          "time on the title.",
          "Assignment 10 update · S4", (192, 192), "COMPARISON · TESTED; HUMAN-CHECKED; REAL FOLDER UNTOUCHED",
          "CHANGE-BRIEF section 3, and what checks it", [
              ("Format", "{\"version\":1,\"best_ticks\":N} · version read first · ticks, not seconds"),
              ("Cases", "missing · corrupt (kept as .corrupt.json) · newer (never overwritten) · unwritable (in memory)"),
              ("Tests", "test_save_*: 7 suites, 56 checks · tmp, then rename"),
              ("The real folder", "96 files, byte-identical before and after · APPDATA → scratch")],
          cue(('One file', 0), ('A missing file', 1), ('Seven suites', 2), ('Every run points', 3)), "CHANGE-BRIEF section 3 · logs/a10-run7/start (SUMMARY, "
          "real-userdir lists) · PLAYTEST-2026-12-12.md", 36),

    board("B22", "Where the Rock Meets the Save", "comparison", "Zhefan's observation from play (human decision), with "
          "scripted evidence beside it, not in place of it (GDD A10.8b).",
          "Where the rock meets the save rules, Zhefan's observation from playing the exported game: if you hide "
          "behind the rock and wait for the cooldowns, the best time gets longer; to get a good time you have to "
          "combine the skills. The rock is safe; the best time rewards risk. The scripted evidence agrees, and sits "
          "beside it. Hiding never wins: twenty-one or twenty-two casts, the wolf still at ten HP, at all three rates. The fights "
          "that win peek out: six hundred and thirty-one ticks, and seven hundred and seventy-five. The first film's "
          "skill route took six hundred and eight. A script, not a person.",
          "Assignment 10 update · A10.8b", (266, 267), "HUMAN DECISION (ZHEFAN'S) · SCRIPTED EVIDENCE BESIDE IT",
          "Zhefan's words first; the scripts' numbers second", [
              ("Zhefan, from play", "the rock is safe; the best time rewards risk"),
              ("Audit: hiding", "never wins · 21–22 casts, wolf HP 10 · 30/60/144 (run 5)"),
              ("Peek-out fights (input only)", "631 ticks (10.52 s) · 775 (12.92 s) · 451 before revision 5"),
              ("This film pair's skill route", "608 ticks (10.13 s) · scripted, not a person")],
          cue(("Zhefan's observation", 0), ('Hiding never wins', 1), ('The fights that win', 2), ("The first film's", 3)), "GDD.md:261-279 · PLAYTEST-2026-12-12.md · "
          "logs/a10-run5/after-hiding-rewrites · tests/save_fight.gd · film 1 capture-src/session-result.txt", 38),

    board("B23", "Export State", "comparison", "Section 14: the export (preset, pack listing, release SHA-256, Zhefan's "
          "play); the frame-rate target not measured at 1080p.",
          "The technical target: a Windows desktop build. The export preset is committed: Windows Desktop, Forward "
          "plus, no credentials. The pack listing was checked three times; the third pack is right: two hundred and "
          "thirty-seven files, nothing from tests, teach, youtube or logs, no markdown. The release program's SHA "
          "two-fifty-six begins eight two A D three seven. Zhefan double-clicked it and played a full session: "
          "export-ready, verified by a person. Frame time was measured at six-forty by three-sixty, not at the "
          "document's 1080p target.",
          "14. Technical requirements", (117, 117), "COMPARISON · EXPORT-READY, PLAYED BY ZHEFAN",
          "From preset to a person's play", [
              ("Preset", "Windows Desktop · Forward+ · no credentials (8a47dbc89)"),
              ("Pack listing", "pack 3: 237 files · no tests/, teach/, youtube/, logs/, *.md"),
              ("Release", "walker-magic.exe 82ad37c2…afeb3 · .pck 8a170403…1dbc"),
              ("Played by Zhefan", "double-clicked, sound on, a full session")],
          cue(('The export preset', 0), ('The pack listing', 1), ("The release program's", 2), ('Zhefan double-clicked', 3)), "TEST-REPORT.md section 5 · logs/a10-run6/export · "
          "PERFORMANCE.md · PLAYTEST-2026-12-12.md", 34, layout="flow"),

    board("B24", "Risks", "comparison", "Section 15: the 3D risk resolved by its fallback; the look's cost measured.",
          "The risks. The biggest, as quoted: moving the 2D game into 3D could break what worked. The fallback the "
          "document named was taken, and every earlier suite kept its count. Scope: two levels, as the plan allowed. "
          "And the cost of the look was measured: in the boss room, about point seven milliseconds a frame with the "
          "backdrop, point three five without, at six-forty by three-sixty.",
          "15. Risks", (124, 124), "COMPARISON · RESOLVED BY THE FALLBACK; MEASURED",
          "Each risk and what happened", [
              ("2D into 3D", "fallback taken; every earlier suite kept its count (runs 4, 5)"),
              ("Scope", "two levels, as the plan allowed"),
              ("Cost of the look", "boss room 0.692 ms vs 0.345 ms a frame · 640×360, not 1080p")],
          cue(('The biggest', 0), ('Scope', 1), ('the cost of the look', 2)), "GDD.md:122-126 · PERFORMANCE.md · HANDOFF runs 4-5", 24),

    board("B25", "Open Questions", "pending", "Section 16 and A10.9: three answered by play; D1 still pending.",
          "The open questions. Backdrop or 3D bodies: backdrop. Two levels or three: two. Do the sprites read under "
          "depth of field: Zhefan's look checks say yes. The later ones, on the warnings, the export and the edge of "
          "sight, were closed by Zhefan's play. One stays open, as quoted: does the dash make the game easy again? "
          "Zhefan's words on the best time point at an answer, but the document does not claim one.",
          "16. Open questions · A10.9", (287, 287), "HUMAN DECISION PENDING · D1",
          "What play answered, and what it did not", [
              ("Answered", "a backdrop · two levels · sprites readable (look checks)"),
              ("Done by play", "D2 · D3 · D4 (third session)"),
              ("Pending", "D1: does the dash make it easy again?")],
          cue(('Backdrop or 3D bodies', 0), ('The later ones', 1), ('One stays open', 2)), "GDD.md:128-132 · GDD.md A10.9 (lines 281-297)", 22),

    g("B26", "CLOSE", "Who owns what (WalkerGodotSetup comparison): AI organizes and checks; the human owns purpose, "
      "scope, fairness and worth.",
      "Who owns what. The AI organized the requirements, traced every claim to a file or a log, ran the checks, and "
      "made these films. Claude dot A I drafted the brief's text from Zhefan's decisions; Claude Code built and "
      "tested. Zhefan owns the purpose and the scope: every revision, the ledger's changes and drops, the rock as a "
      "hiding place, the cave as the game's identity. And Zhefan owns the judgements no check can make: whether it "
      "is fair, readable, and worth playing.",
      "WalkerGodotSetup",
      {"mode": "comparison", "title": "Who owns what",
       "sparkLine": f"Design shown: GDD.md 2.0 + A10 update · game rev {REV}.",
       "source": "CHANGE-BRIEF.md authorship line and revisions · FRICTIONAL.md 'Who did what (A10)'",
       "labels": ["AI", "Zhefan"],
       "details": ["· organized requirements; traced claims to files\n· ran the checks; made these films\n"
                   "· claude.ai: drafted the brief from decisions\n· Claude Code: built and tested",
                   "· purpose and scope: every revision\n· the ledger's changes and drops\n"
                   "· the rock as a hiding place; the cave\n· fair, readable, worth playing"],
       "selected": 1, "cueSeconds": [0.8, 14.0], "durationSeconds": 30},
      [("0.05", "left: AI"), ("0.45", "right: Zhefan")], 30),

    g("B27", "VERDICT", "Verdict - the five capacities, each with its moment and commit exactly as FRICTIONAL.md has them.",
      "Verdict, in the five capacities, each with its moment as Zhefan's record has it. P A, Plausibility Auditing: "
      "the Assignment Nine playtest, where every test passed and play found the gaps; the chase and the run cycle "
      "answered it. P F, Problem Formulation: the great wolf's rules, R one to R eight, written before any code; and "
      "the save rules, before the save code. T O, Tool Orchestration: the order of the runs, each starting from the "
      "handoff and rerunning every suite, from run one to run six. I J, Interpretive Judgment: the rock as a hiding "
      "place, defence only. E I, Executive Integration: the HD-2D cave, kept as the game's identity.",
      "ClaudeVerdictArtifact",
      {"artifactTitle": "Verdict", "artifactHeading": "Five capacities, five moments.",
       "brandLabel": "walker-magic-zhefan",
       "artifactLines": [
           "PA · Plausibility Auditing: the A9 playtest; the chase (f305e33d1, 91e99346e), the run cycle "
           "(72d0cfe97, 9e53dad52).",
           "PF · Problem Formulation: R1–R8 before code (2d2c74246); save rules (3e434ba75) before save code "
           "(e868a4379).",
           "TO · Tool Orchestration: A10's runs in order, each from HANDOFF.md, every suite rerun (3e549b025, run 1, "
           "to 85b5972e2, run 6).",
           "IJ · Interpretive Judgment: the rock as a hiding place (4938d3b79; bfa1a413e, test_rock_hiding).",
           "EI · Executive Integration: the HD-2D cave (99576a30e, 8ee902143, b0ebc6eb9, 7fb24ffc5)."]},
      [("0.05", "Verdict"), ("0.2", "the five capacities, one per line")], 36),

    g("B28", "HANDOFF", "Your Turn - a bounded prompt to revise one design hypothesis and specify its test; Liam signs "
      "off before the outro.",
      "Your turn. Here is a bounded prompt. Please use Walker to revise one design hypothesis in my GDD: G three, "
      "tension at the great wolf's entrance, is implemented but no person has judged it. Rewrite it as one claim a "
      "playtest could reject, name what a tester must see or say, and write that play check. Do not change the game. "
      "The experiment is the check, run with one player who has never seen it. Liam, in for Bear.",
      "ClaudeComposerAsk",
      {"greeting": "Your turn.", "topic": "WALKER · YOUR TURN", "segment": "one hypothesis, one test",
       "command": "Please use Walker to revise one design hypothesis in my GDD: G3, \"tension at the great wolf's "
                  "entrance\", is implemented but no person has judged it. Rewrite it as one claim a playtest could "
                  "reject, name what a tester must see or say, and write that play check. Don't change the game.",
       "runningText": "reading GDD.md A10.2 …", "folderLabel": "assignment-10",
       "modelLabel": "Claude", "effortLabel": "High",
       "output": ["One hypothesis: G3.", "A claim a playtest could reject.", "The check, before any change."],
       "animateTyping": True},
      [("0.05", "greeting 'Your turn.'"), ("0.15", "prompt types"), ("0.75", "three lines")], 26),
]
outro = g("B29", "OUTRO", "Regular outro - ClaudeTitleOutro, exact title, @NikBearBrown, slug-seeded mascot. Spoken "
          "per the upstream OUTRO-LOCK (brutalist.art ecb6343, locked 2026-09-18): the exact title and the handle, "
          "then a 1.0 s silent hold; no jingle, music or effect (CHECKS-REPORT.md).",
          f"{TITLE}. At Nik Bear Brown.", "ClaudeTitleOutro", {"title": TITLE, "slug": SLUG},
          [("0.0", "exact title"), ("0.3", "@NikBearBrown, mascot below")], 6)
outro.update(kind="outro_voice", outro_tail_s=1.0)
beats.append(outro)

for b in beats:
    pr = b["shot"].get("remotion", {}).get("props", {})
    if pr.get("cues") and any(isinstance(c["at"], str) for c in pr["cues"]):
        bind_cues(b["beat_id"], pr)
        b["cue_binding"] = "word-timed: each card lit at its phrase's first aligned word (mp3/words.json), 0.1 s early"
        d = b.get("actual_duration_s") or b["estimated_duration_s"]
        b["shot"]["show"] += [{"at": str(round(c["at"] / d, 2)), "event": f"card {c['card'] + 1} lit (word-timed)"}
                              for c in pr["cues"]]
    if pr.get("cueSeconds") and b["beat_id"] in ("B26",):
        tmp = {"cues": [{"at": "The AI organized", "card": 0}, {"at": "Zhefan owns the purpose", "card": 1}]}
        bind_cues(b["beat_id"], tmp)
        pr["cueSeconds"] = [c["at"] for c in tmp["cues"]]
        b["cue_binding"] = "word-timed (mp3/words.json)"
ssum = sum(map(ord, SLUG))
for b in beats:
    p = b["shot"].get("remotion", {}).get("props", {})
    if p.get("seed") == "SEED":
        p["seed"] = str(ssum)

old = {}
sp = REEL / "beat_sheet.json"
if sp.exists():
    for b in json.loads(sp.read_text(encoding="utf-8"))["beats"]:
        old[b["narration_text"]] = b
KEEP = ("audio_file", "actual_duration_s", "audio_note", "audio_mixed_sha256", "render_duration_s")
for b in beats:
    o = old.get(b["narration_text"])
    if o and o["beat_id"] != b["beat_id"]:
        o = None
    if o:
        for k in KEEP:
            if k in o:
                b[k] = o[k]
    rem = b["shot"].get("remotion")
    if rem and "durationSeconds" in rem["props"] and "actual_duration_s" in b:
        rem["props"]["durationSeconds"] = int(b["actual_duration_s"] + 1.5)
    if o and rem and (o["shot"].get("remotion") or {}).get("props") == rem["props"] and \
            "rendered" in o["shot"]["remotion"]:
        rem["rendered"] = o["shot"]["remotion"]["rendered"]

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": "WALKER · GODOT GDD", "kind": "gdd-explainer", "skill": "godot-gdd",
    "modifier": "walker", "brand": "claude-liam", "register": "Teardown",
    "audience": "game designers and Godot programmers; the CSYE 7270 reviewer",
    "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude",
    "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "contain", "captions": False, "greeting": "Jambo, Liam",
    "greeting_note": f"hello lexicon: Jambo (Swahili); not Merhaba (A9) or Hej (film 1). Wagwan check: sum(slug) = "
                     f"{ssum}, mod 10 = {ssum % 10}" + (": a Wagwan slot for Bear, but Wagwan stays Bear's and Liam "
                     "never takes it." if ssum % 10 == 0 else ", not a Wagwan reel (and Wagwan is Bear's only)."),
    "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
    "document": {"path": "GDD.md (assignment-10 root)", "version": "2.0 (2026-11-21) + Assignment 10 update "
                 "(2026-12-12, A10.8b and A10.9 evening notes)", "lines": len(LINES)},
    "game": {"name": "walker-magic-zhefan", "revision": REV,
             "game_folder_tree": "2cedd9e162d1a23ef0f74f16fd7e491f57d611af (identical at 8a47dbc89)",
             "engine": "Godot 4.7.2-stable (ed1daf0bf), Forward+, Windows"},
    "note": "A10 film 2 (agent, Brutalist godot-gdd, walker modifier). Document views are reconstructed reading views "
            "(GodotDesignBoard, labelled) with exact excerpts; game evidence is film 1's same-revision scripted "
            "captures, labelled. Design status on every BODY beat. No upload."},
    "beats": beats}
sp.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
(REEL / "capture-src").mkdir(exist_ok=True)
(REEL / "capture-src" / "excerpts.json").write_text(json.dumps(EXCERPTS, indent=1, ensure_ascii=False) + "\n",
                                                    encoding="utf-8")
print(len(beats), "beats;", len(EXCERPTS), "excerpts; slug sum", ssum)
