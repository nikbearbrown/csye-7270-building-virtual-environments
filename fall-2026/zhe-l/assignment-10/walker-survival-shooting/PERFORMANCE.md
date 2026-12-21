# PERFORMANCE — Frame budget (Assignment 10)

> Assignment text: "Frame budget: The Assignment 6 particle cost script and the Assignment 9 AI cost script on the final build, against their a6 and a9 numbers, in PERFORMANCE.md."
>
> First draft. Only real measured numbers are written; where something is a guess, it says "guess".

## 1. What this was measured on

| Item | Value |
|---|---|
| Date | 2026-12-21 |
| Engine | Godot 4.7.2-stable (`v4.7.2.stable.official.ed1daf0bf`), console build `Godot_v4.7.2-stable_win64_console.exe` |
| Project | The working project `godot/` (the current state of the final game, not committed) |
| Renderer | Project setting Forward+ (the log prints `forward_plus`). **But headless (`--headless`) Godot uses a dummy renderer**, and the GPU name in the log is the empty `''`: GPU particle simulation, preprocessing and all drawing do not run, so everything below is **CPU time**; for the GPU part see section 4 |
| OS | Windows 11 (10.0.26300) |
| Machine | The same laptop as Assignment 6 / Assignment 9 (the graphics card recorded in Assignment 6: NVIDIA GeForce RTX 5070 Ti Laptop GPU) |
| How it was run | From the working folder, `./scripts/run-test.sh <script> 60 300`: `--fixed-fps 60`, timeout 300 s, APPDATA pointed at the scratch folder, checking before and after that the player's real save did not change |
| Logs | `performance/`: after the fix, `cost_effects_60fps_fixed_run1.log`, `cost_effects_60fps_fixed_run2.log` (used in section 2); before the fix, `cost_effects_60fps_run1.log`, `cost_effects_60fps_run2.log` (only used to explain the problem in 2.3); `cost_drone_brains_60fps_run1.log`, `cost_drone_brains_60fps_run2.log` |

Each script was run twice, each run in a new process, one after the other (not at the same time).

## 2. Assignment 6 particle cost script `cost_effects.gd`

### 2.1 Where the script comes from and what changed

- The Assignment 6 script was only in the course repo (`assignment-6/walker-survival-shooting/godot/tests/cost_effects.gd`); this time it was copied into the working project as `godot/tests/cost_effects.gd`.
- **Only one path changed:** `BASE_SCENE` from `res://base.tscn` to `res://maps/test_all/base.tscn` (after Assignment 6 the base scene moved into `maps/test_all/`). The names `Player`, `LandingDust`, `LandingDust/Dust`, `LightDust` in the scene did not change, so the node paths needed no change.
- The method, frame counts (60 warm-up, 300 timed, 3 runs per case, run in rotation), the five cases, and the "is the difference within the noise" judgement did not change. In my working copy its comments and printed descriptions are in Chinese; the repository copy has them in English.

Command:

```bash
./scripts/run-test.sh cost_effects.gd 60 300
```

### 2.2 Results (milliseconds per frame, mean of the 3 run means)

The table below is the two reruns **after fixing the error in 2.3** (`cost_effects_60fps_fixed_run1/2.log`). Both runs exited with code 0; there is not a single `Not supported` line in the logs, and no other `ERROR` either.

| Case | Assignment 6 | This time run 1 | This time run 2 |
|---|---|---|---|
| 1 empty scene | 0.0041 | 0.0062 | 0.0074 |
| 2 base, both effects off | 0.3110 | 0.5764 | 0.5738 |
| 3 effect A: one puff kept alive | 0.3167 | 0.6180 | 0.5841 |
| 4 effect B: lights on, 1300 particles spawning | 0.3356 | 0.5941 | 0.5486 |
| 5 control: CPUParticles3D × 10000 | 1.8764 | 2.3100 | 2.2356 |

Difference of the effects themselves (compared with "both off"):

