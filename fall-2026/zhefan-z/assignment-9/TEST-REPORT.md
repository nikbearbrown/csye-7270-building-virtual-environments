# TEST-REPORT — Assignment 9: a behaviour tree for the great wolf

Written by Claude Code (agent) from the committed logs and records only. Every number below is copied from the log or
record cited next to it. The Assignment 7 report this file replaces is still in git history at `0f67e4f6`.

- **Source revision:** the game and the tests were last changed in `e07a93c3`; `teach/starter` and `teach/solution`
  were last changed in `acc2af21`. Every later commit changes documents and records only.
- **Engine:** Godot 4.7.2-stable, official build `ed1daf0bf`. Every log's first line reads
  `Godot Engine v4.7.2.stable.official.ed1daf0bf`.
- **Renderer:** Forward+, the default, because `walker-magic-zhefan/project.godot` sets none under `[rendering]`.
  The checks run headless, so they draw nothing; the cost logs record `"renderer":""`.
- **Machine:** Windows, recorded in the cost logs as `"os":"Windows 10.0.26300"` and
  `"cpu":"AMD Ryzen 9 8945HX with Radeon Graphics"`, `"logical_cores":32`. Commands run in Git Bash.
- **Wrapper:** every check runs through `scripts/run-test.sh`, headless with `--fixed-fps` unless noted. A run fails
  on a non-zero exit or on any `SHADER ERROR`, `SCRIPT ERROR`, `Failed loading resource`, `Failed to load resource`
  or `Parse Error` line.
- **Shaders:** after every session, `git diff --stat walker-magic-zhefan/shaders/` printed nothing.
- **Human checks** are Zhefan Zhang's, from `PLAYTEST-2026-12-09.md`, `teach/TRYOUT-2026-12-09.md` and, for the
  walkthrough, my record `teach/WALKTHROUGH-2026-12-09.md`.

## Baseline: 35 runs before and after

There are 21 suites and 35 runs. Every run reports 0 failures, both before the change (the logs as committed in
`acb4804a`) and after it (`logs/walker-magic-zhefan_test_*.log`, from the full run committed in `e07a93c3`). No
count changed:

| Suite | Rates | Checks, before = after |
|---|---|---|
| a3_assets | 60 | 22 |
| audio | 60 | 13 |
| cast | 60 | 11 |
| flow | 60 | 14 |
| player | 60 | 11 |
| sound_triggers | 60 | 11 |
| wolf | 60 | 13 |
| materials | 60 | 32 |
| fireball_impact_config | 60 | 54 |
| fireball_trail_config | 60 | 32 |
| clip_run | 60 | 17 |
| clip_lunge | 60 | 18 |
| clip_flicker | 60 | 12 |
| anim_structure | 60 | 11 |
| hurt_tint | 30, 60, 144 | 17 |
| fireball_impact | 30, 60, 144 | 14 |
| fireball_trail | 30, 60, 144 | 20 |
| pin_behaviour | 30, 60, 144 | 16 |
| anim_edges | 30, 60, 144 | 25 |
| afterimage | 30, 60, 144 | 6 |
| state_transitions | 30, 60, 144 | 17 |

The 13 suites from before Assignment 7 have the same counts in `logs/baseline-before/`. The small wolves' pin
(`test_pin_behaviour`) still passes 16 / 0 at every rate: the change did not move them.

## Technique behaviour: rules R1–R8

`walker-magic-zhefan/tests/test_boss_rules.gd` drives the real game loop. Input comes from `Input.parse_input_event`,
the fireball is cast at a chosen tick, and the generator is seeded. The test never calls the tree's tick.

The result is `WALKER TESTS: 36 checks / 0 failures` at 30, 60 and 144 fps
(`logs/walker-magic-zhefan_test_boss_rules_{30,60,144}fps.log`). The 36 PASS lines, observed values included, are
identical at all three rates, so every tick count is the same at every rate.

