# TEST-REPORT — Assignment 9 (the patrol drone's state-machine brain)

*Translated into English from my Chinese original.*

> Every number from a machine check comes from the logs in `walker-survival-shooting/logs/`. Rows marked "[to be filled in]" are human checks that only I can do at the screen.

- **Game-source revision:** course-repo commit `4c23c9e8` (the English start point: game, starter, solution, logs). The tutorial and the debugging guide are in `dc449fc0`.
- **Godot:** 4.7.2-stable (log line 1: `Godot Engine v4.7.2.stable.official.ed1daf0bf`), Windows 11.
- **Renderer:** Forward+, D3D12, Jolt physics. Headless runs use a dummy renderer: node and resource state can be read back, nothing is drawn.
- **How to run:** every check goes through `scripts/run-test.sh <check>.gd 60`, which runs `--headless --fixed-fps 60`; `GODOT_PROJECT` picks the game (`godot`), `teach/starter` or `teach/solution`. Log names start with the project folder name.

## 1. Baseline (the earlier tests, before and after the change)

| Test | End of Assignment 7 | Assignment 9 (with the drone) | Log |
|---|---|---|---|
| `a3_asset_check.gd` | 55 PASS | 55 PASS | `godot_a3_asset_check_60fps.log` |
| `screen_glow_check.gd` | 29 PASS | 29 PASS | `godot_screen_glow_check_60fps.log` |
| `test_landing_dust_config.gd` | 157 | 157 | `godot_test_landing_dust_config_60fps.log` |
| `test_landing_dust_events.gd` | 27 | 27 | `godot_test_landing_dust_events_60fps.log` |
| `test_light_dust_config.gd` | 110 | 110 | `godot_test_light_dust_config_60fps.log` |
| `test_light_dust_state.gd` | 41 | 41 | `godot_test_light_dust_state_60fps.log` |

All have 0 failures and exit code 0. The Assignment 7 numbers come from the Assignment 7 TEST-REPORT ("After TUNING r2"). The tests of the tablet OS, the file system, the memo and Locke (`test_file_*`, `test_layer_boundaries`, `test_locke_*`, `test_mome_window`, `test_tablet_os`) also all pass on the English copy (71 / 105 / 38 / 29 / 10 / 8 / 70 / 30), but they print Chinese, so their logs are not uploaded.

## 2. The drone's behaviour (each observable rule)

`test_drone_brain.gd`: **51 PASS, 0 FAIL** in the game project (`godot_test_drone_brain_60fps.log`). The test loads the real test map. A "driver" fills the player body's intent every physics frame, and the brain runs in the real physics-frame loop; no decision function is called directly. Firing randomness uses a fixed seed.

| Rule | What was checked (assertions in the log) | Result |
|---|---|---|
| R2 view angles | Suspicion zone: 39° inside / 41° outside; discovery zone 23° / 25°; up-down 29° / 31° and 17° / 19°; straight below is a blind spot | 12 + 1 PASS |
| R3 distance table | Lights on, still / walk / run 50/10, 50/10, 50/32; lights off 25/7.5, 25/7.5, 25/25 | 6 PASS |
| R4 cover and √p | Whole body exposed 9/9; half the body behind a column 2/9, suspicion distance 50 × √(2/9) = 23.57 m; whole body behind the column, Patrol for all 60 frames | 7 PASS |
| R5 / R8 state change on the same frame | Suspicion-level sight at 20 m straight ahead → Suspicious on that same frame; discovery-level sight at 7 m → Discovered on that same frame | 4 PASS |
| R6 hearing | A jump 7.3 m behind → Suspicious on the landing frame (211); at 13.2 m, no change; **with the master audio bus muted** the result is the same (95 frames from landing to Suspicious both times) | 6 PASS |
| R7 Suspicious for 3 s | Back to Patrol exactly 180 frames after the look-around starts | 2 PASS |
| R9 / R10 firing and losing the player | All 30 rounds fired while Discovered; rhythm 6 / 6 / 60 frames; Suspicious exactly 600 frames after the last sighting, still firing at the last position meanwhile; the same seed gives the same 30 impact points twice | 5 PASS |
| R9 central spread calculation | Head 10.4% (10% ± 1.5%); every impact on the disc; mean distance from the centre 0.667 radius (a uniform disc gives 2/3); at 10 m the largest offset standing / walking / running is 0.50 / 0.75 / 1.00 m | 6 PASS |
| E3's starting point | Lights on, running: 30 m is Discovered, 36 m is Suspicious (the table says 32 m) | 2 PASS |

Rules that can only be checked by eye: R1 patrol (turn first, then fly; look left and right for 3 s at each point), R11 range outlines, R12 what the F3 debug view looks like. See section 5.

## 3. Cost

`cost_drone_brains.gd`, run once in each of three fresh processes, `--fixed-fps 60`, 60 warm-up frames and 300 timed frames per case, with the debug view of all 10 drones off while timing. The timing covers one brain frame plus the body's `apply_intent()` that it calls at the end (flying, turning the gun, the firing ray).

| | Run 1 | Run 2 | Run 3 | Budget |
|---|---|---|---|---|
| Empty scene, whole frame (mean / p99) | 0.002 / 0.004 ms | 0.002 / 0.004 ms | 0.002 / 0.003 ms | baseline |
| Test map, no drones | 0.286 / 0.513 ms | 0.283 / 0.419 ms | 0.281 / 0.397 ms | — |
| Test map + 10 drones | 1.087 / 3.037 ms | 1.108 / 2.968 ms | 1.080 / 3.034 ms | — |
| **Brain per drone per frame (mean)** | **45.3 µs** | **45.9 µs** | **44.5 µs** | ≤ 200 µs |
| Per drone per frame, p99 / max | 85 / 314 µs | 89 / 174 µs | 83 / 349 µs | recorded only |
| **10 drones per frame, total (mean / p99)** | **453 / 640 µs** | **459 / 618 µs** | **445 / 675 µs** | ≤ 2000 µs |