| | Assignment 6 | This time run 1 | This time run 2 | Brief prediction |
|---|---|---|---|---|
| Effect A | +0.006 ms (noise 0.013, same) | +0.042 ms (noise 0.054, same) | +0.010 ms (noise 0.063, same) | within 0.05 ms headless |
| Effect B | +0.025 ms (noise 0.041, same) | +0.018 ms (noise 0.054, same) | −0.025 ms (noise 0.040, same) | within 0.05 ms headless |

("Noise" = whichever of the two cases has the wider range of per-run means, the same definition as in Assignment 6.)

- The CPU share of both effects is within the noise in both runs, and also within the brief's predicted 0.05 ms, the same conclusion as Assignment 6.
- The base scene itself grew from 0.31 ms in Assignment 6 to about 0.57 ms (+0.26 ms). Since Assignment 6 a lot was added to the base (tablet system, backpack, interaction prompt, saves, light switch...); this difference was not broken down, and how much each part takes **cannot be guessed**; it is only recorded. It is still far below a 16.7 ms frame.

### 2.3 A problem found before the fix: the base scene was at about 26 ms

The first runs (`cost_effects_60fps_run1/2.log`, before the fix) had the base scene at 25.61 / 26.24 ms per frame, and each log had 3249 lines of the same error:

```
ERROR: Not supported by this display server.
   at: keyboard_get_keycode_from_physical (servers/display/display_server.cpp:1224)
   [0] _interact_key_name (res://characters/human/player/player_controller.gd:237)
   [1] _update_interact_prompt (res://characters/human/player/player_controller.gd:226)
   [2] _physics_process (res://characters/human/player/player_controller.gd:150)
```

- 3249 = 3 cases that use base × 3 runs × 361 frames per run: in the base scene **it is reported once every physics frame**.
- Source: when the main character's brain updates the interaction prompt every frame, `_interact_key_name()` calls `DisplayServer.keyboard_get_keycode_from_physical()` to turn the physical key F into the letter on the current keyboard layout. The headless display server does not support this call, so it reports an error every frame and prints the call stack. This was added after Assignment 6 (there was no interaction prompt in Assignment 6).
- Temporary diagnosis at the time (the script was deleted after measuring, no log kept): one call to this function on its own took about 17 ms; with the main character brain's physics processing turned off, base dropped to about 0.46 ms.
- **Fix (game code changed):** `_interact_key_name()` in `player_controller.gd` first checks `DisplayServer.get_name() == "headless"` before the call; if so, it uses `OS.get_keycode_string(key.physical_keycode)` directly (the letter at that position on a US keyboard) and no longer asks for the keyboard layout. In a real window it takes the original path, unaffected.
- Rerun after the fix: 0 lines of this error in the logs, base back to about 0.57 ms (section 2.2), and the precision of the effect differences back to the 0.05 ms level.
- The five tests that use the interaction prompt (`test_game_loop`, `test_layer_boundaries`, `test_keypad_lock_panel`, `test_inventory_world`, `test_light_dust_state`) were rerun after the fix, all with exit code 0.
- Whether this call also takes time in a real window: **not measured**. The Windows display server supports the call and does not report an error; saying it does not cost these 25 ms in the real game is a guess.

### 2.4 Control and empty scene

- Empty scene 0.004 → 0.006–0.007 ms, control (10,000 CPU particles) 1.88 → 2.24–2.31 ms. The ruler can still see CPU cost (the control is 2.2–2.3 ms above the empty scene, far more than the noise).
- The empty scene and the control, two cases unrelated to the game code, are also both slower than in Assignment 6 (the control about 19–23% slower). Guess: the state of this laptop today (power mode, temperature, background programs) differs from the day of Assignment 6. Not measured, only a guess.

## 3. Assignment 9 AI cost script `cost_drone_brains.gd`

- The script is in the working project, unchanged. Since Assignment 9 the drone code differs in only two places: the sight ray in `drone_sight.gd` got a `collision_mask` line, and the drone scene got `drone_idle_visual.gd`.
- This script uses "the test map + a main-character body standing still", with no PlayerController, so it is **not affected by the error in 2.3**: neither log has any `ERROR` line, each is 6 PASS, 0 FAIL, exit code 0.
- Assignment 9 ran it three times then (three new processes); this time it was run twice, as the task said.