| Rule | Assertions | Observed (60 fps log; the same at 30 and 144) |
|---|---|---|
| R1 TELEGRAPH within one tick of the player coming within 160 px and in sight | 3: walk-in within one tick; in range at start, first tick; within 160 behind the rock, no telegraph | walk_in `PATROL@0 x83, TELEGRAPH@83 x45`; behind_rock `PATROL@0 x240` |
| R2 TELEGRAPH lasts 45 ticks, LUNGE the next tick for 24 | 2 | `{"run":["TELEGRAPH",83,45]}`, then `LUNGE@128 x24` |
| R3 (revised) a hit during TELEGRAPH staggers on the hit tick, and that cycle's LUNGE never starts; the next TELEGRAPH is gold and cannot be staggered; afterwards the next can be | 8: stagger on the hit tick; that cycle's lunge never starts; a full 45-tick telegraph after the stagger; first telegraph red and staggered; the next gold and armoured; a hit in it costs 1 HP and does not stagger; a still caster in range is lunged; after the armoured cycle, staggerable again | hit_telegraph `TELEGRAPH@0 x20, STAGGER@20 x40, IDLE@60 x1, TELEGRAPH@61 x45, LUNGE@106 x24`. Armoured: `"clip":"telegraph_armoured"`, `"eye_g":0.8`, `"line_g":0.8`. Hits inside it: `"hits_in_it":[68,92]`, then `"after":"LUNGE"`. Still caster: `{"lunge":["LUNGE",106,24],"player_hurt_tick":116,"wolf_hp":5}` |
| R4 a hit during LUNGE costs HP and does not cancel it | 2 | hit_lunge `TELEGRAPH@0 x45, LUNGE@45 x24, RECOVER@69 x40` |
| R5 RECOVER 40 ticks after LUNGE, and STAGGER 40 | 2 | `RECOVER@152 x40`; `{"run":["STAGGER",20,40]}` |
| R6 (revised) visible beyond range: a seeded pause, then a fast chase; not visible and not hit: patrol | 4 | approach `IDLE@0 x24, CHASE@24 x4, TELEGRAPH@28`; `{"chase_ticks":21,"measured_px_per_s":165.0,"player_run_px_per_s":110.0}` |
| R7 each fireball costs 1 HP; dead at 0, whatever the state | 4 | ten_hits ends `TELEGRAPH@242 x5, DEAD@247 x113`; kill_in_telegraph `DEAD@20`; kill_in_lunge `LUNGE@45 x4, DEAD@49` |
| R8 a hit while patrolling, pausing or chasing starts a chase at once, without line of sight, until R1 or 180 ticks | 8 | provoked_expires `PATROL@0 x38, CHASE@38 x180, PATROL@218`; hit_while_chasing `CHASE@38 x266` (the clock restarts); hit_in_pause `IDLE@40 x7, CHASE@47`; far_shooter reaches R1 alive (`"wolf_hp_then":4`) |
| Unnumbered | 3: every event on its tick; the lunge moves and costs the player 2 HP; the seeded pause gives the same run twice | |

**Other suites:**

| Suite | Result | Log |
|---|---|---|
| `test_boss_structure.gd` | 12 / 0 at 60. Covers the tree as the brief gives it, in priority order; the brief's numbers (`"Telegraph":45`, `"Lunge":24`, `"Recover":40`, `"Stagger":40`, `"hp":10`, `"range":160.0`); one AnimationPlayer on the physics callback; no boss script writing a keyed property; the armoured clip being the telegraph in gold | `logs/walker-magic-zhefan_test_boss_structure_60fps.log` |
| `test_boss_entry.gd` | 12 / 0 at 60. Enter on the CLEARED screen loads the boss room | `logs/walker-magic-zhefan_test_boss_entry_60fps.log` |

The entry log also ends with Godot's exit warnings: `4 ObjectDB instances were leaked` and
`2 resources still in use`. They are not among the wrapper's failure patterns.

**Mutations:** each was planted, run, and then reverted. All exited with failures on assertions; none had a `SCRIPT ERROR`.

