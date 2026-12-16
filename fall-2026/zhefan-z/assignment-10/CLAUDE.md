# CLAUDE.md — walker-magic-zhefan, Assignment 10

Treat `fall-2026/zhefan-z/assignment-10/` as the repository root; do not read or change anything outside it.
Paths below are relative to that folder. `res://` = `walker-magic-zhefan/`. No `AGENTS.md`; `README.md` is the reviewer's entry.

## Project context

**Engine.** Godot 4.7.2-stable (official build `ed1daf0bf`): `logs/baseline-before/test_wolf_60fps.log:1`, binary path in
`scripts/run-test.sh:6`. Feature `"4.7"` (`walker-magic-zhefan/project.godot:15`); no physics rate set, so 60 ticks/s.
**Renderer.** Not set in `project.godot` `[rendering]`, so the default, Forward+ (`CHANGE-BRIEF.md:5`). 2D, 640×360
viewport, window 1280×720, stretch `viewport`, integer scale (`project.godot:23–29`).

**Clip 1, mage run cycle** — the cycle. Route: `Sprite2D` + AnimationPlayer frame track (`features/player/player.tscn`).
Sheet `assets/sprites/mage/mage_run_cycle_sheet.png`, 248×69, cell 62×69, `hframes = 4`, order contact, down, passing, up
(CHANGE-BRIEF revision "run cycle replaced after play"). Clip `run`: keys 0, 0.1, 0.2, 0.3 s, length 0.4, 10 fps,
`step` 0.1, `LOOP_LINEAR`, discrete. Nine state clips (`idle, run, rise, fall, cast, hurt, fail, fail_pit, win`) in the
same player. Driven by `features/player/player.gd`: `_update_state()` → `_set_state()`, which calls `play()` and sets
`flip_h`; `TEXTURES` is a read-only table of what each clip shows, read by `tests/test_player.gd`, `test_flow.gd:89`
and `test_wolf.gd:111, 145`.

**Clip 2, wolf lunge** — the committing action. Route: cutout rig keyed as resource text in `features/wolf/wolf.tscn`:
`Facing → Rig → RearPivot (−11, −22) / FrontPivot (15, −22)`, parts are `region_rect`s (0, 0, 40, 40) and (36, 0, 44, 40)
of `assets/sprites/wolf/wolf_lunge.png`. Clip `lunge`: 89/60 s, `LOOP_NONE`, `step` 1/60, keys at frames
0, 25, 31, 37, 53, 65, 89; clips `patrol` and `dead` switch which node shows. Driven by `features/wolf/wolf.gd`: GROWL
entry plays `lunge` from 0; a non-lethal GROWL hit enters RECOVER and seeks frame 52, so the hit tick shows 53.
Measured phases 31 / 22 / 36 ticks (`logs/pin/take_lunge.json`); the timer subtracts 1/60 per tick (`wolf.gd:71`).

**Torch flicker** (`effects/cave_lights.tscn`): continuous `energy` and `texture_scale` tracks, 2.4 s, `LOOP_LINEAR`.
Visual only too: `effects/embers.tscn`, `features/wolf/lunge_afterimage.gd`. Both clip players run on the physics
callback with `process_physics_priority = -1`, before their owner's script (`player.tscn`, `wolf.tscn`).
**Scenes.** `res://game/main.tscn` is the main scene (`project.godot:14`): `Level/Wolf`, `Player`, the following camera
(`game/main.gd`), the cave lights and embers; pause and restart in `game/session_input.gd`.

**Checks.** Every check runs through `scripts/run-test.sh <test-file.gd> <fps|realtime> [timeout-seconds]` from this
folder in Git Bash, for all three projects. The project is `GODOT_PROJECT` (default `walker-magic-zhefan`,
`scripts/run-test.sh:7`) and the test is `res://tests/<file>` inside it (`:15`). A number runs headless with
`--fixed-fps`; `realtime` passes none; timeout 120 s by default. The log is
`logs/<project basename>_<test>_<rate>.log` (`:14`): `walker-magic-zhefan_…`, `solution_…`, `starter_…`. It fails on a
non-zero exit or any `SHADER ERROR`, `SCRIPT ERROR`, `Failed loading resource`, `Failed to load resource` or
`Parse Error` line (`:17`). A fresh copy has no `.godot` cache: import it once first
(`<godot> --headless --path <project> --import`), or every texture fails to load.

The game (`walker-magic-zhefan/tests/`):

