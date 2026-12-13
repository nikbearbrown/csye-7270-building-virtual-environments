#!/usr/bin/env python3
"""Author film 1's beat_sheet.json (agent). Keeps audio fields of beats whose narration did not change."""
import json, sys
from pathlib import Path

REEL = Path(sys.argv[1])
TITLE = "The Little Flame Witch, Played From Launch"
SLUG = "claude-liam-walker-magic-zhefan-a10-walkthrough"
REV = "57df00642"

QC = {"full_bleed": True,
      "contrast_regions": [{"label": "segment label (scripted input / replay / held frame, take, frames, revision, "
                                     "scratch save)", "box": [0.66, 0.085, 0.93, 0.185]}],
      "contrast_reason": "Gameplay is the game's own dark 640x360 canvas scaled x6, not a flat card: the whole-frame "
                         "average-ink heuristic measures the dark cave. The essential text this film adds is the "
                         "segment label (SCRIPTED INPUT / LABELLED REPLAY / HELD FRAME, the take, the capture frames, "
                         "the revision, the scaling, the scratch save); its box is measured here. The game's own menu, "
                         "HUD and dialogue text is game content, inspected by eye (_qc/REPORT.md, agent visual review)."}


def g(bid, act, note, text, pattern, props, show, est):
    return {"beat_id": bid, "act": act, "role_note": note, "narration_text": text, "voice": "am_onyx",
            "engine": "kokoro", "estimated_duration_s": est,
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion",
                     "show": [{"at": a, "event": e} for a, e in show],
                     "remotion": {"pattern": pattern, "props": props}}}


def c(bid, note, text, segs, features, show, est, take_note=None):
    b = {"beat_id": bid, "act": "SHOW", "role_note": note, "narration_text": text, "voice": "am_onyx",
         "engine": "kokoro", "estimated_duration_s": est,
         "shot": {"type": "CAPTURE", "class": "SHOW", "source": "capture", "treatment": "none",
                  "show": [{"at": a, "event": e} for a, e in show],
                  "capture": {"segments": segs, "features": features}},
         "qc": QC}
    return b


def R(take, a, b, **k):
    return dict(kind="real", take=take, **{"from": a, "to": b}, **k)


def S(take, a, b, f):
    return dict(kind="slow", take=take, factor=f, **{"from": a, "to": b})


def H(take, f, n=None):
    d = dict(kind="hold", take=take, frame=f)
    if n:
        d["frames"] = n
    return d


CAP = "Real captured play, scripted input; segments labelled on screen (real time / labelled replay / held frame). " \
      "Built by capture-src/build_media.py; frame-exact to render_duration_s."