| Mutation | Failures | Which | Log |
|---|---|---|---|
| The Sequence forgets its running child | 7 of 21 at 60 | R2 lunge length, R4 ×2, R5 ×2, R7 kill in lunge, the lunge's damage | `logs/mutation-a9-sequence-forgets-running-child_60fps.log` |
| The Selector does not reset the branch it leaves | 1 of 21 at 60 | R3: `{"run":["TELEGRAPH",61,25],"tick_after":"LUNGE"}` | `logs/mutation-a9-selector-no-reset_60fps.log` |
| Line of sight ignores the rock | 3 of 21 at 60 | R1 ×2, R6 behind the rock | `logs/mutation-a9-sight-ignores-rock_60fps.log` |
| The tree is ticked on `_process` | 5 of 21 at 60 | R3 stagger on the hit tick, R5 stagger length, R7 ×3 | `logs/mutation-a9-tree-on-process-clock_60fps.log` |
| No chase after a hit | 8 of 31 at each rate | all eight R8 assertions | `logs/mutation-a9-no-chase-after-hit_{30,60,144}fps.log` |
| The armour is never set | 4 of 36 at each rate | the four armour assertions of R3 | `logs/mutation-a9-armour-never-set_{30,60,144}fps.log` |

The totals differ because each mutation ran against the rules test as it stood then: 21 checks after B3, 31 after
the chase, 36 after the armour. Two failures the brief predicted did not happen. The ray never hits the boss's own
collider: R1 passes in scenario 1. The off debug view shows nothing: in `test_boss_debug`,
`off-by-default-hidden-and-idle` gives `{"ticks_shown_or_working":0}`, and the cost runs had `"debug_view_on":false`.

## Price

`walker-magic-zhefan/tests/cost_boss.gd` uses the Assignment 6 method: 60 warm-up frames, 300 timed frames, three
fresh processes with the cases in rotated order, `--fixed-fps 60` and the debug view off. In the loaded case 4 great
wolves see the player, and each tree ticked 300 times (`"tree_ticks_each":[300,300,300,300]`).

Logs: `logs/walker-magic-zhefan_cost_boss_60fps_run{1,2,3}.log`.

| Run | Empty scene, µs/frame | Room without wolves | Room with 4 wolves | Per agent vs the empty scene | Per agent vs the room without wolves (2 SE) |
|---|---|---|---|---|---|
| 1 | 3.81 | 201.69 | 331.45 | 81.91 | **32.44** (2.48) |
| 2 | 4.49 | 207.95 | 328.34 | 80.96 | **30.10** (2.60) |
| 3 | 4.01 | 204.80 | 326.85 | 80.71 | **30.51** (2.69) |

**Budget: 50 µs (0.05 ms) per agent per frame, on the AMD Ryzen 9 8945HX.** The figure judged against it is the
comparison with the room without wolves: about 30–32 µs per agent, within budget in all three runs.

That is the wolves' own price: the same room, with and without its four wolves, divided by four. The comparison with
the empty scene, 81 µs, also charges the agents for the room itself, which costs about 202–208 µs a frame with no
wolf in it. So that number is an upper bound, not the agents' cost. Judging against the room without wolves follows
Assignment 6, which compared an effect against the same scene with the effect off. Zhefan chose it on 2026-12-08.

The brief's text names the empty-scene baseline. Even the room-without-wolves figure includes each wolf's sprite,
clips and physics, so the tree alone costs less.

These runs were made at `fb91e367`, before the chase (`91e99346`) and the armour (`e07a93c3`); their states seen are
`LUNGE, TELEGRAPH, PATROL, RECOVER, IDLE, APPROACH`. They were not repeated after those changes (see Open).

## Exercise checks

There is one check per exercise, the same file in `teach/starter/tests/` and `teach/solution/tests/`. Each runs
through the real loop, at 60 fps.