All three runs are 6 PASS, 0 FAIL (`godot_cost_drone_brains_60fps_run1..3.log`). One assertion makes sure the worst case is what was measured: every call cast all 9 rays. The maximum of a single call is pushed up by operating-system scheduling, so, following the revision of brief section 4.4, it is recorded but not asserted.

## 4. Exercise checks (starter must fail on an assertion, solution must pass)

| Check | starter | solution |
|---|---|---|
| E1 `check_e1_suspicious_to_patrol.gd` | 5 PASS, 2 FAIL, exit code 1 | 7 PASS, 0 FAIL, exit code 0 |
| E2 `check_e2_discovered.gd` | 9 PASS, 1 FAIL, exit code 1 | 10 PASS, 0 FAIL, exit code 0 |
| E3 `check_e3_run_distance.gd` | 5 PASS, 1 FAIL, exit code 1 | 6 PASS, 0 FAIL, exit code 0 |

Every starter failure is an assertion, with no `SCRIPT ERROR`. The failure messages, verbatim (`starter_check_e*_60fps.log`):
- E1: "3 seconds after reaching the suspicious position the drone should be back in Patrol, but on frame 180 the state is still Suspicious: the condition for returning to Patrol is missing, or the timer did not start on arrival"
- E2: "The player character is 8 m away, straight ahead, fully exposed: this should be Discovered, but the state is Suspicious: the Discovered condition may not be written yet, it may use the suspicion distance, or it does not check the discovery zone's angle"
- E3: "The player character is running at 36 m and the drone is still Suspicious: the running cell's discovery distance is still 32 m, not large enough"

Two other tests are not exercise checks: `test_drone_brain.gd` gives 41 PASS, 10 FAIL on starter and 51 PASS on solution; `cost_drone_brains.gd` gives 5 PASS, 1 FAIL on starter (without E2 the drone does not recognise the player, so it does not cast all 9 rays) and 6 PASS on solution.

### Do the checks catch the predicted mistakes? (planted errors)

In a temporary copy, one change at a time, restored after each run (from `teach/TUTORIAL-TRIAL.md`). The first four are exactly the four learner challenges predicted in brief section 6.

| Planted error | Predicted challenge it matches | Check that caught it |
|---|---|---|
| Both zones use the full angle instead of the one-side limit | Reading the angle as one side | Sight test R2: 10 failures |
| The Discovered branch uses the suspicion distance | Mixing up the two distances | E2: 8 PASS, 2 FAIL |
| Both zones multiply by the exposed ratio directly | Leaving out the √ | R4: 2 value assertions fail |
| A second sound at the same place keeps the old timer | Timer not reset | E1: 6 PASS, 1 FAIL |
| Lights-on running discovery distance set to 50 m | (a typical wrong answer to E3) | E3: 5 PASS, 1 FAIL |

This shows that every predicted mistake is caught by a check; it does not show that learners really make these mistakes.

## 5. Human checks

| Check | How | Result |
|---|---|---|
| F3 debug view (toggled in play) | Open the test map, press F6, toggle F3; check that the state name, the two distance formulas and the green / red rays agree with the ? / ! | 2026-12-16: I played it myself and found no problems |
| In play (each scenario several times) | Both scenarios, lights on and lights off: patrol, seen → Suspicious, discovered → firing, hiding until lost → looking → back to Patrol; the player's movement, collision, input and tablet unchanged | 2026-12-16: I played it myself and found no problems |
| Walk through the tutorial from a fresh clone | From a fresh clone of the `zhe-l-a9` tag, follow `teach/TUTORIAL.md` word for word | [to be filled in: after tagging and cloning] |
| Tryout by a real person | 2026-12-16, a real person (anonymous) worked from the tutorial draft: ran the three exercise checks on starter and solution; in a temporary copy, planted one error at a time and watched how the checks reacted; did the lights-on / lights-off comparison from section 4. I wrote up the record from their account in `teach/TUTORIAL-TRIAL.md` | 6 changes to the tutorial (see below) |

### One inspect-and-revise cycle driven by an observation

- **Observation:** discovered at about 9 m with the lights on, then the lights switched off. F3 shows the sight level dropping to `SUSPICIOUS` while the state stays `DISCOVERED`.
- **Judgement:** this is the designed behaviour (once Discovered, the drone leaves only after 10 s of seeing nothing at all), not a bug; but the draft's lights comparison did not say which state each round starts from, so readers would predict wrongly.
- **Change:** section 4 of the tutorial now starts every round from Patrol, gives two ways to get back to Patrol, and gives the switch's real position (on the central column at Z ≈ 35.5 m in all three scenes). The draft and the final version are both in `teach/` for comparison.

The other 5 changes to the tutorial are in the table in `teach/TUTORIAL-TRIAL.md`.

## 6. Known issues

- An obstacle whose top is at about 1.87–2.0 m can make the drone stick (the blocking ray is cast only from the body's centre); nothing on the current route is at that height; not fixed (`teach/DEBUGGING.md` item 4).
- Bullets do no damage and the player cannot die (set by the brief).
- The rotors do not spin and the red light does not blink.
- `test_drone_brain` prints "2 resources still in use at exit" when it quits; the Chinese original does too; it does not affect the result.
