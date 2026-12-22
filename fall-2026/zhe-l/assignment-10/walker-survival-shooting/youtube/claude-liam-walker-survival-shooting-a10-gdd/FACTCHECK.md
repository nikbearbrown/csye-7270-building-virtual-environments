# Fact check — Why the Loop Came First (walker-survival-shooting, Assignment 10, Film 2)

Status: checked by Claude Code (Claude Opus 5.5) on 2026-12-21 against `sources/` (course repo b7b10e38), the game at ea8df69b, the take `loop2` (`capture/`), and the real test runs in `evidence/tests/`. Author sign-off on the finished film: not yet given (Zhe Liu).

Paths: `GDD` = `sources/GDD.md` (line numbers), `TR` = `sources/TEST-REPORT.md`, `CB` = `sources/CHANGE-BRIEF.md`, `FR` = `sources/FRICTIONAL.md`, `SRC` = `sources/SOURCES.md`, take = `capture/capture-loop.tsv` / `-inputs.jsonl`.

| # | Beat | Claim (as spoken / shown) | Verdict | Source / derivation | Fix |
|---|---|---|---|---|---|
| 1 | B00 | The Walker prompt is an illustrative reconstruction; the game was not built with Walker | PASS | No Walker run in the A10 records; SRC line 65 (built in one Claude Code session) | Said aloud and written under the composer |
| 2 | B00 | Zhe Liu designed it, Claude Code wrote the code, Codex made the final walk and run animations | PASS | SRC lines 65, 74, 81 (Codex: run clip, walk/run revisions to `xz_anim13.blend`) | — |
| 3 | B01 | One full round: start screen, base, raid map with a patrol drone, door unlocked with the tablet, 10 s to extract, furniture built at home | PASS | GDD line 51 ("What this version lets you play"), M-11 line 168 | — |
| 4 | B01 | 138 features: 60 tested, 20 implemented, 45 proposed, 13 human decision pending | PASS | GDD line 442 (totals) and Appendix B | — |
| 5 | B02 | Four labels and their meanings; tested = found by searching the tests folder | PASS | GDD lines 8–18 (excerpt line 16) | — |
| 6 | B03 | Godot 4.7.2, third-person over the shoulder, Windows desktop export target, single player first, host co-op later | PASS | GDD §1 table lines 23–31 | — |
| 7 | B03 | Four human gates: vision, systems, world, scope; a Claude draft is not sign-off; all four pending; A10 scope decided 2026-12-20 (resource loop) | PASS | GDD lines 36–43 | — |
| 8 | B04 | One-sentence vision; this version: protagonist cannot fire, drone bullets no damage, no death | PASS | GDD lines 48, 51 | "after the collapse" reworded to "in a post-apocalyptic city" (the .docx wording) — CORRECTED before audio |
| 9 | B05 | Four pillars; P-1 tablet is gameplay (thought pad, backpack software, Locke opens the door); P-2 resource loop, no currency; P-3 nothing yet; P-4 four equipment slots + grid backpack | PASS | GDD lines 58–61 | — |
| 10 | B06 | Loop steps: raid/scavenge/extraction/building tested by `test_game_loop.gd` (125); fight partial (only the drone fires); tasks/trade proposed; death pending (medical system not designed) | PASS | GDD lines 68–77; TR §5 note on damage; CB line 37 ("I have not designed the medical system at all") | — |
| 11 | B07 | Start game has focus; Enter stands the character up; the camera turns behind; "F: Deploy" prompt; map choice | PASS | take frames 2–230, 641–791; marks title 2, start_pressed 117, stood 150, deploy_prompt 681, map_select 717 | — |
| 12 | B07–B09 | Footage is scripted input, not a playtest | PASS | CAPTURE.md; strip on every frame | — |
| 13 | B08 | F3 shows the drone on Patrol about fifty metres away, too far to cast a ray; it never left Patrol in this take | PASS | take: state PATROL on all 1,149 raid rows; F3 text 47–57 m "Too far: beyond the full-body suspicion distance, no rays cast" | — |
| 14 | B08 | The driver reads the code from the game and types it; a player decodes it from the signal in Locke | PASS | `capture/a10_gdd_capture.gd` (`code` step reads `lock.code`); GDD M-09 line 156 | Disclosed aloud |
| 15 | B08 | F opens the lock panel; a click on the handle opens the door | PASS | marks panel 1433, door_open 1544; inputs.jsonl `handle` event | — |
| 16 | B09 | 10 s countdown in the extraction point, then back to the base | PASS | take "Extracting... 9 s left" frame 1690; counting 1683 → base 1949; GDD M-11 | — |
| 17 | B09 | B opens the build menu; Enter picks a large box whose materials read 0/0; Enter places it; every recipe amount is 0 for now | PASS | take frames 2070 ("Large box Wood board 0/0 Nut 0/0"), ghost 2125, placed 2205; GDD M-13 line 179, R-5 | — |
| 18 | B09 | The game-loop test covers these steps | PASS | GDD lines 71–77 (`test_game_loop.gd` 125) | — |
| 19 | B10 | Drone FSM: Patrol, Suspicious (?), Discovered (!, three-round bursts) | PASS | GDD line 162, F-92 line 386, F-94 | — |
| 20 | B10 | Seeing = distance, angle, rays to nine points | PASS | GDD line 162 | — |
| 21 | B10 | Glimpse or footstep within 10 m → Suspicious | PASS | GDD line 162 (hearing 10 m, only ever leads to suspicious), F-93 | — |
| 22 | B10 | Lost for 10 s → checks the last confirmed position, stays 3 s, returns to Patrol | PASS | GDD line 162 | "looks around for three seconds" reworded to "stays three seconds" — CORRECTED before audio |
| 23 | B10 | Tests: test_drone_brain 51, test_drone_audit 14, cost_drone_brains 6 | PASS | GDD line 164; this film's run: `evidence/tests/godot_test_drone_brain_60fps.log` 51 PASS | — |
| 24 | B11 | Test contract: only the drone's read-only `get_state()` and the positions of drone and player | PASS | CB lines 40–42 | Earlier wording ("result of the sight calculation, never private variables") replaced by the contract's words — CORRECTED before audio |
| 25 | B11 | At the lock panel the game hides the body on your own screen; the drone still sees: 6.53 m, panel open, exposure 1.000, Discovered | PASS | `evidence/tests/godot_test_drone_audit_60fps.log` lines 3–12 (real run 2026-12-21, 14 PASS); CB line 38 | — |
| 26 | B11 | Assignment 9 never met this case; predicted "no" (still seen) | PASS | CB line 38 ("a case neither the Assignment 9 tests nor the agent's tests cover"); GDD M-10 edge case ③ | — |
| 27 | B12 | Save rules written into the brief before any save code | PASS | FR PF entry ("before any save code was written … uploaded first (course repo d8e86e95)") | — |
| 28 | B12 | Four JSON files; version first; broken → `.corrupt` kept; newer version never read or overwritten; `.tmp` then rename when all succeed; nothing saved in the raid map; exported saves beside the exe | PASS | GDD M-12 line 174; TR §8 save-location runs | — |
| 29 | B13 | 83 checks, every one passing, in a fresh copy today | PASS | `evidence/tests/godot_test_save_files_60fps.log` "== ALL PASS: 83 passed, 0 failed ==" | — |
| 30 | B13 | Eight kinds of broken file | PASS | same log, section 3: Not JSON, half written, version is text, parent missing, parents in a circle, duplicate numbers, red-pen undecodable, number 3.5 | — |
| 31 | B13 | Warning lines left out because they print Chinese text from the game | PASS | 16 of 248 lines contain CJK (make_docs.py output); frame shows 93 header/PASS lines | — |
| 32 | B14 | Start pose first on the platform edge; on 2026-12-21 Zhe Liu called it ugly and moved it to the steps | PASS | FR IJ entry; CB line 225; TR line 73 | — |
| 33 | B14 | The test checks focus on Start game, seated, camera turns behind; it could not judge the pose | PASS | GDD M-14 lines 185–187; F-12 line 274 | — |
| 34 | B15 | Body + brain; shared body; backend with plain data and unique IDs; requests only; layer-boundary test 48 | PASS | GDD lines 205–211 | — |
| 35 | B16 | Human judgement and tests kept apart; R-10: the game-loop test places the character, cannot prove "can walk there"; covered by Zhe Liu playing | PASS | GDD lines 467, 483 | — |
| 36 | B17 | Two subway stations; raid map 1 = the A9 drone test map; one drone, 11 × 13 m rectangle; material positions placeholders | PASS | GDD line 232 | — |
| 37 | B17 | Spreadsheet: patrol_UAV health 20 and armour; in the game no health, cannot be destroyed | PASS | GDD line 254 | — |
| 38 | B18 | No progression system; background: Scarecrow's Gun built to restrain AI, a virus, small strongholds; no story text; story and factions postponed 2026-12-20 | PASS | GDD lines 219–241; TR §10 row 3 | "AI-run system" reworded — CORRECTED before audio |
| 39 | B19 | No experience-goals section in the .docx; six goals laid out from Zhe Liu's words; marked to confirm; PX-1, 2, 4, 5 as spoken | PASS | GDD lines 80–89 | — |
| 40 | B20 | Feel values from exported variables; walk 1.5 m/s, run 6 m/s; FSK looping signal read in Locke; full 10 s behind the open door | PASS | GDD lines 94, 99, 156, 168 | — |
| 41 | B21 | Totals; Appendix A lists test files and counts; Appendix B lists features by label; 29 game test files run twice, identical | PASS | GDD lines 442, 536–571 (29 rows before the A9 exercise rows), 573–578 | — |
| 42 | B22 | Non-goals: no open world, no PvP, no pausing | PASS | GDD lines 448–451 | — |
| 43 | B22 | Zhe Liu's reason (multiplayer, "how would you change different people's time") | PASS | TR §7 "Pause" | — |
| 44 | B22 | Start screen with Start / Quit; quit in the base saves first | PASS | TR §7 "Quit" | — |
| 45 | B23 | Declared export-ready; one Windows Desktop preset excluding tests | PASS | TR §8 first bullet and "Can it be declared export-ready" | — |
| 46 | B23 | 482 files, none from tests; 37 scenes identical node counts | PASS | `evidence/export-logs/pack_listing.tsv` line 1 and 0 `tests/` paths; `scene_node_counts_*.tsv` byte-identical, 37 lines | — |
| 47 | B23 | The first export dropped 59 nodes (tablet, drone sight points among them) while editor tests passed | PASS | TR §8 "A problem found and fixed during export" (tablet, first-person head, 9 sight points, 15 hit zones) | — |
| 48 | B23 | The exported build starts with zero errors; Zhe Liu played a whole round | PASS | `evidence/export-logs/run_exported.log` 0 ERROR lines; TR §8 HUMAN CHECK | — |
| 49 | B24 | A8 listed six "will exist" items: 3 delivered, 2 changed, 1 dropped | PASS | TR §10; sources/A8-PROJECT-BRIEF.md "Will exist" | — |
| 50 | B24 | Undo → clear screen, because the eraser is small and one stroke can be long | PASS | TR §10 row 1, Zhe Liu's reason (2026-12-21) | — |
| 51 | B24 | Changed: Locke instead of a USB drive; tablet raised while walking one-handed only | PASS | TR §10 rows 4, 5 | — |
| 52 | B24 | Dropped: faction testimony and quest, because there is no story yet | PASS | TR §10 row 3 | — |
| 53 | B25 | 40 open questions; first line: all are Zhe Liu's design, Claude does not answer them; examples 1, 20, 2, 19 | PASS | GDD lines 488–532 | — |
| 54 | B26 | Appendix C: 16 disagreements; enemy AI states five in the .docx, three in the game, search and alert later | PASS | GDD lines 580–596 (item 5 line 585) | — |
| 55 | B26 | Version 1, drafted by Claude from Zhe Liu's documents on 2026-12-21, to be settled after review | PASS | GDD line 599 | — |
| 56 | BVDT | PF: save rules in the brief, commit d8e86e95, before any save code; saving only in the safe base keeps the raid dangerous | PASS | FR PF entry; SRC capacities summary | — |
| 57 | BVDT | TO: ordered stages; Claude on code, Codex on animation; Claude overwrote Codex's `xz_anim5.blend`, restored from a backup; records and scoped prompts | PASS | FR TO entry ("Evidence · Assignment 10, commit d8e86e95, the Blender animation records of 2026-12-21") | — |
| 58 | BVDT | PA: first run animation passed every walk test; in play the legs bent backwards; the fixed animation (xz_anim13) is in ea8df69b | PASS | FR PA entry; SRC line 74 (xz_anim13 accepted); ea8df69b is the game source of the film (README) | Model names in the PA text are not spoken |
| 59 | BVDT | IJ: start pose moved to the steps; rail collision removed because people step over rails | PASS | FR IJ entry; SRC capacities summary; change in ea8df69b | — |
| 60 | BVDT | EI: one game since Assignment 2 (f0f1f37), tablet as core (zhe-l-a8), loop before story | PASS | FR EI entry ("Evidence · Assignment 2, commit f0f1f37; Assignment 8, tag zhe-l-a8; Assignment 10 …") | — |
| 61 | BHTF | In this game the hypothesis failed the first time Zhe Liu played: every test passed, but there was no way to tell where the extraction point was | CORRECTED | FR lines 49–56 (2026-12-21: "all tests passed, but when I played I could not extract"; "the player has no idea at all whether they have reached the extraction point"); fixed with the ground marker (F-111) | First draft said "the first time a person played … nobody could tell"; only Zhe Liu played, so reworded before audio |
| 62 | B07 | "Not a playtest" — the take shows no human judgement | EXEMPT | Disclosure, not a claim about the game | — |