| Check | Assertions | Starter | Solution |
|---|---|---|---|
| `ex1_sequence.gd` | stops at a failing condition; telegraph when in range; telegraph never restarts; telegraph, then lunge, then recover | `4 checks / 3 failures`, exit 1 (`logs/starter_ex1_sequence_60fps.log`) | `4 checks / 0 failures` (`logs/solution_ex1_sequence_60fps.log`) |
| `ex2_selector.gd` | nobody in sight: patrols; in range, the attack comes first; one branch acts per tick; a hit during the telegraph staggers | `4 / 3` (`logs/starter_ex2_selector_60fps.log`) | `4 / 0` (`logs/solution_ex2_selector_60fps.log`) |
| `ex3_condition.gd` | in range and in sight: telegraphs; beyond 160: no telegraph; behind the rock: no telegraph | `3 / 1` (`logs/starter_ex3_condition_60fps.log`) | `3 / 0` (`logs/solution_ex3_condition_60fps.log`) |

Every starter failure is on an assertion; the starter logs contain no `SCRIPT ERROR`.

**Each check isolates its exercise.** These runs show it:
- The starter with only the ex1 solution: ex1 4 / 0, ex2 4 / 3, ex3 3 / 1 (`logs/starter-plus-ex1_*.log`).
- The starter with the ex1 and ex2 solutions: ex1 4 / 0, ex2 4 / 0, ex3 3 / 1 (`logs/starter-plus-ex2_*.log`).

**Wrong answers.** These are the brief's typical wrong answers, each imported fresh with 0 error lines
(`logs/teach-wrong-answers/`). Each prints the brief's message:

| Wrong answer | Result | Message | Log |
|---|---|---|---|
| ex1: restart from child 0 every tick | 2 failures | `TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING` | `logs/wrong-ex1_ex1_sequence_60fps.log` |
| ex2: tick every child | 1 failure | `the boss patrolled and telegraphed in one tick: your Selector must stop at the first child that does not fail` | `logs/wrong-ex2_ex2_selector_60fps.log` |
| ex3: distance only | 1 failure | `the boss telegraphed through the rock: check line of sight, not only distance` | `logs/wrong-ex3_ex3_condition_60fps.log` |

## Debug visualization

Automated: `test_boss_debug.gd`, `20 checks / 0 failures` at 30, 60 and 144 fps
(`logs/walker-magic-zhefan_test_boss_debug_{30,60,144}fps.log`, PASS lines identical across rates). It checks:
- the view is off by default and does no work;
- F3 turns it on (`"on_from_tick":2`) and off again;
- the leaf shown at chosen ticks (Telegraph, Stagger, Lunge, Recover, Patrol, Pause, Chase);
- `every-tick-the-leaf-matches-the-state` gives `{"count":0,"mismatches":[]}`;
- `shows-the-armour-flag` gives `"ticks_showing_armoured":130`, `"wrong":[]`;
- the ray is red behind the rock and green in the open;
- `range-circle-is-160-px` gives `{"radius":160.0}`.

**HUMAN CHECK** (`PLAYTEST-2026-12-09.md`, 2026-12-09): "shows the right leaf over the boss, and ARMOURED during
the gold wind-up." The playtest records nothing by eye about the circle or the ray; only the test covers them.

## In play (HUMAN CHECK)

From `PLAYTEST-2026-12-09.md`, Zhefan's notes:

- **2026-12-08, first playtest:** from far away, the great wolf could be hit again and again, because it reacted only
  inside 160 px. Both wolves slide on one run frame.
- **2026-12-09, second playtest, sound off, several fights:**
  - the chase "comes after me; clear";
  - the red wind-up and the stagger with its flash are clear at normal speed;
  - the gold wind-up can be told apart and jumped away from;
  - behind the rock, the boss goes back to patrolling;
  - the defeat screen appears, and R restarts the fight.

  No change was needed.

## Fresh-clone walkthrough (HUMAN CHECK)

