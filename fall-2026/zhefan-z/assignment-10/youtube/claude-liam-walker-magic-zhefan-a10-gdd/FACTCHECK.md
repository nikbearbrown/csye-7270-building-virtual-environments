# FACTCHECK — The Little Flame Witch: Why It Is Built This Way

Agent-written (Claude Code), 2026-12-12, run 7. Every factual claim in the narration or on screen, and where it comes
from. Paths are relative to the assignment-10 folder; `evidence/…` is this reel's copy (hashes in `gdd-evidence.json`).
`GDD.md` is the committed file at `57df00642` (sha256 `3e98b31b…5f8c`, 297 lines). Game evidence is film 1's capture of
game revision `57df00642` (build_id `f7f69e50…7492`, `../claude-liam-walker-magic-zhefan-a10-walkthrough/CAPTURE.md`).
Zhefan has not reviewed this file.

| Beat | Claim | Source |
|---|---|---|
| B00 | The ask is an illustrative reconstruction; the real input was GDD.md and CHANGE-BRIEF.md | labelled on the card and in the narration |
| B00 | GDD version 2.0 (2026-11-21) and its A10 update; ledger 4 delivered, 4 changed, 3 dropped, 4 added | `GDD.md:3`, `:136`; `README.md` ledger; `CHANGE-BRIEF.md` section 6 and revision 6 |
| B01 | Built: two rooms in front of a 3D cave, title, pause menu, three story scenes, saved best time, Windows export Zhefan played | `GDD.md` A10.3–A10.7; `PLAYTEST-2026-12-12.md` third session |
| B01 | Proposed: a boss theme and three more sounds; dropped: heal spell, traps, campfire | `GDD.md:222` (SND2); `CHANGE-BRIEF.md` section 6 |
| B02 | The five labels | `GDD.md:144-147` (excerpt) |
| B03 | The vision sentence; v2.0's two to three levels and the campfire restart; two rooms and the room reload | `GDD.md:9, 11, 43`; `GDD.md` A10.3 |
| B03 | Title to end screen tested by input; Zhefan's words "feels good" (感觉不错) after playing the export | `evidence/test_session_60fps.log` (9 checks); `evidence/PLAYTEST-2026-12-12.md` |
| B04 | Pillars 2 and 3 (excerpt); 1 and 4 | `GDD.md:15-18` |
| B04 | 45-tick wind-up, red or gold; R2 in `test_boss_rules`, 36 checks at 30/60/144 | `walker-magic-zhefan/features/boss/great_wolf.gd` (TELEGRAPH 45); `tests/test_boss_rules.gd:317-321`; `evidence/run7_start_SUMMARY.txt` |
| B04 | INTERRUPT!, ARMOURED and the bars checked by Zhefan with the sound off | `evidence/PLAYTEST-2026-12-12.md` third session |
| B05 | The loop at three scales; growl cancel (S1), red interrupt (R3); campfire and chest dropped; no save in v2.0, a best time now | `GDD.md:22-24, 109, 189`; `CHANGE-BRIEF.md` sections 3 and 6 |
| B06 | G1–G4 with their statuses | `GDD.md:28-31` (excerpt), `:163-166` (A10.2) |
| B07 | Cast row (excerpt); boss-room interval 0.35 → 0.70 s (revision 4) because in Zhefan's first playtest "holding attack wins" (`PLAYTEST-2026-12-12.md:12`); dash 0.10 s / 60 px / invulnerable / 2.0 s; the rock stops her fireballs and the wolf's body; heal and interact dropped | `GDD.md:40`, A10.3 (`:168-183`); `CHANGE-BRIEF.md` revisions 3–6; `features/player/player.gd:46-48`; `evidence/test_dash_60fps.log` |
| B08 | Red hit → stagger, INTERRUPT!; Shift on the wind-up's 43rd tick, through the wolf, no damage; tested at three rates; D1 open | film 1 session take frames 2995–3050, 3240–3330 (`capture-src/session-*.jsonl` there); `GDD.md:287` |
| B09 | v2.0 proposed the small wolves' state machine scaled up (excerpt); a behaviour tree written from scratch in A9; branch order; R1–R8, 36 checks × 3; "it reacted as I expected" | `GDD.md:48`; `CHANGE-BRIEF.md` section 1; `features/boss/great_wolf_tree.gd`; `evidence/test_boss_rules_60fps.log`; `evidence/PLAYTEST-2026-12-12.md` |
| B10 | Hidden: Patrol; seen beyond range: pause, chase, wind-up, the lunge stopped at the rock; hit: chase without sight to the rock, no wind-up, Patrol | film 1 chase take marks 1273–1458, 1655–1894; `coverage.json` there (sight-chase, hit-chase, no-attack-unseen) |
| B11 | Zhefan's prediction 1 | `CHANGE-BRIEF.md` section 7 |
| B11 | The audit on the A9 code: into the rock, eye inside its box, a ray starting inside a shape ignores it; wind-up at tick 96 from 143 px | `evidence/audit_hide_after_hit_run2_a9-code_60fps.log` (`first_attack_within_180_of_hit` 96, `prediction_held` false); `CHANGE-BRIEF.md` revision 2 (the reason, as Claude Code gave it) |
| B11 | Zhefan's decision: sight blocked from inside, the rock stops the great wolf's body; `fc0919d74`; six A9 assertions rewritten, approved, `e89ff9546` | `CHANGE-BRIEF.md` revisions 2 and 3; `evidence/commits.txt` |
| B11 | After the fix: CHASE@36 for 180 ticks, PATROL@216, no wind-up; `test_boss_rock_sight` 12 checks × 3 | `evidence/audit_hide_after_hit_run3_after-fix_60fps.log`; `evidence/run7_start_SUMMARY.txt` |
| B12 | Two to three levels (excerpt); the heal spell in the chest at the end of level 1; built: level 1 and the den; dropped for time; the chest in the 3D Gallery; warmth only from fire | `GDD.md:56, 60, 62`; `CHANGE-BRIEF.md` section 6; `GDD.md:204` (W3) |
| B13 | Four planned scenes (excerpt); three built; the campfire scene dropped; the tips card added; tested; portraits generated | `GDD.md:70, 205, 207`; `CHANGE-BRIEF.md` revision 6; `evidence/test_story_scenes_60fps.log`; `SOURCES.md` |
| B14 | Style (excerpt); the section-15 fallback; Zhefan chose it and insisted ("this is my game's feature"); the look; hit-stop and title card dropped | `GDD.md:80, 124`; `evidence/frictional_five_capacities.txt` (EI); `CHANGE-BRIEF.md` section 4b, revision 5, section 6 |
| B15 | Level 1 parallax behind the 2D layer; the A3 rock in the boss room matching its collider | film 1 session take 990–1240, 2860–3100; `CHANGE-BRIEF.md` revision 4 |
| B16 | Sound follows state (excerpt); music loop and five effects, tested; played with the sound on; four sounds proposed | `GDD.md:88-90, 222`; `evidence/run7_start_SUMMARY.txt` (test_audio 13, test_sound_triggers 11); `evidence/PLAYTEST-2026-12-12.md` |
| B17–B19 | The ledger, item by item | `CHANGE-BRIEF.md` section 6, revision 6; `README.md` ledger; `GDD.md:231-248` (A10.7) |
| B20 | "No save system" (excerpt); Zhefan's decision to save one thing; the brief `3e434ba75` before the save code `e868a4379`; still out | `GDD.md:106-112`; `CHANGE-BRIEF.md` section 3; `evidence/commits.txt` |
| B21 | Format, version first, the four cases, tmp then rename; 7 suites, 56 checks; APPDATA scratch; the real folder's 96 files identical; Zhefan quit, relaunched and saw the best time | `CHANGE-BRIEF.md` section 3; `evidence/test_save_*_60fps.log`; `evidence/run7_real-userdir-{before,after}.txt`; `evidence/PLAYTEST-2026-12-12.md` |
| B22 | Zhefan's words (excerpt) | `GDD.md:266-267`; `evidence/PLAYTEST-2026-12-12.md`; `PROMPTS.md` |
| B22 | Hiding never wins: 22 casts, wolf HP 10 at all three rates (30 fps: 21 casts at the far side); open floor wolf HP 2, player HP 1 at 60 | `evidence/audit_hide_and_shoot_run5_{30,60,144}fps.log`; `evidence/handoff_run5_fight_ticks.txt` |
| B22 | Peek-out fights 631 (10.52 s) and 775 (12.92 s); 451 before revision 5; film 1's skill route 608 (10.13 s), scripted | `evidence/handoff_run5_fight_ticks.txt`; `evidence/film1_session-result.txt` |
| B23 | Export target (excerpt); preset Windows Desktop, Forward+, no credentials, `8a47dbc89`; pack 3: 237 files, none of tests/, teach/, youtube/, logs/, .md; exe SHA-256 `82ad37c2…afeb3`; Zhefan double-clicked it and played a full session; frame time at 640×360, not 1080p | `GDD.md:117`; `evidence/test-report_export_section.txt`; `evidence/export_pack_3_listing.txt`; `evidence/export_release.log`; `evidence/test-report_evening_update.txt`; `evidence/performance_frame_time.txt`; `PERFORMANCE.md` section 4 |
| B24 | The 2D-to-3D risk (excerpt); the fallback taken, every earlier suite kept its count; boss room 0.692 vs 0.345 ms at 640×360 | `GDD.md:124`, `:257-259`; `evidence/performance_frame_time.txt` |
| B25 | Answered questions; D2–D4 done by play; D1 open (excerpt) | `GDD.md:128-132, 281-297` |
| B26 | Who owns what | `CHANGE-BRIEF.md` authorship; `FRICTIONAL.md` "Who did what (A10)" |
| B27 | The five capacities, each moment and commit | `evidence/frictional_five_capacities.txt` (`FRICTIONAL.md:121-140`); `evidence/commits.txt` |
| B28 | G3 is implemented, a human decision pending | `GDD.md:165` |
| B29 | The exact title and the handle | `beat_sheet.json` metadata |