Command:

```bash
./scripts/run-test.sh cost_drone_brains.gd 60 300
```

| | Assignment 9 (runs 1 / 2 / 3) | This time run 1 | This time run 2 | Budget |
|---|---|---|---|---|
| Empty scene, mean per whole frame | 0.002 / 0.002 / 0.002 ms | 0.006 ms | 0.005 ms | baseline |
| Test map, no drones, mean per whole frame | 0.286 / 0.283 / 0.281 ms | 0.472 ms | 0.489 ms | — |
| Test map + 10 drones, mean per whole frame | 1.087 / 1.108 / 1.080 ms | 2.165 ms | 1.696 ms | — |
| **Per drone per frame (mean)** | **45.3 / 45.9 / 44.5 µs** | **80.1 µs** | **63.5 µs** | ≤ 200 µs |
| Per drone per frame, 99th percentile / max | 85/314, 89/174, 83/349 µs | 206 / 435 µs | 146 / 447 µs | recorded only |
| **10 drones per frame total (mean / 99th percentile)** | **453/640, 459/618, 445/675 µs** | **801 / 1463 µs** | **635 / 1138 µs** | ≤ 2000 µs (both) |
| Calls that cast all 9 rays | all | 3000 / 3000 | 3000 / 3000 | worst case holds |

Compared with Assignment 9:
- **Still within budget:** per-drone means 80.1 / 63.5 µs ≤ 200 µs; 10-drone totals, mean 801 / 635 µs and 99th percentile 1463 / 1138 µs, all ≤ 2000 µs.
- **But slower than Assignment 9, and not noise:** the three Assignment 9 per-drone means were between 44.5 and 45.9 µs; this time the two runs are 63.5 and 80.1 µs, about 1.4–1.8 times Assignment 9; the two runs also differ by 17 µs, much more than the difference between the three Assignment 9 runs (1.4 µs). The 99th percentile's margin to the budget shrank from about 1300 µs in Assignment 9 to about 540 µs in run 1 this time.
- In run 1, the per-drone per-frame 99th percentile of 206 µs is over 200 µs, but by brief 4.4 this item is only recorded, not asserted (the budget assertion is on the mean).
- Why it got slower: **not found out**. The empty scene (0.002 → 0.005–0.006 ms) and the test map without drones (0.28 → 0.47–0.49 ms) also got slower by about 1.7 times, and the control in section 2 also got slower (the section 2 control was rerun after the fix, and is likewise about 20% slower), so the guess is that this machine is mainly slower overall today than it was then; whether the sight ray's `collision_mask` and the new `drone_idle_visual.gd` have any effect was not measured separately; also a guess.

### 3.1 Five more runs later (2026-12-21, after fixing the headless error)

| Which run | Per drone per frame mean | Per drone 99th percentile | 10-drone total mean | 10-drone total 99th percentile | Result |
|---|---|---|---|---|---|
| Inside whole-suite run 1 (`after-headless-fix/run1/`) | 87.9 µs | 236 µs | 879.3 µs | 1547 µs | 6 PASS |
| Inside whole-suite run 2 (`after-headless-fix/run2/`) | 72.4 µs | 249 µs | 724.1 µs | **2111 µs** | **5 PASS 1 FAIL** (99th percentile over 2000 µs) |
| Separate run 3 (`performance/cost_drone_brains_60fps_run3.log`) | 62.9 µs | 155 µs | 628.8 µs | 1033 µs | 6 PASS |
| Separate run 4 (`run4.log`) | 64.6 µs | 176 µs | 646.0 µs | 1256 µs | 6 PASS |
| Separate run 5 (`run5.log`) | 66.7 µs | 166 µs | 667.1 µs | 1261 µs | 6 PASS |