This record is mine (the agent's), not a human's, from `teach/WALKTHROUGH-2026-12-09.md`. I made two runs from a
local clone of this branch at `E:/7270/walk-a9`.

**Run 1:**
- The Windows checkout printed `Filename too long` errors and left out 26,241 files.
- The rest worked once `core.longpaths` was set.
- On the starter, the checks gave `4 / 3`, `4 / 3` and `3 / 1`. With each solution file pasted in, they gave `4 / 0`,
  `4 / 0` and `3 / 0`.
- Six tutorial changes followed: the long-path step, the `GODOT=` line, "among its FAIL lines", the full stub paths,
  the logs note and the F5 description.

**Run 2:**
- The same results.
- The challenge was measured in the clone: without the reset, the next wind-up after the stagger was `TELEGRAPH@62 x24`;
  with it, `TELEGRAPH@62 x45`.
- Five more changes followed, recorded in that file. They are committed in `0f14aed6` and listed in `638b1b56`.
- Not verified end to end: a fresh clone after `git config --global core.longpaths true`.

## Tryout (HUMAN CHECK)

From `teach/TRYOUT-2026-12-09.md`, Zhefan's record:
- **Who:** Zhefan's roommate, who programs but is not in this course.
- **What:** exercise 1, from the tryout package, using only the tutorial.
- **Result:** passed (`4 checks / 0 failures`, from `4 checks / 3 failures`) in about 30 minutes, with no help.
- **Where they were slow:** GDScript syntax, and what the tree nodes return.

They explained all five ideas back. Their explanation of objective 4, which no check covers, matches the challenge.

## Inspect-and-revise cycles

1. **Far-side shooting, then the chase.**
   - **Found:** in the 2026-12-08 playtest, the boss could be hit from far away and never reacted.
   - **Revised:** CHANGE-BRIEF revision 2026-12-08 (`f305e33d`): R6 revised and R8 added.
   - **Built and tested:** `91e99346`. R6 and R8 assertions pass at 30, 60 and 144. Removing the chase fails all 8
     R8 assertions at each rate.
2. **The stagger lock, then the armour.**
   - **Found:** while writing the R8 test, its far-side scenario expected a lunge and never saw one. A player casting
     on every 21-tick cooldown staggers every 45-tick wind-up.
   - **Revised:** CHANGE-BRIEF revision "the stagger lock" (`fb8f6ff4`): R3 revised.
   - **Built and tested:** `e07a93c3`. The still caster is now lunged (`"lunge":["LUNGE",106,24]`). Never setting the
     armour fails 4 assertions at each rate.
3. **The tryout, then three tutorial changes.**
   - **Found:** the roommate found section 3's sentence and note contradictory, was afraid of editing the path, and
     found the `{...}` confusing.
   - **Revised:** `4f1ef0cd`. Section 3's sentence, rewritten by Zhefan; a before/after example for the `GODOT=` line;
     a new part, "How to read a check's output". Its example matches the starter's real ex1 line
     (`{"first_in_range_tick":45,"first_telegraph_tick":-1}`, `logs/starter_ex1_sequence_60fps.log`).

## Open

- **The far-side damage gap.** A still player starting 440 px away (`"start_distance":439.25`), casting on every
  cooldown, kills the boss during its armoured wind-up: far_shooter shows `STAGGER@170 x40, IDLE@210 x1,
  TELEGRAPH@211 x31, DEAD@242`. At 45 ticks, that wind-up would end, and the lunge start, at tick 256.

  The committed check asks only that the wolf reach R1 alive (`"wolf_hp_then":4`), and it passes. A stronger check
  ("the still caster is lunged") was tried and not kept; how much HP would close the gap is not in a kept log. Zhefan
  chose to leave the numbers (10 HP, the A2 damage) for the final project's balancing (`DEBUGGING.md` #8).
- **The one-frame run.** Both wolves slide across the floor on one run frame (playtest 2026-12-08). It is deferred to
  the final project (CHANGE-BRIEF revision 2026-12-08); a run cycle would change the small wolf, which this
  assignment keeps fixed.
- **The price was not re-measured after the chase and the armour.** The three cost runs are from `fb91e367`.

## Price, re-measured 2026-12-12 on the final game

The price was re-measured at `4f69a95f`, on the same machine (`"cpu":"AMD Ryzen 9 8945HX with Radeon Graphics"`,
`"os":"Windows 10.0.26300"`, Godot 4.7.2). The game source is unchanged since `e07a93c3`, so the chase and the armour
are in. The method:

- `walker-magic-zhefan/tests/cost_boss.gd`, unchanged since `91e99346`; since `fb91e367` only a header comment changed (its list of states);
- three cases: an empty-scene control, the room without wolves, and the room with 4 great wolves;
- 60 warm-up and 300 timed frames per case;
- three fresh processes (`COST_RUN=1, 2, 3`, the case order rotated), `--fixed-fps 60`, debug view off.

Logs: `logs/cost-boss-final_run{1,2,3}.log`. The earlier logs, `logs/walker-magic-zhefan_cost_boss_60fps_run{1,2,3}.log`,
are kept as they were.

| Run | Empty scene, µs/frame | Room without wolves | Room with 4 wolves | Per agent vs the empty scene | Per agent vs the room without wolves (2 SE) | `fb91e367`: vs the empty scene | `fb91e367`: vs the room without wolves (2 SE) |
|---|---|---|---|---|---|---|---|
| 1 | 3.69 | 203.43 | 352.94 | 87.31 | **37.38** (2.47) | 81.91 | 32.44 (2.48) |
| 2 | 5.07 | 215.18 | 361.97 | 89.23 | **36.70** (2.67) | 80.96 | 30.10 (2.60) |
| 3 | 4.36 | 221.47 | 346.29 | 85.48 | **31.21** (2.88) | 80.71 | 30.51 (2.69) |

**Verdict: within the 50 µs (0.05 ms) budget per agent per frame in all three runs.** The budget figure is the
comparison with the room without wolves, as in the earlier Price section: 31.21–37.38 µs. It is higher than at
`fb91e367` (30.10–32.44) by about 1 to 7 µs per run. The comparison with the empty scene, 85.48–89.23 µs, also charges
the room to the wolves and remains an upper bound, over 50 as before.

The three new runs disagree with each other by more than their 2 SE: 31.21 against 36.70 and 37.38. The room without
wolves alone also drifted between processes, from 203.43 to 221.47 µs/frame. So part of the rise may be the
machine's state, not the new branches. These runs do not separate the two.

**What the wolves did during the timed frames.** In every run, `"load":{"as_claimed":true,...}`:

- `"wolves":4`, `"tree_ticks_each":[300,300,300,300]` and `"debug_view_on":false`;
- `"states_seen":["LUNGE","TELEGRAPH","RECOVER","IDLE","PATROL","CHASE"]`. CHASE is the chase branch, and IDLE is the
  seeded pause before it.

At `fb91e367` the states were `LUNGE, TELEGRAPH, PATROL, RECOVER, IDLE, APPROACH`; APPROACH is the branch the chase
replaced.

The armour: its flag is written to the blackboard and read by "Hit while telegraphing?" on every tick
(`great_wolf.gd:173`, `great_wolf_tree.gd:48`), so that cost is in these figures. But the test casts no fireball, so
no STAGGER, no armoured (gold) telegraph and no hit-triggered chase happened in the timed frames. Exercising them
would need a change to `cost_boss.gd`, which this re-measure kept unchanged.

The film (game source `35bd9807`) was made before this re-measure and says the cost was not re-measured; this section
supersedes that.

**Nothing else changed.** The full suite was run once more at `4f69a95f`, through `scripts/run-test.sh`: the 35
baseline runs and every boss suite at its rates (boss_rules and boss_debug at 30, 60 and 144; boss_structure and
boss_entry at 60). All 43 runs exited 0 with 0 failures. The counts are the same as above, and boss_rules is 36 and
boss_debug 20 at every rate.

Against the committed logs, the only differences are Godot's exit-warning counts (`ObjectDB instances were leaked`,
`resources still in use`) and the timing figure in `test_fireball_impact_config`'s `cpu-price` observation. No check
line changed. The re-run's logs and a one-line-per-run summary are in `logs/recheck-2026-12-12/`. The committed
`logs/walker-magic-zhefan_test_*.log` were left as committed.
