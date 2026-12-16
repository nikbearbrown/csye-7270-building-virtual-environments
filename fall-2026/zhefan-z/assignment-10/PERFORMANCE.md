# PERFORMANCE — Assignment 10: the frame budget of the finished game

Measured 2026-12-12 by Claude Code (agent) on Zhefan's laptop: AMD Ryzen 9 8945HX (as the cost scripts print it),
NVIDIA GeForce RTX 5060 Laptop GPU (as Godot prints it), Windows 11 (Godot reports it as Windows 10.0.26300), Godot
4.7.2-stable (official build `ed1daf0bf`), Forward+ (Vulkan 1.4.351). Game source: `8a47dbc89` (the export preset
commit; the game's code last changed in `6a37a5646`, revision 6). Every run below set `APPDATA=E:/7270/scratch-appdata`.
Logs: `logs/a10-run6/cost/`.

Nothing here was measured in the exported `walker-magic.exe`, and nothing at 1080p: the GDD's target (60 fps at 1080p,
section 14) is **not measured**. All numbers are from scripted runs of the project, as below.

## 1. Frame time, with and without the 3D cave backdrop (GPU and CPU)

**Method.** `walker-magic-zhefan/tests/capture_backdrop.gd --mode=time` in a window (not headless), 640 × 360, vsync
off, no frame cap. The player runs left and right for 6 s after a 1 s warm-up; every frame's wall time and the root
viewport's measured render CPU and GPU time are recorded. One run per row.
Command (from `assignment-10/`):
`APPDATA=E:/7270/scratch-appdata <godot> --path walker-magic-zhefan --quit-after 200000 --script res://tests/capture_backdrop.gd -- --mode=time --scene=<boss|level1|title> [--no-backdrop]`.

| Scene | Run (game state) | Frame mean ms | Frame p95 | Render CPU mean ms | Render GPU mean ms | Source |
|---|---|---|---|---|---|---|
| Boss room | run 4, backdrop on (`99576a30e`), two runs | 0.687 / 0.679 | — (median 0.552 / 0.545) | 0.161 / 0.159 | 0.235 / 0.235 | `logs/a10-run4/window/frame_time.log`; HANDOFF run 4 |
| Boss room | run 4, backdrop off, two runs | 0.383 / 0.386 | — (median 0.312 / 0.316) | 0.037 / 0.039 | 0.012 / 0.012 | same |
| Boss room | run 5, before the run-5 look (`a97dc9b69`) | 0.701 | 1.36 | 0.16 | 0.236 | HANDOFF run 5 only (no log file kept) |
| Boss room | run 5, after the look | 0.69 | 0.904 | 0.20 | 0.355 | HANDOFF run 5 only |
| Boss room | run 5, no backdrop | 0.351 | 0.499 | 0.046 | 0.013 | HANDOFF run 5 only |
| Level 1 | run 5, before (the A7 2D look) | 0.40 | 0.892 | 0.059 | 0.025 | HANDOFF run 5 only |
| Level 1 | run 5, after | 0.669 | 0.853 | 0.228 | 0.362 | HANDOFF run 5 only |
| Level 1 | run 5, no backdrop | 0.299 | 0.452 | 0.061 | 0.029 | HANDOFF run 5 only |
| Title | run 5, before | 0.345 | 0.72 | 0.037 | 0.009 | HANDOFF run 5 only |
| Title | run 5, after | 0.643 | 0.778 | 0.206 | 0.347 | HANDOFF run 5 only |
| Title | run 5, no backdrop | 0.279 | 0.419 | 0.044 | 0.012 | HANDOFF run 5 only |
| **Boss room** | **run 6, final, backdrop on** | **0.692** | **0.918** | **0.201** | **0.349** | `logs/a10-run6/cost/frame_time.log` |
| Boss room | run 6, final, no backdrop | 0.345 | 0.501 | 0.045 | 0.014 | same |
| **Level 1** | **run 6, final, backdrop on** | **0.674** | **0.865** | **0.229** | **0.361** | same |
| Level 1 | run 6, final, no backdrop | 0.306 | 0.469 | 0.063 | 0.029 | same |
| **Title** | **run 6, final, backdrop on** | **0.648** | **0.794** | **0.207** | **0.350** | same |
| Title | run 6, final, no backdrop | 0.282 | 0.422 | 0.045 | 0.015 | same |

**Reading.** In the final game the backdrop costs about 0.33–0.35 ms of GPU time and 0.15–0.17 ms of render CPU time per
frame at 640 × 360; every mean frame is under 0.7 ms and every p99 under 1.2 ms (`frame_time.log`), far inside a
16.7 ms frame at 60 fps. Run 6's numbers match run 5's "after" rows within a few hundredths of a millisecond; revision
6 (the dash, the bars, the feedback text, the tips card) did not move them measurably. One run per row: the spread
between runs is known only for run 4 (two runs each, about 0.01 ms apart).