- Of seven runs, **one** did not pass: inside whole-suite run 2, the 10-drone total's 99th percentile was 2111 µs, over the 2000 µs budget (5.6% over). That run's maximum of 5068 µs is also far above the other runs (1142–2219 µs).
- Three separate runs right after it were all within budget, 99th percentile 1033–1261 µs.
- The means are within budget in all seven runs (per drone 62.9–87.9 µs ≤ 200 µs, 10 drones 629–879 µs ≤ 2000 µs).
- Guess: that run hit a burst of chance long frames (the whole suite had been running for about half an hour, and the machine may have been doing something else), not the drone getting more expensive. This is only a guess; what the machine was doing at the time was not checked.
- To be honest: **the 99th percentile's margin to the budget is much smaller than in Assignment 9** (Assignment 9 about 620–675 µs, this time mostly 1000–1550 µs), and one burst of chance long frames can push it over the line. "Slower than Assignment 9 by 1.4–1.8 times, cause not found", from section 3, is still not found.

### 3.2 Numbers on the final build (2026-12-21, night, in the whole-suite run after the export)

After the start screen changed to sitting on the steps, the rails lost their collision, the run animation was wired in, and "Editable Children" was added, the whole suite was run twice (`after-export/`), with both cost scripts in it:

| | Assignment 9 (three runs) | Final build run 1 | Final build run 2 | Budget |
|---|---|---|---|---|
| Per drone per frame mean | 45.3 / 45.9 / 44.5 µs | 47.7 µs | 44.2 µs | ≤ 200 µs |
| Per drone 99th percentile / max | 85/314, 89/174, 83/349 µs | 101 / 247 µs | 84 / 135 µs | recorded only |
| 10 drones per frame total mean / 99th percentile | 453/640, 459/618, 445/675 µs | 477 / 751 µs | 442 / 689 µs | ≤ 2000 µs |
| Result | 6 PASS | 6 PASS | 6 PASS | |

| Assignment 6 particles (headless CPU) | Assignment 6 | Final build run 1 | Final build run 2 |
|---|---|---|---|
| Base above the empty scene | +0.307 ms | +0.452 ms (noise 0.016) | +0.374 ms (noise 0.035) |
| Effect A | +0.006 ms, within noise | −0.001 ms, within noise | −0.016 ms, within noise |
| Effect B | +0.025 ms, within noise | +0.008 ms, within noise | −0.016 ms, within noise |

- In these two runs the drone numbers **came back to the Assignment 9 level** (about 44–48 µs per drone), and the 99th percentile still has about 1250 µs of margin to the budget. Between the runs in 3.1 and these two, the drone code was not touched (only the main-character animation, the map collision and the start screen changed), so the 1.4–1.8 times slowdown in 3.1 **looks more like the state of the machine at the time**, not the drone code getting more expensive. Still a guess: what the machine was doing at the time was not checked.
- The CPU share of both effects is within the noise, and also within the brief's predicted 0.05 ms.

### 3.3 Two runs before re-packing (2026-12-21 morning, `after-pack/`)

After adding the parts crate, setting materials to 0, making both hands not swing while holding the tablet, and switching to the `xz_anim13` walk and run, the whole suite was run twice more:

| | Run 1 | Run 2 | Budget |
|---|---|---|---|
| Per drone per frame mean | 50.3 µs | 44.9 µs | ≤ 200 µs |
| Per drone 99th percentile / max | 109 / 158 µs | 96 / 322 µs | recorded only |
| 10 drones per frame total mean / 99th percentile | 503 / 814 µs | 449 / 719 µs | ≤ 2000 µs |
| Result | 6 PASS | 6 PASS | |
| Particles: base above the empty scene | +0.403 ms (noise 0.066) | +0.405 ms (noise 0.073) | |
| Particles: effect A / effect B | −0.003 / +0.011 ms, within noise | −0.042 / −0.036 ms, within noise | brief prediction within 0.05 ms |

- The numbers are close to the two runs in 3.2, still at the Assignment 9 level; run 2 had one frame with a single-drone maximum of 322 µs, recorded only, not asserted.
- None of these changes touched the drone's code, so the drone numbers should not have changed in the first place.

## 4. GPU part (Assignment 6's `gpu_price.gd`)

