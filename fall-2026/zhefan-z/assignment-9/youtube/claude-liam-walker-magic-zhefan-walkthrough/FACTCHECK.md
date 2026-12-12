# FACTCHECK — A Behaviour Tree for the Great Wolf

Agent-written (Claude Code), 2026-12-09. Every factual claim in the narration or on screen, and where it comes from.
Paths are relative to the assignment-9 folder. "Take log" means `youtube/claude-liam-walker-magic-zhefan-walkthrough/capture-src/<take>-ticks.jsonl`
and `-result.txt`. Nothing here was checked against a commercial game. The film makes no claim about any commercial
game's AI, and says the "why games use it" beat is Zhefan's reading.

| Beat | Claim | Source |
|---|---|---|
| B00 | The opening prompt is an illustrative reconstruction; the real input was the change brief | `CHANGE-BRIEF.md` (claude.ai drafted it from Zhefan's choices; Zhefan accepted it) |
| B00 | Godot 4.7.2; rules R1–R8, 36 checks pass at 30, 60, 144 fps | `logs/walker-magic-zhefan_test_boss_rules_{30,60,144}fps.log`; `TEST-REPORT.md:59` |
| B00 | The game idea: The Little Flame Witch, a great wolf boss | `CHANGE-BRIEF.md` ("first piece of my Assignment 8 pitch (*The Little Flame Witch*)") |
| B01 | One boss room, two scenarios (flat; a rock that blocks sight) | `CHANGE-BRIEF.md` "Scenarios" |
| B01 | The small wolves keep the A7 state machine; Godot has no built-in behaviour tree | `CHANGE-BRIEF.md` (intro; "Short answers" 1) |
| B01 | Limits: one-frame run; far side too safe | `CHANGE-BRIEF.md` revision 2026-12-08; `TEST-REPORT.md` "Open" |
| B02 | The tree, as shown | `walker-magic-zhefan/features/boss/great_wolf_tree.gd:6-12` (header comment) and `build()` `:23-37` |
| B02 | One tree tick per physics tick, 60 Hz | `CHANGE-BRIEF.md` "Short answers" 2; `project.godot` (no physics rate set) |
| B03 | Three results; RUNNING while an action takes many frames; Telegraph 45 ticks | `walker-magic-zhefan/features/ai/bt/bt_node.gd`; `CHANGE-BRIEF.md` R2; `GreatWolf.TELEGRAPH_TICKS = 45` (`great_wolf.gd:36`) |
| B04 | "Why games use it" is Zhefan's reading; the chase came in as two new branches after the playtest | `great_wolf_tree.gd:10-11` (Hit chase, Sight chase branches); commit `91e99346`; `CHANGE-BRIEF.md` revision |
| B05 | The learner and the four objectives | `CHANGE-BRIEF.md` "The learner", "Learning objectives" (`:30-37`) |
| B06 | Scripted input via `Input.parse_input_event`; isolated copy; Movie Maker; 640×360 ×6 nearest; tick logs; take fails itself; audio muted | `CAPTURE.md`; `capture-src/capture_driver.gd`; `capture-src/capture.sh` |
| B07 | Debug view: leaf "Patrol (RUNNING)", path "Root > Patrol", 160 px circle, ray red behind the rock | walk-in take log ticks 0–112 (`PATROL`, `ray_blocked: true`, `leaf: Patrol`); frame 60 viewed; `GreatWolf.LUNGE_RANGE = 160` (`great_wolf.gd:35`) |
| B08 | F3 on tick 6; two lunges; four hearts gone | `walk-in-inputs.jsonl` (F3 tick 6); `walk-in-result.txt` (two LUNGE runs); take log `php` 5 → 3 → 1 |
| B09 | Ray green, leaf Telegraph on that tick, path Root > Attack branch > Telegraph; 45 ticks; then Lunge, Recover | walk-in take log tick 113 (`TELEGRAPH`, `ray_blocked: false`); frames 114–200 viewed |
| B10 | Scenario one in range from the first tick; stagger; gold wind-up; walk away and jump; lunge misses; HP 5 → 5 | `red-gold-jump-result.txt`; inputs (A 66, Space 100); take log `php` 5 throughout |
| B11 | Hit during Telegraph → Stagger on the hit tick, under Stagger branch; no lunge that cycle; ARMOURED | red-gold-jump take log tick 22 (`STAGGER`, `arm: true`, wolf hp 9); frames 23–30 viewed |
| B12 | Gold = cannot be staggered; a hit costs 1 HP; lunge after 45 ticks | `CHANGE-BRIEF.md` R3 revised; take log TELEGRAPH@63 x45 armoured |
| B13 | 440 px away, casting every cooldown; in the first playtest the wolf reacted only inside 160 px | far-hit-chase start x 60 vs 500; `CHANGE-BRIEF.md` revision "What I saw" |
| B13, B14 | First hit starts a chase at once, without line of sight; leaf Chase under Hit chase branch; 165 px/s; telegraph; stagger | far-hit-chase take log tick 78 (`CHASE`, `ray_blocked: true`), 159, 170; `CHASE_SPEED = 165.0` (`great_wolf.gd:46`) |
| B15 | Gold wind-up; tenth hit kills before the lunge starts; the gap is open | far-hit-chase: TELEGRAPH@211 x31 armoured, DEAD@242, wolf hp 0; `TEST-REPORT.md` "Open" |
| B16 | Seeded pause (the only randomness), chase, red telegraph; hit during lunge costs 1 HP; lunge runs 24 ticks; player loses 2 HP | sight-chase-lunge-hit take log: IDLE x24 (leaf Pause), CHASE x8, TELEGRAPH@32, LUNGE@77 x24, wolf hp 10 → 9 at tick 85, `php` 5 → 3 at 89; `CHANGE-BRIEF.md` "Short answers" 3, R4 |
| B17 | `Sequence._tick` lines; forgetting the running child cuts the lunge to one tick; mutation 7 of 21 | `walker-magic-zhefan/features/ai/bt/bt_sequence.gd:11-23` (verbatim); `teach/TUTORIAL.md` section 3 (rewritten sentence); `logs/mutation-a9-sequence-forgets-running-child_60fps.log` |
| B18 | Telegraph 45, Lunge 24, Recover 40 in order | walk-in-result.txt |
| B19 | `Selector._tick` lines; without the reset the next wind-up is 25 ticks | `bt_selector.gd:13-24` (verbatim); `logs/mutation-a9-selector-no-reset_60fps.log` (`"run":["TELEGRAPH",61,25]`) |
| B20 | After the stagger the next wind-up runs a full 45 | red-gold-jump-result.txt (TELEGRAPH@63 x45) |
| B21 | `PlayerInRange.in_range` lines; the game's condition makes the same two tests; mutation 3 of 21 | `teach/solution/boss/player_in_range.gd:16-21` (verbatim); `great_wolf_tree.gd:51-52` and `great_wolf.gd` sight ray; `logs/mutation-a9-sight-ignores-rock_60fps.log` |
| B23 | The armour flag set on Stagger, marked by the armoured Lunge, cleared after its Recover; gold clip; tree ignores hits while armoured; mutation 4 of 36 | `great_wolf.gd:205-216` (verbatim); `great_wolf_tree.gd:48`; `logs/mutation-a9-armour-never-set_{30,60,144}fps.log` |
| B24 | ARMOURED through the gold cycle; cleared; next wind-up red | red-gold-jump take log: `arm` true ticks 22–171, false from 172; TELEGRAPH@173; frame 180 viewed (red line, no ARMOURED) |
| B25 | Starter stub answers SUCCESS without ticking; idle 220 ticks; 3 of 4 fail; the message | `teach/starter/bt/bt_sequence.gd:8-10`; `try/ex1-starter-fail.log` (real output) |
| B26 | The fix = the solution's Sequence | `teach/solution/bt/bt_sequence.gd:7-28` (identical to the game's) |
| B27 | Telegraph at 45 for 45, Lunge 24, Recover 40; 4 checks / 0 failures | `try/ex1-starter-fixed-pass.log` (real output) |
| B28 | The challenge: own Selector without reset passes all three checks; next wind-up short by the ticks run; add reset; one sentence; no check | `teach/TUTORIAL.md` section 6 |
| B29 | 36 assertions at 30/60/144; six mutations each caught; exercise checks starter FAIL on assertions, solution PASS; 30–32 µs per agent vs 50 µs on the Ryzen 9 8945HX, measured at fb91e367; not re-measured | `TEST-REPORT.md` (Technique behaviour, Price, Exercise checks, Open) and the logs it cites |
| B30 | Roommate who programs, not in the course; exercise 1 passed in about 30 minutes; no help; three changes | `teach/TRYOUT-2026-12-09.md`; commit `4f1ef0cd` |
| B31 | Next step: run cycle; far-side balance | `CHANGE-BRIEF.md` revision ("planned for the final project"); `TEST-REPORT.md` "Open" |
| B32 | Who did what | `CHANGE-BRIEF.md` authorship line and revisions marked "(mine)"; commit messages `f305e33d`, `fb8f6ff4`, `0f14aed6`, `f77c8fe1`, `5defae40`, `91e99346`, `e07a93c3`, `acc2af21` |
| B32 | Revision shown 35bd9807; game source unchanged since e07a93c3 | `CAPTURE.md` (git tree hashes) |
| B33 | Verdict lines | the rows above |
| B34 | The prompt and the experiment | `teach/TUTORIAL.md` section 6 |

## Not claimed

- No claim that any commercial game uses behaviour trees, or how.
- No claim that the fight is fair or fun: those are Zhefan's judgments, from `PLAYTEST-2026-12-09.md`, and the
  far side is open.
- No real-time frame-rate claim from the captures (Movie Maker is offline rendering).
- No claim that the film covers the whole game (`coverage.json` "scope").
