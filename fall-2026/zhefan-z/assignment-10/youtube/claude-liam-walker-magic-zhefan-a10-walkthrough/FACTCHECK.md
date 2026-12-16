# FACTCHECK — The Little Flame Witch, Played From Launch

Agent-written (Claude Code), 2026-12-12, run 7. Every factual claim in the narration or on screen, and where it
comes from. Paths are relative to the assignment-10 folder; "take log" means
`youtube/claude-liam-walker-magic-zhefan-a10-walkthrough/capture-src/<take>-{marks,ticks,inputs}.jsonl` and
`<take>-result.txt`. Frame numbers are the take's 60 fps frames. Zhefan has not reviewed this file.

| Beat | Claim | Source |
|---|---|---|
| B00 | The prompt is an illustrative reconstruction; the real start was the change brief and its six revisions | `CHANGE-BRIEF.md` (revisions 2026-12-12 to Revision 6) |
| B00 | Output lines: built two rooms, a title, a pause menu, three story scenes, a 3D Gallery; 80 test runs, 1,136 assertions, 0 failures, real save unchanged; Windows, Forward+, the .exe played by Zhefan | `logs/a10-run7/start/SUMMARY.txt`; `TEST-REPORT.md` section 5 and its evening update; `PLAYTEST-2026-12-12.md` |
| B01 | Two rooms, a pit and a small wolf in level 1; a 3D cave rendered behind the 2D play; title, pause menu, three story scenes, a saved best time, a 3D Gallery, a Windows export | `CHANGE-BRIEF.md` sections 4, 4b, 5, 6; `README.md` ledger; session and relaunch take logs |
| B01 | Limits: two rooms, not two or three levels; no heal spell or traps; the rock stops only the great wolf | `CHANGE-BRIEF.md` section 6 ledger; Revision 3 ("the player and small wolf pass through") |
| B02 | Scripted input through Godot's normal input path; isolated copy of `57df00642`; Godot 4.7.2, not the exported program; Movie Maker; 640×360 ×6 nearest to 4K | `CAPTURE.md`; `capture-src/capture_driver.gd`; `capture-src/capture.sh` |
| B02 | APPDATA points at a scratch folder; the real save folder's 96 files hashed the same after the captures | `capture-src/capture.sh` (`export APPDATA=E:/7270/scratch-appdata`); real-folder hash after the re-capture compared with `logs/a10-run7/start/real-userdir-after.txt`: identical, 96 files (HANDOFF run 7) |
| B03 | The title is the main scene; focus on Start at once; Down → 3D Gallery, Up → Start, Enter | `walker-magic-zhefan/project.godot` `run/main_scene`; session marks frame 3 (focus Start), inputs 153 / 203 / 248, ticks `focus` |
| B03 | No best time: the driver deleted the scratch save first | `capture_driver.gd` (session take start); session ticks: title text without a best time |
| B03 | The portrait is generated art and credited so | `SOURCES.md` (portraits: Zhefan's generated A8 art); the title's credit line (on screen) |
| B04 | The opening's two lines; any key advances; Esc skips (shown in the chase take) | session marks 253, 414 (lines verbatim); chase marks 48, 126, inputs Escape 118 |
| B05 | Five hearts = HP 5; the controls line; two bars for the fireball and dash cooldowns, glowing when full | session ticks `php` 5; `CHANGE-BRIEF.md` revision 6 ("Two cooldown bars"); `test_dash`, `test_boss_cooldown` |
| B06 | Esc pauses; focus Resume; arrows to Restart and Title and back; Enter on Resume resumes | session marks 765 (paused, focus Resume), 840, 870, 900, 930, 975, 980 |
| B07 | The 3D cave behind the 2D play with the A3 crystal and chest, cold light, warm torches, fog, depth of field, a following camera | `CHANGE-BRIEF.md` section 4b and revision 5; commit `b0ebc6eb9` (level 1 backdrop); frames 990–1100 viewed |
| B07 | The run is a four-frame cycle in an AnimationPlayer, wired to the run state | `CLAUDE.md` "Clip 1" (`hframes = 4`, clip `run`, `player.gd _set_state()`); `test_clip_run` |
| B07 | Sprites are generated art from Assignment 2 | `SOURCES.md` (sprites generated with Gemini from Zhefan's prompts) |
| B08 | 8.5 s of the game's own sound: frames 1090–1599 (509 frames = 8.48 s); pit jump, casts, the small wolf down, the exit | `capture/session.wav` (Movie Maker); session marks 1111, 1187, 1266; `capture-src/mix_audio.py` |
| B08 | Music and effects are generated, from Assignment 2 | `SOURCES.md` (music Lyria; SFX Stable Audio Open, picks Zhefan's) |
| B09 | Replay at 1/6; a click casts toward the mouse; the trail and the burst are the A6 particle effects; the small wolf's white flash is a shader uniform its script drives | `media-plan.json` B09 (slow ×6); `tests/test_fireball_trail.gd:2`, `test_fireball_impact.gd:2` (Assignment 6); `CLAUDE.md` "One authority" (the wolf's flash uniform is `_flash()`'s) |
| B10 | CLEARED; Enter; the tips card's two lines; the tree does not tick while it is open, and a test checks it | session marks 1585, 1675, 1682 (card text verbatim); `tests/test_tips_card.gd` (7 checks × 3 rates, `SUMMARY.txt`) |
| B11 | The before scene's lines | session marks 2027, 2188 (verbatim) |
| B12 | She walks right toward the wolf; TELEGRAPH on 2500 with her at x 331 and the wolf at 479, no chase; she walks on into the lunge; HP 5 → 3 (2546) → 1 (2656) → 0 (2777); reload on 2850 with HP 5, wolf HP 10, no tips card | session inputs (D held 2349–2537); session ticks 2490–2560, 2777, 2850; marks |
| B12 | The red tint is the hurt shader from Assignment 5 | `tests/test_hurt_tint.gd:2` ("Assignment 5 … the hurt tint") |
| B13 | F3 on 2942: the leaf, its path, the gold lunge circle, the sight ray; red wind-up 3004; hit 3041, stagger, INTERRUPT! | session marks and ticks; HUD text; `test_move_feedback` |
| B13 | Boss-room fireball interval doubled to 0.7 s | `CHANGE-BRIEF.md` revision 4; `test_boss_cooldown` |
| B14 | Gold wind-up 3082; ARMOURED hit 3084 (wolf HP 8); back behind the rock from 3100; drawn behind, rock half transparent; a cast at x 328 (3112) lands on 3129 (HP 7); the lunge stops at x 392; she is not touched (HP 5) | session marks and ticks; `CHANGE-BRIEF.md` revisions 3 and 5; `test_rock_hiding` |
| B15 | Step on the wind-up's 42nd tick, Shift on the 43rd (3284); 6 ticks at 600 px/s = 60 px; 344 → 412 through the wolf at 392 as the lunge starts (3286); HP stays 5; refills over 2.0 s | session inputs and ticks; `features/player/player.gd:46-48` DASH_TICKS 6, DASH_SPEED 600, DASH_COOLDOWN_TICKS 120; result `dash_crossed` 1.0, `dash_hp_kept` true |
| B16 | Red, interrupted (3351, 3372); gold (3413); the wolf falls (3458); 10.13 s = 608 ticks from the room's restart; NEW BEST | session marks; result `end_screen`, `save_file.best_ticks` 608; `CHANGE-BRIEF.md` revision 1 ("from the room's start to the wolf's defeated signal") |
| B17 | The after scene's lines; end screen with Time, Best, NEW BEST, focus Back to title; the scratch save reads version 1, best_ticks 608 | session marks 3518, 3679, 3844; result `save_file` |
| B18 | Title shows "Best time 10.13 s", focus Start; Quit; "Goodbye."; the program exits | session marks 4092, 4314; the take ends at frame 4318 |
| B19 | A new Godot process, the same scratch folder; "Best time 10.13 s" on frame 4 | relaunch marks; `capture.sh` (a separate Godot run) |
| B20 | 3D Gallery: the A3 rock, crystal and chest, the mage as a billboard sprite, walkable; the entry line; she stops against the rock's box collider at x −1.95; Esc to the title with focus Start | relaunch marks 219, 266, 446–596, 776, 783; `game/gallery.gd:13` (the entry line); `CHANGE-BRIEF.md` revision 1 "3D Gallery" |
| B21 | Third launch; Esc skips the opening, the tips card and the before scene; level 1 cut | chase inputs Escape 118, 971, 1030; marks 126, 1039 |
| B22 | F3 on; hidden, Patrol; out with the wolf at x 540.5, beyond 160 px; seeded pause 1300, Chase 1324 at 165 px/s; Telegraph 1348 at 159 px; back; Lunge 1393, stopped at x 392 (1417) | chase marks; `features/boss/great_wolf.gd:35,46` LUNGE_RANGE 160, CHASE_SPEED 165 |
| B23 | Out again; a hit on 1714 (wolf HP 9); back; the hit chase outranks the sight chase; 180 ticks; the wolf at x 392.8, 101.8 px from her, inside 160 px, never winds up; Patrol on 1894 | chase marks and ticks; result `no_windup_while_hidden` true; `features/boss/great_wolf_tree.gd` (branch order); `CHANGE-BRIEF.md` revisions 2–3 |
| B24 | Esc in the boss room: focus Resume; Down, Down to Title; Enter; title with focus Start | chase marks 1986, 2071, 2119 |
| B25 | 80 test runs over 46 suites, 1,136 assertions, 0 failures; 4 audits; the exercise checks as designed; the real save folder byte-identical; the three takes passed their own checks | `logs/a10-run7/start/SUMMARY.txt`; `capture-src/*-result.txt` |
| B25 | Not shown: mute keys, R after a clear, the pause menu's Restart and Quit, the growl cancel | `coverage.json` `not_shown_implemented`; `CAPTURE.md` |
| B26 | Who did what | `CHANGE-BRIEF.md` authorship line; `SOURCES.md`; `FRICTIONAL.md` "Who did what (A10)"; `PLAYTEST-2026-12-12.md` |
| B27 | The verdict repeats B03–B25; Zhefan played the exported game | `PLAYTEST-2026-12-12.md`, third session |
| B28 | The Your Turn prompt; no claim | — |
| B29 | The exact title and the handle | `beat_sheet.json` metadata |