beats = [
    g("B00", "ASK", "Walker B00 - ClaudeComposerAsk. The prompt is an illustrative reconstruction (labelled in segment and "
      "running text), not a transcript; the real input was CHANGE-BRIEF.md and its six revisions. Output lines are "
      "measured results (logs/a10-run7/start/SUMMARY.txt, TEST-REPORT.md).",
      "Hej, this is Liam, in for Bear. Today, a finished student game: Zhefan's Assignment Ten, The Little Flame Witch, "
      "played from launch to quit. The prompt on screen is an illustrative reconstruction of a Walker ask, not a "
      "transcript. The real starting point was Zhefan's change brief, and its six revisions.",
      "ClaudeComposerAsk",
      {"greeting": "Hej, Liam", "topic": "WALKER · GODOT WALKTHROUGH",
       "segment": "Illustrative reconstruction, not a transcript",
       "command": "Please use Walker to convert my game design document about The Little Flame Witch, a young witch "
                  "who follows a warm light down a frozen cave and faces the great wolf who guards it, into a playable "
                  "Godot project: a title and pause menu, story scenes, a boss with a behaviour tree, a saved best "
                  "time, and a Windows export.",
       "runningText": "illustrative reconstruction · the real input was CHANGE-BRIEF.md",
       "folderLabel": "walker-magic-zhefan", "modelLabel": "Claude", "effortLabel": "High",
       "output": ["Built: two rooms, a title, a pause menu, three story scenes, a 3D Gallery.",
                  "Checks: 80 test runs, 1,136 assertions, 0 failures; real save unchanged.",
                  "Export: Windows, Forward+; the .exe played by Zhefan."]},
      [("0.02", "composer card on cream"), ("0.12", "greeting 'Hej, Liam'"),
       ("0.28", "the reconstructed Walker ask types"), ("0.75", "three result lines from the logs")], 20),

    g("B01", "BLUF", "Walker B01 - what was built, with its limits. Hesitant writer corrects 'level' to 'backdrop': the 3D "
      "cave is rendered behind 2D play (CHANGE-BRIEF 4b).",
      "What was built. Two rooms of a 2D platformer: level one, with a pit and a small wolf, and the great wolf's room. "
      "Behind both, a real 3D cave, rendered as a backdrop; the play itself stays 2D. Around them: a title screen, a "
      "pause menu, three story scenes, a saved best time, a 3D Gallery, and a Windows export. Its limits: two rooms, "
      "not the two or three cave levels the pitch named; no heal spell and no traps; and the rock stops only the great "
      "wolf, not the witch.",
      "BrutalistHesitantWriter",
      {"contextTitle": "What was built",
       "text": "The 3D cave is the level.\nThe play is 2D, in front of it.\nTwo rooms, a title, a save, an export.",
       "triggerWords": "level", "replacementWords": "backdrop", "fontSize": 84, "lineSpacing": 2.6,
       "align": "center", "seed": "4500", "mistakeRate": 2, "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8,
       "durationSeconds": 30, "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5"},
      [("0.1", "'The 3D cave is the level.' types"), ("0.35", "'level' struck, 'backdrop' typed"),
       ("0.7", "the slice and its limits settle")], 30),

    g("B02", "SHOW", "Show 0 - how the play was captured (WalkerGodotSetup flow). Discloses scripted input, the isolated "
      "copy and the revision, Movie Maker and the x6 scaling, the editor binary (not the .exe), the scratch APPDATA "
      "and the real-folder hash, muted game audio except one labelled beat.",
      "Everything that follows is real captured play with scripted input, not a human playtest. A driver sends keys, "
      "mouse moves and clicks through Godot's normal input path, on an isolated copy of revision five seven D F, zero "
      "zero six four two, run by Godot four point seven point two, not by the exported program. Movie Maker records "
      "every frame of the six-forty by three-sixty canvas, scaled six times, nearest neighbour, to four K. The app "
      "data folder points at a scratch folder, so Zhefan's real save is never touched; its ninety-six files hashed "
      "the same after the captures. Game audio is muted, except in one labelled beat.",
      "WalkerGodotSetup",
      {"mode": "flow", "title": "Scripted input, not a playtest.",
       "sparkLine": f"Every take: rev {REV}, scripted input, scratch save.",
       "source": "capture-src/capture_driver.gd · capture-src/capture.sh · CAPTURE.md",
       "labels": ["Isolated copy", "Input driver", "Movie Maker", "Scratch save"],
       "details": [f"git archive of\nrev {REV}\nGodot 4.7.2", "keys, mouse, clicks\nInput.parse_input_event",
                   "windowed, 60 fps\n640×360 ×6 nearest\n→ 3840×2160",
                   "APPDATA → scratch\nreal folder: 96 files,\nsame hashes after"],
       "cueSeconds": [1.0, 8.0, 15.0, 22.0], "durationSeconds": 34},
      [("0.05", "isolated copy"), ("0.25", "input driver"), ("0.45", "Movie Maker"), ("0.7", "scratch save")], 32),

    c("B03", CAP, "Launch. The title screen is the main scene. Focus lands on Start as it opens, so the keyboard works "
      "at once: Down moves it to 3D Gallery, Up brings it back, Enter starts. No best time is shown yet; the driver "
      "deleted the scratch save first. The portrait is generated art, and the credit line says so.",
      [R("session", 0, 252), S("session", 140, 252, 3), H("session", 251)],
      ["title-focus"], [("0.0", "title, focus on Start; Down, Up, Enter")], 14),

    c("B04", CAP, "The opening scene. Two lines from the witch, with her generated portrait in a dialogue box: paw "
      "prints in the frost, and a warm light, far below; whoever lit it, she wants to meet them. Any key advances; "
      "Escape skips, as a later launch shows.",
      [R("session", 252, 520), H("session", 519)],
      ["opening-scene"], [("0.0", "two opening lines, any key advances")], 10),

    c("B05", CAP, "Level one. The hearts are her five HP. The line at the bottom lists the controls. The two small "
      "bars above her head are the fireball and the dash cooldowns; each fills as it recovers, and glows when it is "
      "ready.",
      [R("session", 520, 765), S("session", 620, 700, 3), H("session", 764)],
      ["level-1-hud"], [("0.0", "level 1 starts: hearts, controls line, two bars")], 12),

    c("B06", CAP, "Escape opens the pause menu, and play stops. Focus lands on Resume, so the keyboard works at once; "
      "the arrow keys walk it to Restart and Title, and back. Enter on Resume returns to the game. Restart, Title and "
      "Quit are not pressed in this take.",
      [R("session", 760, 990), S("session", 830, 935, 2), H("session", 989)],
      ["pause-menu"], [("0.0", "Esc, focus Resume, Down Down Up Up, Enter")], 13),

    c("B07", CAP, "Every earlier layer is here, in context. The cave behind her is a real 3D scene, drawn behind the 2D "
      "play: the Assignment Three crystal and chest stand in it, with a cold light, warm torches, fog and depth of "
      "field, and a camera that follows her for parallax. Her run is a four-frame cycle in an AnimationPlayer, wired "
      "to the run state. The sprites are generated art, from Assignment Two.",
      [R("session", 990, 1100), S("session", 1000, 1100, 8), H("session", 1099)],
      ["cave-backdrop", "run-cycle"], [("0.0", "walking right: backdrop parallax, run cycle at 1/8")], 22),

    dict(c("B08", CAP + " The one beat with the game's own sound: narration over a held frame first, then the real-time "
           "segment with Movie Maker's audio and no narration (capture-src/mix_audio.py).",
           "Now eight and a half seconds of the game's own sound, and no voice: the jump over the pit, the casts, the "
           "small wolf going down, and the exit. The music and effects are generated, from Assignment Two.",
           [H("session", 1090, 1), R("session", 1090, 1600, audio="game"), H("session", 1599)],
           ["game-audio", "pit-jump", "small-wolf"], [("0.0", "held frame under narration"),
                                                       ("0.4", "real time with game audio: pit, casts, wolf down, CLEARED")],
           18), game_audio={"take": "session", "from": 1090, "to": 1600}),

    c("B09", CAP, "The hit again, at a sixth of the speed. A click casts toward the mouse. The fireball's trail and "
      "its burst on impact are the particle effects from Assignment Six. The small wolf flashes white on the hit, a "
      "shader uniform its own script drives, and goes down.",
      [S("session", 1180, 1280, 6), H("session", 1279)],
      ["fireball-particles", "small-wolf"], [("0.0", "cast, trail, impact, white flash at 1/6")], 14),

    c("B10", CAP, "Cleared. Enter takes her to the great wolf's room, and before anything else a tips card opens: Shift "
      "dashes, and she cannot be hurt while dashing; hit the wolf during its red warning to interrupt it; gold means "
      "armoured, so dodge instead. While the card is open, the tree does not tick; a test checks that.",
      [R("session", 1580, 2005), H("session", 1900)],
      ["tips-card"], [("0.0", "CLEARED, Enter, the boss room, the tips card")], 18),

    c("B11", CAP, "Then the before scene, two generated portraits. The great wolf, snarling: Turn back, little flame. "
      "This cave is mine. The witch: Not until I see what you are guarding.",
      [R("session", 2010, 2349), H("session", 2348)],
      ["before-scene"], [("0.0", "the before scene, two lines")], 12),

    c("B12", CAP, "A failure first, on purpose. She walks right, past the rock, toward the wolf. The moment it can see "
      "her she is already in range, so it winds up at once, and she walks on into the lunge: five hearts, then three, then one. The red tint on her is the hurt shader, from Assignment Five. Out of "
      "HP, and the room reloads itself: a fresh tree, full hearts, and no tips card the second time.",
      [R("session", 2349, 2860), S("session", 2525, 2575, 4), H("session", 2859)],
      ["defeat-restart", "hurt-tint"], [("0.0", "standing in the open, three lunges, Out of HP, reload"),
                                        ("0.75", "replay at 1/4: a lunge lands, the red tint")], 20),

    c("B13", CAP, "The second try is played to win. F3 turns on the debug view: the running leaf and its path from the "
      "root, the gold circle of the lunge range, and the sight ray. A red wind-up. A fireball lands during it, the "
      "wolf staggers, and INTERRUPT floats up. In this room her fireball interval is doubled, to point seven seconds.",
      [R("session", 2852, 3060), S("session", 2995, 3050, 8), H("session", 3049)],
      ["debug-view", "red-interrupt"], [("0.0", "F3 on: leaf, path, circle, ray"),
                                        ("0.45", "replay at 1/8: red wind-up, hit, INTERRUPT!")], 20),

    c("B14", CAP, "Then a gold wind-up. Gold means armoured: her hit costs it HP but does not stagger it, and ARMOURED "
      "floats up. She backs away behind the rock. She is drawn behind it, and the rock turns half transparent so she "
      "stays visible. A cast she made at the rock's edge still lands. The lunge stops at the rock, which blocks the "
      "great wolf's body, and she is not touched.",
      [R("session", 3060, 3200), S("session", 3080, 3165, 6), H("session", 3150)],
      ["gold-armour", "rock-hiding", "rock-stops-wolf"], [("0.0", "gold wind-up, ARMOURED, back behind the rock"),
                                                          ("0.25", "replay at 1/6: the lunge stops at the rock")], 24),

    c("B15", CAP, "The next gold wind-up, she dashes through it. Forty-two ticks in, she steps toward the wolf; on "
      "tick forty-three she presses Shift. Six ticks at six hundred pixels a second, sixty pixels, through the wolf as "
      "its lunge begins. She cannot be hurt while dashing: five hearts, still. The dash bar empties, and refills over "
      "two seconds.",
      [R("session", 3230, 3320), S("session", 3270, 3320, 10), H("session", 3319)],
      ["dash-through-lunge"], [("0.0", "gold wind-up, step in, Shift"), ("0.25", "replay at 1/10: through the wolf")],
      20),

    c("B16", CAP, "Red again, interrupted; gold again, a last fireball, and the great wolf falls. The fight took ten "
      "point one three seconds, six hundred and eight physics ticks, counted from the room's restart; the failed try "
      "is not in it. The HUD shows the time, the best time, and NEW BEST.",
      [R("session", 3320, 3500), S("session", 3405, 3470, 4), H("session", 3499)],
      ["boss-defeat", "fight-time"], [("0.0", "red, stagger, gold, the wolf falls"),
                                      ("0.8", "HUD: Time 10.13 s, Best 10.13 s, NEW BEST")], 15),

    c("B17", CAP, "The after scene. The wolf, calm: Your fire burns brighter than my teeth. Go on. The witch: Thank "
      "you. I will keep it burning. Then the end screen: the fight's time, the best time, NEW BEST, and focus on Back "
      "to title. The save file in the scratch folder now reads version one, best ticks six hundred and eight.",
      [R("session", 3500, 3990), H("session", 3989)],
      ["after-scene", "end-screen", "save-file"], [("0.0", "after scene, end screen")], 18),

    c("B18", CAP, "Enter returns to the title, which now shows the best time, with focus back on Start. Down, down, "
      "Quit, Enter. Goodbye, and the program exits.",
      [R("session", 4085, 4319), H("session", 4318)],
      ["title-best", "quit"], [("0.0", "title with best time, Quit, Goodbye")], 8),

    c("B19", CAP, "A second launch: a new Godot process, the same scratch folder. The title reads the save before "
      "anything else, and shows best time ten point one three seconds. It survived the quit.",
      [R("relaunch", 0, 214), H("relaunch", 213)],
      ["relaunch-best"], [("0.0", "new process, title shows Best time 10.13 s")], 9),

    c("B20", CAP, "Down to 3D Gallery, and Enter. The Assignment Three props, rock, crystal and chest, in their own 3D "
      "room, and the mage as a billboard sprite, now walkable. A line on entry says what this is. Walking right, she "
      "stops against the rock's box collider: real 3D collision, the Assignment Four kind. Escape returns to the "
      "title, with focus on Start.",
      [R("relaunch", 214, 450), S("relaunch", 446, 606, 2), R("relaunch", 606, 800), H("relaunch", 799)],
      ["gallery-collision"], [("0.0", "Down, Enter, the gallery"), ("0.4", "replay at 1/2: walks into the rock, stops"),
                               ("0.8", "Esc, the title, focus on Start")], 20),

    c("B21", CAP, "A third launch, for the wolf's senses. This time Escape skips each story scene: the opening, then, "
      "in the great wolf's room, the tips card and the before scene. Level one is the same route as before, and is "
      "cut from this take.",
      [R("chase", 0, 100), S("chase", 100, 135, 3), R("chase", 905, 960), S("chase", 960, 1045, 2), H("chase", 1044)],
      ["esc-skip"], [("0.0", "Enter, the opening, Esc skips it"), ("0.4", "tips card, Esc; before scene, Esc")], 11),

    c("B22", CAP, "With F3 on, she waits behind the rock, out of sight, and the leaf reads Patrol. When the wolf is at "
      "the far end of its patrol, she steps out, beyond its lunge range. The ray turns green, and the sight branch "
      "runs: a short seeded pause, then the chase, at a hundred and sixty-five pixels a second. In range, it winds up; "
      "she steps back behind the rock, and the lunge stops at the rock.",
      [R("chase", 1054, 1290), S("chase", 1290, 1470, 3), H("chase", 1469)],
      ["sight-chase", "rock-hiding"], [("0.0", "hidden, Patrol; out at the far end"),
                                       ("0.3", "out at the far end; the sight ray"),
                                       ("0.7", "at 1/3 from the pause: chase, wind-up, the lunge at the rock")], 22),

    c("B23", CAP, "Then the hit chase. She steps out again and hits it, and goes straight back behind the rock. The hit "
      "chase branch sits above the sight chase, and it runs on for a hundred and eighty ticks without sight. The wolf "
      "reaches the rock and stops there, a hundred pixels from her, inside its lunge range, and never winds up, "
      "because it cannot see her. Then it patrols again.",
      [S("chase", 1640, 1700, 2), S("chase", 1700, 1740, 4), S("chase", 1740, 1950, 2), H("chase", 1949)],
      ["hit-chase", "no-attack-unseen"], [("0.0", "out, a hit, back behind the rock"),
                                          ("0.45", "the chase runs on to the rock; no wind-up; patrol"),
                                          ("0.3", "at 1/4: the hit")], 22),

    c("B24", CAP, "And the pause menu in the great wolf's room: Escape, focus on Resume; down twice to Title; Enter. "
      "Back on the title, focus on Start.",
      [R("chase", 1960, 2179), H("chase", 2178)],
      ["pause-title"], [("0.0", "Esc, Down, Down, Title, Enter; the title")], 8),

    g("B25", "CLOSE", "What the checks prove and do not (WalkerGodotSetup comparison). Numbers from "
      "logs/a10-run7/start/SUMMARY.txt and the takes' result lines.",
      "What the checks prove. At the start of this run: eighty test runs over forty-six suites, one thousand one "
      "hundred and thirty-six assertions, no failures; four audits; the exercise checks as designed; and the real save "
      "folder byte-identical. The three takes in this film passed their own checks, with every input and every "
      "tick logged. What they do not prove: that it reads at normal speed, or that it is fun or fair. That is "
      "Zhefan's eyes. And this film never shows the mute keys, R after a clear, the pause menu's Restart and Quit, or "
      "the small wolf's growl cancel.",
      "WalkerGodotSetup",
      {"mode": "comparison", "title": "What the checks prove, and what they do not",
       "sparkLine": "Checks are evidence, not the verdict.",
       "source": "logs/a10-run7/start/SUMMARY.txt · capture-src/*-result.txt · CAPTURE.md",
       "labels": ["The checks prove", "They do not prove"],
       "details": ["· 80 test runs, 46 suites, 1,136 assertions, 0 failures\n· 4 audits run; 6 exercise checks as "
                   "designed\n· real user://: 96 files, byte-identical\n· the three takes passed their own checks",
                   "· that it reads at normal speed (Zhefan's eyes)\n· that it is fun, or fair\n· not shown here: mute "
                   "keys, R after a clear,\n  pause Restart and Quit, the growl cancel"],
       "selected": 1, "cueSeconds": [0.8, 17.0], "durationSeconds": 34},
      [("0.05", "left: what the checks prove"), ("0.5", "right: what they do not")], 34),

    g("B26", "CLOSE", "Who did what (WalkerGodotSetup comparison), from CHANGE-BRIEF's authorship line, SOURCES.md, "
      "PLAYTEST-2026-12-12.md and the commit messages.",
      "Who did what. Zhefan made every decision in the brief and its six revisions; prompted or picked the generated "
      "sprites, portraits, music and sound; playtested, and played the exported program by hand. Claude dot A I drafted the brief's text, "
      "the save rules and the test contract, which Zhefan accepted, and wrote up the playtests from Zhefan's words. "
      "Claude Code wrote the code, the tests, the export and the reports, built the Assignment Three props in Blender "
      "from a plan Zhefan approved, and made this film.",
      "WalkerGodotSetup",
      {"mode": "comparison", "title": "Who did what",
       "sparkLine": f"Revision shown: {REV} (game folder identical to 8a47dbc89).",
       "source": "CHANGE-BRIEF.md authorship line · SOURCES.md · PLAYTEST-2026-12-12.md · commit messages",
       "labels": ["Zhefan", "AI"],
       "details": ["· every decision: the brief and its six revisions\n· prompted or picked the generated\n  sprites, portraits, music, sound\n"
                   "· playtested; played the exported .exe\n· judges feel, readability, fun",
                   "· claude.ai: drafted the brief's text, save rules,\n  test contract (accepted); wrote up playtests\n"
                   "· Claude Code: code, tests, export, reports;\n  the A3 props in Blender (plan approved)\n"
                   "· Claude Code: this film"],
       "selected": 1, "cueSeconds": [0.8, 14.0], "durationSeconds": 30},
      [("0.05", "left: Zhefan"), ("0.45", "right: AI")], 30),

    g("B27", "VERDICT", "Verdict - observed working vs not shown vs judged by a person; no new claims.",
      "Verdict. Observed working, in three scripted launches: the title's focus, the opening, level one, the pause "
      "menu, a defeat and a reload, and the fight: interrupt, armour, the rock stopping the lunge, and a dash through "
      "it with no damage. The sight chase, the hit chase, and no attack on a player it cannot see. The end screen, "
      "quit, and a relaunch where the best time survived. Not shown: the mute keys, R after a clear, two pause "
      "buttons, and the growl cancel. Feel and fun are Zhefan's call, and Zhefan played the exported game.",
      "ClaudeVerdictArtifact",
      {"artifactTitle": "Verdict", "artifactHeading": "The Little Flame Witch, from launch to quit.",
       "brandLabel": "walker-magic-zhefan",
       "artifactLines": ["Observed: title focus, opening, level 1, pause, a defeat and reload.",
                         "Observed: interrupt, armour, the rock stops the lunge, a dash through it, HP kept.",
                         "Observed: sight chase, hit chase; no wind-up while she is hidden.",
                         "Observed: end screen, quit, relaunch; best time 10.13 s survived; real save untouched.",
                         "Not shown: mute keys, R after a clear, pause Restart/Quit, growl cancel.",
                         "Feel and fun: Zhefan's call. Zhefan played the exported .exe."]},
      [("0.05", "Verdict"), ("0.3", "observed"), ("0.7", "not shown, and the human call")], 26),

    g("B28", "HANDOFF", "Your Turn - a relevant Walker prompt, read and discussed; one concrete experiment; Liam signs "
      "off before the outro.",
      "Your turn. Here is a Walker prompt to paste once you have the repository. Play my boss room twice, with the app "
      "data folder pointed at a scratch folder: once hiding behind the rock between cooldowns, once with the dash and "
      "interrupts. Do not change the game. Report both fight times from the end screen, and which one the save keeps. "
      "The experiment is the comparison, and then one more check: hash your real save folder before and after. Liam, "
      "in for Bear.",
      "ClaudeComposerAsk",
      {"greeting": "Your turn.", "topic": "WALKER · YOUR TURN", "segment": "the boss room, two ways",
       "command": "Please use Walker to play my boss room twice with APPDATA pointed at a scratch folder: once hiding "
                  "behind the rock between cooldowns, once with dash and interrupts. Don't change the game. Report "
                  "both fight times from the end screen, and which one the save keeps.",
       "runningText": "APPDATA=E:/7270/scratch-appdata …", "folderLabel": "assignment-10",
       "modelLabel": "Claude", "effortLabel": "High",
       "output": ["Two fights, two times.", "Which one did the save keep?", "Hash your real save folder, before and after."],
       "animateTyping": True},
      [("0.05", "greeting 'Your turn.'"), ("0.15", "prompt types"), ("0.75", "three lines")], 28),

    dict(g("B29", "OUTRO", "Regular outro - ClaudeTitleOutro, exact title, @NikBearBrown hardcoded, slug-seeded mascot. "
           "Spoken per the upstream OUTRO-LOCK (brutalist.art ecb6343, locked 2026-09-18): Liam reads the exact title "
           "and the handle, then a 1.0 s silent hold; no jingle, music or effect. The installed checkout (29ba0e8, "
           "2026-09-15) predates that lock and names a jingle folder that does not exist (CHECKS-REPORT.md).",
           f"{TITLE}. At Nik Bear Brown.", "ClaudeTitleOutro", {"title": TITLE, "slug": SLUG},
           [("0.0", "exact title"), ("0.3", "@NikBearBrown, mascot below")], 6),
         kind="outro_voice", outro_tail_s=1.0),
]

