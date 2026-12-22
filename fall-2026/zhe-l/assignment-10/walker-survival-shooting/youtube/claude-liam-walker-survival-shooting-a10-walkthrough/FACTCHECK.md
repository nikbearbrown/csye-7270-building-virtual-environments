# Fact check — The Tablet Opens the Door (walker-survival-shooting, Assignment 10)

Status: checked by Claude Code (Claude Opus 5.5) on 2026-12-21 against the course-repo files at commit ea8df69b (game) / b7b10e38 (docs), the isolated copy of ea8df69b, and the real takes recorded for this film. Author sign-off on the finished film: not yet given (Zhe Liu).

Paths: `A10/` = `fall-2026/zhe-l/assignment-10/walker-survival-shooting/` in the course repo; `godot/` = the isolated copy `<film-work>/a10/walk-game/godot/` (identical to `A10/godot/` at ea8df69b); takes = `capture/<take>.mp4` with `capture/<take>-inputs.jsonl`. Frame numbers are Movie Maker frames at 30 fps.

| # | Beat | Claim (as spoken / shown) | Verdict | Source / derivation | Fix |
|---|---|---|---|---|---|
| 1 | B00 | The Walker prompt is an illustrative reconstruction; the game was not built with Walker | PASS | A10 FRICTIONAL entries 2026-12-20/21 record Claude Code and Codex sessions, no Walker run | Said aloud and written under the composer |
| 2 | B00 | Zhe Liu designed it and made the decisions; Claude Code wrote the code | PASS | A10 `CHANGE-BRIEF.md` and FRICTIONAL ("What Claude or another person contributed") | — |
| 3 | B01 | One loop: base → tunnel → second subway map → drone, materials → Locke door → 10 s extraction → home → build; it saves | PASS | `A10/README.md` "What this assignment added"; takes run1–run3 | — |
| 4 | B01 | Limits: no damage or death, placeholder building costs, one raid map, no pause menu | PASS | `A10/README.md` Known limitations; GDD 10.4 (no pause, co-op design, author's answer 2026-12-21) | — |
| 5 | B02 | Start screen works by keyboard alone; camera turns, she stands up | PASS | run1 marks title 2 → press_start 222 → free 259 (keyboard events only) | — |
| 6 | B03 | Tab short = one hand with clickable copy; long = two hands, desktop; long again puts away | PASS | run1 one_hand 320, two_hand 418, put_away 536 | — |
| 7 | B04 | Deploy menu with focus on first button; Escape cancels; game saves on the way out | PASS | run1 map_select 1004, map_cancel 1089, map_enter 1156; `godot/game/game_flow.gd` line 111 `save_game()` "save moment: sortie" | — |
| 8 | B05 | Raid map one has ceiling lights and one drone; F3 debug top left; F picks up a schoolbag | PASS | run1 raid 1164, f3 1199, bag_picked 1333 | — |
| 9 | B06 | Suspicious at 38 m; Discovered at 9.95 m; red exclamation mark; three-round bursts | PASS | run1 log: SUSPICIOUS frame 2848 at 38.0 m, DISCOVERED frame 3160 at 9.95 m; bursts from `drone_gun_data` (A9) | — |
| 10 | B07 | Behind a column sight drops to none but state stays Discovered; no bullet does damage | PASS | run1 level NONE 3407 (14.75 m) with state DISCOVERED until 3706; no health component in `godot/` | — |
| 11 | B08 | Ten seconds without sight → Suspicious; stopped by the column about 6 m away; returns to Patrol | PASS | run1 SUSPICIOUS 3706 (≈ 10 s after 3407 at 30 fps), PATROL 3985; brain `lost_seconds` (A9 brief R7) | — |
| 12 | B09 | Heard, then found again at about 3 m; three screws; backpack shows them; labels draw over tablet | PASS | run1 SUSPICIOUS 4043 (heard), DISCOVERED 4098 at 3.34 m; screws_picked 4630; frames ≈ 4700–4900 show the label overlap | — |
| 13 | B10 | Lights off: F3 table drops from 50/10 to 25/7.5 | PASS | run1 lights_off 5553 log: table 25 / 7.5; lights-on table 50 / 10 (A9 `patrol_drone_sight.tres`) | — |
| 14 | B11 | Locke reached via This PC → home → Software; finds Door lock 01; Signal Analyzer | PASS | run1 locke_tablet 6507, locke_found 6688, capture_1 6756, analyzer_1 6813 | — |
| 15 | B12 | "Unlock failed: you left the lock's range, the signal was lost"; Locke searching again about 3 s later | PASS | run1 ResultPage 6914; `godot/computer_system/apps/locke/locke_text.csv` line 21; SearchPage 7005 (91 frames ≈ 3 s) | — |
| 16 | B13 | Four-second cycle read from the game's data by the script; two cycles marked; 1 s per digit; tallest bar; code 9685 | PASS | `godot/world/locks/keypad_lock.gd` line 89 `_symbol_seconds`; run1 period 7323 (4 s), digits 9@7527, 6@7586, 8@7645, 5@7704, code_read 7736 | Disclosed in narration and CAPTURE.md |
| 17 | B14 | 9685 on the keypad's number pad, click on the handle, door opens | PASS | run1 keypad 7820, code_typed 7892, door_open 7941 | — |
| 18 | B15 | Ten seconds in the zone with countdown; back in base; arrival after extraction saves | PASS | `godot/world/exit_points/extraction_point.gd` line 22 `extract_seconds = 10.0`; `game_flow.gd` line 140; run1 in_zone 8067, back_in_base 8335 | — |
| 19 | B16 | Recipes ask for zero; three screws read "3 of 0"; desk placed; small crate turned with R; closing the window saves then quits | PASS | Build menu on screen ("Screw 3/0"); run1 placed_desk 8892, placed_box 9114; `game_flow.gd` lines 79 and 101 | — |
| 20 | B17 | Second engine run, same save folder: desk and crate already behind the start screen | PASS | run2 save_loaded log: built_1 computer_desk (1.1, 0, 50.7), built_2 small_box (−0.4, 0, 51.4); `game_flow.gd` `open_title()` loads before showing the menu | — |
| 21 | B18 | Shift runs at six metres a second; Space jumps; right mouse aims | PASS | `godot/characters/human/humanoid/humanoid.gd` line 85 `sprint_speed = 6.0`; run2 ran 536, jump 619, aimed 757 | — |
| 22 | B19 | Backpack still holds the schoolbag and three screws; introduction memo is read-only; the typed text was written before the run, so its code (7100) does not match this run's code | PASS | run2 backpack_open 1070; driver plan `capture-tools/a10_capture.gd` (fixed string "Door code 7100. Drone circles the columns."); run1 code_read 9685 | Said aloud |
| 23 | B20 | Third run; crate opens as an empty small box; A5 rust shader; Dismantle → yellow → parts crate; empty refund because recipe cost nothing | PASS | run3 crate_open 308, dismantle_mode 637, dismantled 702; second save_loaded (frame 804) has only built_1 | — |
| 24 | B21 | Memo from run2 still there with ink; eraser; Clear ink; save prompt; Don't save; Rename to "Door code" | PASS | run3 memo_open 1092, erased 1256, cleared 1309, save_ask 1408, renamed 1599 | — |
| 25 | B22 | Fourth run; Quit closes the game | PASS | run4 quit 139; driver log ends "# END ... (game quit)" | — |
| 26 | B23 | Landing dust and light dust live only in the test room; no menu reaches it; light dust not visible in these frames | PASS | grep: `LandingDust`/`LightDust` only in `godot/maps/test_all/base.tscn`; layers frame 96 shows the puff; 4K crops of frames 20/400/600/700 show no specks | Light dust not claimed |
| 27 | BVDT | Observed working list, defects, untested, planned; only Zhe Liu has played it | PASS | coverage.json; author's answer 2026-12-21 ("only me", the author's words, translated); drone-stuck evidence `_qc/defect-evidence/w150.jsonl` | — |
| 28 | BTURN | The experiment (walk away mid-unlock) is the one this film's B12 shows | PASS | B12 | — |
| 29 | BOUT | Outro title and credit per OUTRO-LOCK | PASS | brutalist.art `OUTRO-LOCK.md` | — |
