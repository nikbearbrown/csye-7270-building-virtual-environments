# Patrol drone AI tutorial: verification record

*Translated into English from my Chinese original.*

**Date** 2026-12-16  
**Material checked** [first draft of the tutorial](TUTORIAL-DRAFT.md)  
**Method** Check the level's nodes and scripts; with Godot 4.7.2 headless, run the exercise checks and fixed placements, and record the assertion results, the drone's state, and the data in the F3 debug text.

## Results and tutorial revisions

| Task in the draft | What was checked | Actual result | Tutorial revision |
|---|---|---|---|
| Horizontal field of view | In a temporary copy, both zones compare against the full angle instead of the one-sided limit. | The sight test reports 10 R2 failures, including "41° outside the suspicion zone" and "25° outside the discovery zone". | Put the full angle, the one-sided limit and the boundary examples in one table, and add a 30° question. |
| Switching to Discovered (E2) | In a temporary copy, the discovery branch uses the suspicion distance. | The check at 8 m straight ahead still passes. At about 12 m straight ahead and about 9 m beside the column, Suspicious wrongly becomes Discovered. `8 PASS, 2 FAIL`. | Explain the sight level and the current state separately. Stress that the discovery branch uses the effective discovery distance, and that under unchanged conditions waiting does not push Suspicious up to Discovered. |
| Cover and effective distance | In a temporary copy, both zones multiply directly by the exposure ratio. | Two R4 value assertions fail. For `4/9`, 50 m times the ratio directly gives 22.2 m; with the project's square root it is 33.3 m. | Use one worked example to compare the actual distance, the table value, the two zones' exposure ratios and the effective distances, and map them to the F3 fields. |
| Look-around timer (E1) | In a temporary copy, a new noise at the same position keeps the old timer. | Frames 179 and 180 after the first noise still pass. The restart assertion after the second noise fails. `6 PASS, 1 FAIL`. | Add two timelines, one noise and a second noise at the same place, counted from the arrival frame `t=0`. |
| The state before and after switching the lights | At about 9 m, first get discovered with the lights on, then switch the ceiling lights off. Also check where the switch is in the main game and in both exercise scenes. | After the lights go off, the sight level drops to `SUSPICIOUS` while the state stays `DISCOVERED`. In all three scenes, `LightSwitch` is on the central column at `Z ≈ 35.5 m`. | Start every comparison round from Patrol, give two ways to get there (reset through cover, or run the scene again), and mark where the switch really is. |
| Running discovery distance (E3) | In a temporary copy, set the lights-on running discovery distance to 50 m. | 36 m passes, 45 m wrongly enters Discovered. `5 PASS, 1 FAIL`. | Have the reader first write predictions for 36 m and 45 m, before and after the change, and only then choose a value. The reference answer's exact value is removed from the text. |

## Demonstration check

Using the `solution` test map and the player's body at fixed starting positions, with the drone turned towards the player, each case was started separately. Standing, walking and running were supplied as per-physics-frame intents, and the lights were controlled by the same `CeilingLights`. Recorded: the state on the first physics frame, and the data that the F3 text reads. At both positions both exposure counts were `9/9`, and all 9 sight rays were cast.

| Position | Lights on: stand / walk / run | Lights off: stand / walk / run |
|---|---|---|
| About 9 m (F3 shows 8.9 m) | Discovered / Discovered / Discovered | Suspicious / Suspicious / Discovered |
| About 16 m (F3 shows 15.8 m) | Suspicious / Suspicious / Discovered | Suspicious / Suspicious / Discovered |

When you approach in live play, the patrol turns, footsteps and cover all change the input. The revised tutorial gives the table above as reference values with their conditions stated, and asks the learner to explain any difference using the actual panel readings.

## Check baseline

With the Godot 4.7.2 console build, the three exercises were rerun in `starter` and `solution` using the draft's commands. The deliberately broken experiments ran in separate temporary copies of the project, changing one thing at a time and restoring it before the next.

| Check | Unfinished `starter` | `solution` |
|---|---|---|
| E1 `check_e1_suspicious_to_patrol.gd` | 5 PASS, 2 FAIL, exit code 1 | 7 PASS, 0 FAIL, exit code 0 |
| E2 `check_e2_discovered.gd` | 9 PASS, 1 FAIL, exit code 1 | 10 PASS, 0 FAIL, exit code 0 |
| E3 `check_e3_run_distance.gd` | 5 PASS, 1 FAIL, exit code 1 | 6 PASS, 0 FAIL, exit code 0 |

These checks cover the values, the same-frame switches and the timing boundaries. The full tutorial adds three things for a person to check: label the state arrows with their triggers, say the three sight steps out loud, and explain one prediction error with an F3 reading.

**Revised version** [full tutorial](TUTORIAL.md)