## 2026-12-16 (run 8), agent-written

- **The GDD hash** on line 5 (`3e98b31b…5f8c`) is superseded: it hashed a working copy with mixed line endings from the
  A9 copy, not the committed file. `GDD.md` is now LF by `.gitattributes`, with two text fixes outside every excerpt,
  and the ledger is re-bound to `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340`. The 30 evidence
  files are re-hashed as LF; the two capture mp4s left the ledger (film media are not in git; hashes in film 1's
  `CAPTURE.md:68, 72`). Every old and new value: `CHECKS-REPORT.md`, run 8. All 21 excerpts are still exact.
- **B16.** The card "Human-checked: played with the sound on (third session)" comes from `PLAYTEST-2026-12-12.md`, third
  session (`:26` "by double-clicking it, sound on"; `:29` the music and sound effects), not from the GDD: `GDD.md:221`
  (SND1) says "Tested". The card stays (Zhefan's decision).
- **B17.** `GDD.md:237` (A10.7) now says the exported game was played by Zhefan, citing A10.9 and the third session, so
  it agrees with what B17 says.
- **B22.** `GDD.md` A10.8b and `TEST-REPORT.md`'s evening update now give 21 casts at 30 fps and 22 at 60 and 144, as
  the logs do and as D5 and row B22 above already said.
- The excerpts copied from `TEST-REPORT.md` (lines 25–36, 236–262) and `FRICTIONAL.md` (121–140) are as those files
  stood at `484fc7c85`; run 8 edited `TEST-REPORT.md`, so those line numbers name the copy, not today's file.

- **Second re-bind** (2026-12-16, run 8): the GDD hash `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340` → `3d2f76494a9f9012d13fbd9bec9ecd7b1ca103f1cb5c8438acb22c8d76a1e0cb`, after the revision-6 rows and D2-D4 were
  brought in line with A10.9's evening update (Zhefan's decision). No excerpt changed. B25's card (D2-D4 done by play,
  D1 open) now matches the rows below the excerpt too; D1's quoted line 287 still says "not yet played (pending)", while
  A10.9's update above it says D1 is not answered in Zhefan's words.