old = {}
p = REEL / "beat_sheet.json"
if p.exists():
    for b in json.loads(p.read_text(encoding="utf-8"))["beats"]:
        old[b["narration_text"]] = b
KEEP = ("audio_file", "actual_duration_s", "audio_note", "audio_mixed_sha256", "render_duration_s")
for b in beats:
    o = old.get(b["narration_text"])
    if o and o["beat_id"] != b["beat_id"]:
        print(f"{o['beat_id']} -> {b['beat_id']}: same narration; rename its mp3 and media before this run")
        o = None
    if o:
        for k in KEEP:
            if k in o:
                b[k] = o[k]
        if b.get("game_audio") and o.get("shot", {}).get("capture"):
            b["shot"]["capture"]["segments"][0] = o["shot"]["capture"]["segments"][0]
        rem_n = (b.get("shot") or {}).get("remotion")
        if rem_n and "durationSeconds" in rem_n["props"] and "actual_duration_s" in b:
            rem_n["props"]["durationSeconds"] = int(b["actual_duration_s"] + 1.5)
        rem_o = (o.get("shot") or {}).get("remotion")
        if rem_o and rem_n and rem_o.get("props") == rem_n.get("props") and "rendered" in rem_o:
            rem_n["rendered"] = rem_o["rendered"]

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": "WALKER · GODOT WALKTHROUGH", "kind": "walkthrough",
    "skill": "godot-waikthrough", "modifier": "walker", "brand": "claude-liam", "register": "Teardown",
    "audience": "Godot programmers and game-AI learners; the CSYE 7270 reviewer",
    "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude",
    "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "contain", "captions": False, "greeting": "Hej, Liam",
    "greeting_note": "hello lexicon: Hej (Swedish); not Merhaba (the A9 film) and not the GDD film's. Wagwan check: "
                     f"sum(slug) = {sum(map(ord, SLUG))}, mod 10 = {sum(map(ord, SLUG)) % 10}: a Wagwan slot for Bear, but "
                     "Wagwan stays Bear's and Liam never takes it (ai-explainer SKILL.md), so the hello is Hej.",
    "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
    "game": {"name": "walker-magic-zhefan", "revision": REV,
             "game_folder_tree": "2cedd9e162d1a23ef0f74f16fd7e491f57d611af (identical at 8a47dbc89)",
             "game_code_last_changed": "6a37a5646",
             "engine": "Godot 4.7.2-stable (ed1daf0bf), Forward+, Windows"},
    "note": "A10 film 1 (agent, Brutalist godot-walkthrough, walker modifier). Gameplay is real Movie Maker capture "
            "with scripted input (capture-src/), labelled on screen; held frames and replays labelled; the opening "
            "prompt is labelled an illustrative reconstruction. APPDATA pointed at E:/7270/scratch-appdata for every "
            "capture. Game audio muted except B08, labelled. Not a complete walkthrough (CAPTURE.md lists what is not "
            "shown). Free local pipeline: Kokoro, Remotion, ffmpeg. No upload."},
    "beats": beats}
p.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
print(len(beats), "beats; slug sum", sum(map(ord, SLUG)))