```bash
./scripts/run-test.sh test_pin_behaviour.gd 60   # also 30 and 144; PIN_MODE=record re-records
./scripts/run-test.sh test_anim_edges.gd 60 300  # also 30, 144; test_afterimage, test_state_transitions the same (120 s)
./scripts/run-test.sh test_clip_run.gd 60        # same for test_clip_lunge, test_clip_flicker, test_anim_structure
./scripts/run-test.sh test_wolf.gd 60            # and the other 60-only baseline suites below
./scripts/run-test.sh test_hurt_tint.gd 30       # also 60 and 144; same for test_fireball_impact, test_fireball_trail
```

The solution and the starter (`teach/solution/tests/`, `teach/starter/tests/`; identical check files, one per exercise:
`ex1_sequence.gd`, `ex2_selector.gd`, `ex3_condition.gd`, `CHANGE-BRIEF.md:34–36, 73–77`;
`teach/solution/tests/ex1_sequence.gd`, `teach/solution/tests/ex2_selector.gd`, `teach/solution/tests/ex3_condition.gd`
and the same three under `teach/starter/tests/`):

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_sequence.gd 60   # must pass; same for ex2_selector, ex3_condition
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_sequence.gd 60    # must fail on an assertion, never a SCRIPT ERROR
```

Baseline (`logs/baseline-before/`, `2276069`), 13 suites, 0 failures: a3_assets 22, audio 13, cast 11, flow 14, player 11,
sound_triggers 11, wolf 13, materials 32, fireball configs 54 and 32 at 60; hurt_tint 17, fireball_impact 14,
fireball_trail 20 at 30, 60, 144. Shared clip checks: `tests/anim_checks.gd`.
A9 baseline (`2d2c742` plus the A9 wrapper, `logs/walker-magic-zhefan_test_*.log`), 21 suites, 35 runs, 0 failures, 0
wrapper error lines: the 13 above at the same counts, plus pin_behaviour 16, anim_edges 25, afterimage 6,
state_transitions 17 at 30, 60, 144; clip_run 17, clip_lunge 18, clip_flicker 12, anim_structure 11 at 60.

## Headless facts

Confirmed on this machine (Godot 4.7.2) unless marked.

- Earlier: `get_shader_uniform_list()` needs the main loop; a shader-only rename raises no error (A5, `2b68e0a`);
  `--fixed-fps` is not in the command-line args; headless runs no GPU particle process (A6).
- A headless run advances clips and reads their structure. It draws nothing, so whether the motion reads is not
  observable here.
- Key times are 32-bit floats; compare them with a tolerance.
- `value_track_get_update_mode` applies only to value tracks.
- Frame strips come from a windowed Movie Maker run, which I start.

## Current change
@CHANGE-BRIEF.md

## Handoff
`HANDOFF.md` (this folder) carries one run's facts to the next. Each run adds one dated section at the end; earlier
sections are never rewritten.
- **Every run starts** by reading the latest section of `HANDOFF.md`, then `git status`, then rerunning every test
  command it lists, exactly as written; it reports any count that differs before changing anything.
- **Every run ends** by writing its section: files changed (paths); the exact test commands and their real results
  (the summary line and exit code, from the log, not from memory); what the next task may rely on; what is unverified
  (not run, run but not by a human, or inferred from reading code). Nothing goes in it that was not run or read.

## A10 test contract (`CHANGE-BRIEF.md` section 2)
New A10 tests read only: the great wolf's read-only state and its HP; the positions of the wolf and the player; the
player's HP; the HUD's visible text (`ui/hud.gd` `message_text()`, `sub_text()`); which scene is current; the focus
owner in a menu; the save file's contents at the path the test set.
- The player moves only through `Input.parse_input_event`; casts only through mouse events.
- Never call the tree's tick, a condition or action, the save code's internal functions, or a menu button's `pressed`
  handler. Menus are driven by key events: `ui_up`, `ui_down`, `ui_accept`, `ui_cancel`, Esc.
- Frame-counted tests run at a pinned rate: 60; the boss rules also at 30 and 144. Audio tests keep their modes.
- The A9 boss tests read more than this (the blackboard, `armoured`, the clip) and set fixtures (`wolf.hp`); they
  are existing tests and are not edited (Out of scope).

## Save tests
- A test that saves sets the save path itself, to a file in a scratch folder; never `user://best_time.json`.
- A test-mode session saves nothing unless the test set a path.
- Backstop on Windows: every run sets `APPDATA=E:/7270/scratch-appdata` (outside the repository), so `user://`
  resolves there, e.g. `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_rules.gd 60` (checked on this
  machine on 2026-12-12: see `HANDOFF.md`). Without it, Godot's own file logger still writes
  `user://logs/godot*.log` into the real folder on every headless run, so "the real folder is unchanged" holds only
  with the backstop on or with `logs/` excluded.