The Assignment 6 effect budget is **GPU time** (effect B ≤ 0.3 ms, effect A ≤ 0.2 ms), measured then in a real window with `godot/debug/gpu_price.gd` (vsync off, per state 120 warm-up frames and 300 measured frames, reading `RenderingServer.viewport_get_measured_render_time_gpu`):

| State (lights on) | Assignment 6 run 1 | Assignment 6 run 2 | This time |
|---|---|---|---|
| Effect B shown (1300 particles) | 0.540 ms | 0.542 ms | 0.737 / 0.732 ms |
| Effect B hidden | 0.522 ms | 0.525 ms | 0.727 / 0.708 ms |
| Effect B shown + effect A always playing | 0.542 ms | 0.542 ms | 0.755 / 0.740 ms |
| Extra for effect B | about 0.017–0.018 ms | | +0.010 / +0.023 ms |
| Extra for effect A | about 0.000–0.001 ms | | +0.018 / +0.008 ms |

**Re-measured this time (2026-12-21, I asked Claude to measure it).** The Assignment 6 `gpu_price.gd` from the course repo was copied into the session's temporary folder with only two changes: the scene path changed to `res://maps/test_all/base.tscn`, and an FPS figure recorded for each state (how long the 300 measured frames took), plus a screenshot saved at the end. It was not put into the working project. Run twice in a real window, 2048 × 1152, NVIDIA GeForce RTX 5070 Ti Laptop GPU, D3D12 Forward+; both runs exit code 0, 0 errors. Logs, script and screenshot are in `after-pack/gpu/`; the screenshot is a view from behind the main character with the lights on, showing furniture, boxes and materials. Temporary APPDATA; the real save was not touched.

- Effect B adds +0.010 / +0.023 ms, effect A adds +0.018 / +0.008 ms: both well within the Assignment 6 budget (B ≤ 0.3 ms, A ≤ 0.2 ms).
- The whole-frame GPU time is about 0.2 ms more than in Assignment 6 (0.54 → 0.73 ms): the Assignment 6 base did not yet have the current main-character model, furniture, boxes and materials on the floor. This part was not broken down.
- The effect A and B differences can differ by a factor of two between the two runs, which shows that the 0.01–0.02 ms scale is already close to the measurement noise.

FPS (Assignment 6: 144 with vsync on, about 1350 with it turned off with V): this time with vsync off, effect B shown 1010 / 1046, hidden 1001 / 1055, with effect A added 960 / 956. Lower than Assignment 6, for the same reason as above (more things in the scene), and not measured at the same window size either (the Assignment 6 window size was not recorded).

## 5. Summary

| Item | Assignment 6 / Assignment 9 | This time | Within budget or noise? |
|---|---|---|---|
| Effect A CPU share (headless) | +0.006 ms | +0.042 / +0.010 ms | Within noise, and within the 0.05 ms prediction |
| Effect B CPU share (headless) | +0.025 ms | +0.018 / −0.025 ms | Within noise, and within the 0.05 ms prediction |
| Base scene, whole frame (headless) | 0.311 ms | 0.576 / 0.574 ms (before the fix 25.6 / 26.2 ms) | The 26 ms before the fix was an error reported every frame in headless mode, now fixed (2.3); the 0.26 ms increase was not broken down |
| Effect A / B GPU time | +0.001 / +0.018 ms | A +0.018 / +0.008 ms, B +0.010 / +0.023 ms | Within budget (A ≤ 0.2, B ≤ 0.3 ms); close to noise |
| Drone per frame mean, per drone | 45.3 / 45.9 / 44.5 µs | Final build 47.7 / 44.2 µs (the runs in between 62.9–87.9 µs, see 3.1) | Within the 200 µs budget; the final build is about the same as Assignment 9 |
| 10 drones per frame total mean / 99th percentile | about 450 / 620–675 µs | 7 runs: mean 629–879 µs; 99th percentile 1033–1547 µs, one run 2111 µs | All means within budget; the 99th percentile went over 2000 µs in 1 of 7 runs (3.1) |