## 2. The Assignment 6 effects' CPU price (headless)

**Method.** `walker-magic-zhefan/tests/cost_effects.gd`, unchanged from Assignment 6 except that it now runs in this
project: `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh cost_effects.gd 60 300`. Headless, `--fixed-fps 60`, 3
rounds × 1200 timed frames per case after a 180-frame warm-up, wall time between frames. The game scene is
`res://game/main.tscn` (level 1), which now has the 3D backdrop and the run-5 look. Log:
`logs/a10-run6/cost/cost_effects_60fps.log` ("load as claimed").

| Case | A6 (`f7787c4`, 2026-11-06), mean µs/frame | A10 final, mean µs/frame (σ) |
|---|---|---|
| control: empty scene | 3.82 | 3.87 (2.67) |
| game scene, effects off | 240.83 | 283.35 (45.01) |
| Effect A, 6 impacts alive | 253.58 | 317.47 (61.61) |
| Effect B heaviest | 296.42 | 330.69 (59.17) |
| **Effect A's own price** (minus its dry driver) | **+8.2** | **+29.13** (2 SE 2.58) |
| **Effect B's own price** (minus its dry driver) | **+25.1** | **+19.69** (2 SE 2.59) |

A6 source: the A6 TEST-REPORT, "Price" (`git show zhefan-z/assignment-6:fall-2026/zhefan-z/assignment-6/TEST-REPORT.md`).
The scene with effects off costs about 42 µs more per frame than in A6 (the A10 level 1 carries the backdrop and the
run-5 look). Effect A's own price rose from 8.2 to 29.1 µs; why was not investigated (one candidate, not checked: the
run-5 look adds sparks and a light at fireball impacts, `effects/look_fx.gd`). Both remain small against a 16.7 ms
frame. Headless runs no GPU particle process, so these are CPU figures only; A6's GPU-side figures (Visual Profiler)
were not re-measured.

## 3. The great wolf's behaviour tree (Assignment 9 budget: 50 µs of CPU per agent per frame)

**Method.** `walker-magic-zhefan/tests/cost_boss.gd`, unchanged since `91e99346`:
`for n in 1 2 3; do COST_RUN=$n ./scripts/run-test.sh cost_boss.gd 60 300; done` (logs copied to
`logs/a10-run6/cost/cost_boss_60fps_run{1,2,3}.log`). Headless, `--fixed-fps 60`, 60 warm-up and 300 timed frames per
case, three fresh processes with the case order rotated. 4 great wolves see the player; each tree ticked 300 times;
debug view off; load "as claimed" in every run.

| Run | Empty scene | Room without wolves | Room with 4 wolves | Per agent vs room without wolves (2 SE) | Per agent vs empty scene |
|---|---|---|---|---|---|
| A9 `fb91e367` | 3.81–4.49 | 201.69–207.95 | 326.85–331.45 | 30.10–32.44 | 80.71–81.91 |
| A9 final `4f69a95f` (re-measured 2026-12-12) | 3.69–5.07 | 203.43–221.47 | 346.29–361.97 | 31.21–37.38 | 85.48–89.23 |
| **A10 final, run 1** | 3.68 | 257.83 | 415.84 | **39.50** (2.26) | 103.04 |
| **A10 final, run 2** | 3.93 | 256.96 | 414.72 | **39.44** (2.06) | 102.70 |
| **A10 final, run 3** | 3.94 | 267.09 | 419.82 | **38.18** (2.27) | 103.97 |

A9 sources: `TEST-REPORT.md` of A9 (copied into this folder at `00e171313`), its "Price" and "Price, re-measured"
sections. **Verdict: within the 50 µs budget per agent per frame in all three runs**, judged against the room without
wolves as Zhefan chose in A9; the empty-scene comparison (about 103 µs) charges the room to the wolves and is an upper
bound, over 50 as before.

Per agent the price rose from 31–37 to 38–40 µs, and the room without wolves from about 204–221 to 257–267 µs. The A10
great wolf has the run-cycle rig (five more nodes, Rig, two pivots and two parts, and more clip tracks per wolf, `72d0cfe97`) and the room carries the
backdrop's 2D side, the look and the revision-6 nodes; which of these accounts for the rise was not measured. The
states seen were `LUNGE, TELEGRAPH, RECOVER, IDLE, PATROL` in all three runs: no CHASE, which the A9 re-measure saw.
The cause was not investigated (a candidate, not checked: since revision 3 the rock stops the wolves' bodies). The
script casts no fireball, so no STAGGER or gold wind-up was measured, as in A9.

## 4. What is not measured

- The exported game (`build/windows/walker-magic.exe`): only launched once for 300 frames, not timed.
- 1080p, or the window size the exported game opens at (1280 × 720, stretched from 640 × 360).
- GPU particle cost (A6's Visual Profiler method) on the final game.
- Variance between processes for the frame-time rows (one run each in runs 5 and 6).