- The real save folder, `%APPDATA%\Godot\app_userdata\walker-magic\`, is never written, moved or deleted by an agent.

## Ownership

- The tutorial's prose (`teach/TUTORIAL.md`) and the learning objectives (`CHANGE-BRIEF.md:30–37`) are the human's;
  agents do not edit them.
- Files in `walker-magic-zhefan/shaders/` are hand-written by the human and never edited by an agent: an agent may
  read them and suggest changes, but never creates, edits, moves, deletes or commits them.
- Clips live as resources in the scene that owns them (`features/player/player.tscn`, `features/wolf/wolf.tscn`,
  `effects/cave_lights.tscn`) and are never built in code at runtime. A tool script may bake a `.tres` once.

## One authority

Exactly one node writes to each animated node. Never add a second writer to a node that already has one.
- Mage `Sprite2D` `texture`, `hframes`, `frame`: the player's AnimationPlayer. `player.gd` only calls `play()` and sets
  `flip_h` and `visible` (blink); its `material` uniform `intensity` belongs to the HurtTint driver.
- Wolf `Sprite2D` `texture` and `visible`, `Facing.visible`, `Rig` position and scale, both pivots' rotation: the wolf's
  AnimationPlayer. `wolf.gd` only calls `play()` and `seek()` and sets `Facing.scale.x` and `sprite.flip_h` (`wolf.gd:137`; no clip keys `flip_h`); its flash
  uniform is `_flash()`'s.
- Torch `energy` and `texture_scale`: the CaveLights AnimationPlayer. Lunge ghosts: `lunge_afterimage.gd`, which reads
  the wolf and writes only its own ghost nodes. `tests/test_anim_structure.gd` and `test_clip_flicker.gd` check this.
## Godot 4 names

Use Godot 4.7 names, never Godot 3: `loop_mode` (`Animation.LOOP_NONE / LOOP_LINEAR`), not `loop`; `speed_scale`, not
`playback_speed`; `AnimatedSprite2D.sprite_frames` and `play()`, not `frames` and `playing`; `callback_mode_process`, not
`playback_process_mode`. Set `Animation.step` to one frame period at the brief's rate. If unsure a property exists, check
it headless with `ClassDB.class_get_property_list()` and report misses.
## Input

Tests use `Input.parse_input_event` (`tests/test_pin_behaviour.gd`); `Input.action_press` never reaches `_input`.
## Two clocks

The mage and wolf players use `ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS`, the tick gameplay reads (`player.gd`
`_physics_process`, the wolf's `_timer` at `wolf.gd:71`); the lunge clip never moves between ticks (measured). The torch player (`Flicker`,
`effects/cave_lights.tscn:92`) stays on the default process clock: nothing in gameplay reads it. Largest disagreement,
measured (`tests/probe_two_clocks.gd`, 30/60/144): the overlap check in `wolf.gd`'s LUNGE branch first runs the tick
after LUNGE starts and last on the tick it switches to RECOVER: clip frames 32–53 against the active 31–52, so 1/60 s.
No gameplay fact keyed on a track, no method tracks, no AnimationTree, no AnimatedSprite2D. Process-clock code: camera,
hurt-tint driver, the wolf's flash and removal timers (`wolf.gd:170`: tick 79 at 60 fps, 80 at 30 and 144).

## Commits
Commit only what the human asks for. Every message says what was checked and who wrote the content, e.g. "(agent,
unedited)" or "(mine, committed by Claude Code at my request)". No `Co-Authored-By` trailer. Never push. Nothing under
`shaders/`. After every session, `git diff --stat walker-magic-zhefan/shaders/` must print nothing.

## Resuming
A session that stopped early may describe work it never did: do not continue it; run `git status` and the tests, then
start a new session stating what is done and what is not.

## Out of scope
Collision, movement, input, damage, every timing in `tuning.gd` and `wolf.gd`, the fireball and both A6 effects, the hurt
tint, the A3 prop room, `project.godot` (lifted for this assignment for the main scene, the input actions and the export,
with every suite rerun after each change) and the original sprite PNGs (`CHANGE-BRIEF.md:83`); also the raw files in `design/a7/`.
The only gameplay change is the growl interrupt, re-pinned after play (`ff71bbb`). Existing tests are not edited, weakened
or deleted (the 13 earlier suites in the baseline; A7 tests evolve with the brief). The capture overlays are debug-only and live in the capture harnesses under `tests/`.

## Unconfirmed
- Test headers still name the A5/A6 folders (`tests/test_fireball_impact.gd:5`). Sessions run in the desktop app, whose
  transcript has no result event: after a session, read the last assistant message, `git status` and `git diff` instead.
