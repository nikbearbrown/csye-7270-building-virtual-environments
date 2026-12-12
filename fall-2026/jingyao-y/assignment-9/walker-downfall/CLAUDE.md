# CLAUDE.md — downfall-godot (Assignment 9: teach the game's enemy AI)

## Project context

- Engine: Godot 4.7.2-stable official (`logs/a9_import.log:1`: `v4.7.2.stable.official.ed1daf0bf`);
  the wrapper runs `Godot_v4.7.2-stable_win64_console.exe` five folders up (`scripts/run-test.sh:15`).
  `project.godot:16` records only "4.7". The repo root is the game project (`run-test.sh:16`).
- Renderer: Forward+, D3D12 (`CHANGE-BRIEF.md:15`, `README.md:4-5`). `project.godot:27` sets only
  `rendering_device/driver.windows="d3d12"`; no `rendering_method`, no physics tick rate (60, `CHANGE-BRIEF.md:17`).
- State machine: `entities/enemy.gd` (`class_name Enemy extends Node3D`, `:1-2`, no collider,
  `game/game_manager.gd:5358-5360`). `enum Behavior { NORMAL, GUARD, PATROL }`, `enum State { IDLE,
  CHASING, RETURNING }` (`:49-50`); per-tick decision `_tick_physics` (`:552-630`), called from
  `_physics_process` with a per-tick sight cache (`:530-550`). RETURNING heal/arrive/IDLE/0.6 s rearm `:594-606`.
- Perception: `_can_perceive` (`:651-656`), `in_view_cone` (`:508-516`; 16 m, ±30°, `:482-483`),
  `cone_alert` (12 m one hop, `:484`, `:520-528`), `_sight` → `GameManager.line_of_sight`, a
  `PhysicsRayQueryParameters3D` ray on mask 1, both ends raised to ground+0.7 (`game_manager.gd:6240-6246`).
  `perception_radius` 10 / 14 / 17 by type (`enemy.gd:55,227`); `leash_radius` 22 (`:56`).
- Aggro: constants `:62-72`; `begin_chase` (`:662-681`), `leash_centre`/`leash_ring` (`:684-688`),
  `_tick_aggro` (`:692-702`), `_holds` (`:704-707`), `hit_aggro` (`:711-714`), `feed_aggro` (`:717-720`).
- Leash and reset: `_reset` (`:723-726`), `begin_return` (`:728-735`); patrols and wanderers have
  `leash_radius = 1.0e6` (`configure_patrol` `:737-742`, `configure_wander` `:746-749`).
- Guard post: `entities/guard_post.gd` (`class_name GuardPost extends Node3D`): radii 7 / 12 / 14
  (`:18-20`), `_physics_process` (`:32-48`), `alert_from_hit` (`:54-56`), `release` (`:59-62`),
  `_activate` (`:65-68`); `Enemy.configure_guard` (`enemy.gd:845-851`).
- Movement: `NavigationAgent3D` built in `_build_navigation` (`enemy.gd:414-420`, from `setup` `:249`);
  `_move_toward_target` (`:853-867`), re-path every 0.3 s or 1.5 m (`:14-15`). Navmesh: a
  `NavigationRegion3D` (`world/continuous_world_map.gd:323`) baked in `_build_navigation_mesh` (`:2836-2847`);
  `navigation_map_rid`/`is_navigation_ready` (`:2823-2829`); spawns wait in `_await_navigation_sync`
  (`game_manager.gd:6206-6224`).
- Spawning (`game/game_manager.gd`): `_spawn_enemy` (`:5355-5383`, leaves `Behavior.NORMAL`);
  `_spawn_guard_post` (`:5400`), called from `_spawn_pois` (`:4279`, `:4308`), `:4259`, `:5127`, `:5201`;
  `POI_GUARDS` 2–6 (`:4560-4561`); `_spawn_wanderers` (`:4575-4599`, `WANDER_GROUPS` 5–8 `:4535`);
  threat patrols `_spawn_patrol`/`_spawn_squad` (`:4487-4529`).
- Tests today: `tests/test_guards.gd` (squad trigger, hysteresis band, aggro drain, squad return,
  no re-trigger while returning, NORMAL enemy leash/heal/home, LOS through terrain; 71/71 at 60,
  `logs/test_guards_60fps.log:74`); `tests/test_view_cone.gd` (cone, alarm hop, post wake);
  `tests/test_threat.gd:124`, `tests/test_new_enemies.gd`, `tests/test_siracusa_enemies.gd`,
  `tests/test_enemy_attacks.gd` touch state. `tests/ai_driver.gd` is a *player* bot (`:1-16`), tested by
  `tests/test_ai_driver.gd`; it is not enemy AI.
- Commands (Git Bash, repo root; `run-test.sh <file>.gd <fps|realtime> [timeout_s]`, `:2`; runs
  `--headless --fixed-fps N --path $GODOT_PROJECT --script res://tests/<file>`, `:18-25`; fails on
  non-zero exit or `SHADER ERROR`/`SCRIPT ERROR`/`Failed loading resource`, `:26-28`):
  - Game (present): `./scripts/run-test.sh test_guards.gd 60`, `./scripts/run-test.sh test_view_cone.gd 60`
    (`run-test.sh:5`); log `logs/<test>_60fps.log` (`:24`).
  - Baseline (present, game only: lists the root `tests/test_*.gd`): `./scripts/run-baseline.sh <label> [jobs]`
    (`run-baseline.sh:2,19`); slow suites 1200 s (`:10,13`).
  - Starter (PLANNED, `teach/starter/` absent): `GODOT_PROJECT=teach/starter ./scripts/run-test.sh <check>.gd 60`;
    log `logs/starter_<check>_60fps.log` (`run-test.sh:11,23-24`).
  - Solution (PLANNED, `teach/solution/` absent): `GODOT_PROJECT=teach/solution ./scripts/run-test.sh <check>.gd 60`
    (example name `ex1_activation.gd`, `run-test.sh:6`); log `logs/solution_<check>_60fps.log`.
  - Exercise 3 (PLANNED): one run at 60, like the others. The check itself runs its scenario at
    `Engine.physics_ticks_per_second` 30, 60 and 120, because `--fixed-fps` pins the frame rate, not
    the physics step (brief r1 (1); `logs/a9_probe_headless_30fps.log`: 59 ticks in 30 frames, delta 1/60).
  - Probe (present): `./scripts/run-test.sh a9_probe_headless.gd 60` (`tests/a9_probe_headless.gd`).
  - Checks resolve to `<project>/tests/<check>.gd` (`res://tests/$1`, `run-test.sh:25`). Planned
    game suites `tests/test_a9_*.gd` (`CHANGE-BRIEF.md:461`) run like test_guards at 60.

## Current change

@CHANGE-BRIEF.md

## Ownership

- Shaders: existing files in `shaders/` stay unchanged (the A5/A6 rule). A9 adds and edits nothing there.
- Agents do not edit `scripts/run-test.sh`. A6 effect settings stay in `effects/` scene files.
- A7 clips stay resources in `animations/` (`npc_idle.tscn`, `lappland_wave_rig.tscn`), never built in code.
- The tutorial's prose (`teach/TUTORIAL.md`) and the learning objectives (`CHANGE-BRIEF.md`
  "Learning objectives", and "The learner" and "Exercise plan" marked [USER], `:58-109`, `:191-417`)
  are the user's; agents do not edit them.

## One authority

Exactly one node writes each piece of state. Never add a second writer.
- `Enemy.state`, `aggro`, `home_position`, `_rearm_timer`: written only by `Enemy` (`enemy.gd:581-735`)
  and `GuardPost` (through `begin_chase`/`begin_return`, `guard_post.gd:45,62,68`). `GuardPost.active`:
  `GuardPost` only. Tests set these only between ticks and say so (`CHANGE-BRIEF.md:167-172`).
- The AI debug visualization reads enemy and guard-post state and never writes it: no decision
  calls, no re-path; off by default and in every timed run (`CHANGE-BRIEF.md:137-151`).
- A7 still applies: `NpcIdle.frame` is its own `AnimationPlayer`'s (callers only `seek`,
  `world/continuous_world_map.gd:2743`); the wave rig's parts are its `AnimationPlayer`'s, driven only
  by `Player`'s wave state machine (`entities/player.gd:304,314,333-334`), which alone writes
  `wave_state`/`wave_frame`; `GmCamera` writes `scale.y`/`offset.y` unkeyed (`game/gm_camera.gd:77-85`).

## Godot 4 names

- Navigation (all used here): `NavigationAgent3D` (`radius`, `height`, `path_desired_distance`,
  `target_desired_distance`, `target_position`, `get_next_path_position()`, `is_navigation_finished()`;
  `enemy.gd:415-419,856-861`); `NavigationRegion3D` (`navigation_mesh`, `bake_navigation_mesh(false)`,
  `get_navigation_map()`); `NavigationMesh` (`agent_*`, `cell_size`, `PARSED_GEOMETRY_STATIC_COLLIDERS`,
  `continuous_world_map.gd:2826-2847`); `NavigationServer3D.map_get_path`/`map_get_closest_point`/
  `map_force_update` (`game_manager.gd:4590,5409,6215`).
- Physics/input: `PhysicsRayQueryParameters3D.create`, `direct_space_state.intersect_ray`
  (`game_manager.gd:6243-6246`); `Input.parse_input_event` (`tests/test_a7_pins.gd:59`).
- Never Godot 3: `Navigation`, `NavigationMeshInstance`, `get_simple_path`, `ImmediateGeometry`, `Spatial`.
- Not used in the game yet, confirmed in 4.7.2 by `tests/a9_probe_headless.gd` (11/11,
  `logs/a9_probe_headless_60fps.log`): `NavigationAgent3D.get_current_navigation_path()` and
  `get_current_navigation_path_index()`, `AStarGrid2D` (`get_id_path`, `set_point_solid`),
  `ImmediateMesh` (`surface_begin`). Unsure of another name? Say so; do not guess.

## Out of scope

- Every decision value (radii, rates, timers, multipliers) and every enemy attack; enemy logic at
  all unless a test exposes a bug, and then only as a dated brief revision in its own commit.
- Player movement, collision, input and existing input actions (only `debug_ai` may be added);
  the A7 wave state machine and animations; A5 shaders; A6 effects; `project.godot` beyond that action.
- Earlier tests and their expected values; `scripts/run-test.sh`. The debug view changes no
  decision and, off, draws exactly what the game draws today.

## Unconfirmed

- AGENTS.md does not exist; `teach/` does not exist; check file names are not fixed by the brief.
- Renderer: no engine log in this repo shows Forward+/D3D12 (the A7 log is not here); `README.md` is still A7's.
- `shaders/particles_generated.gdshader` (A6) is not in `shaders/` here. `CHANGE-BRIEF.md` line refs may drift.

## Resolved in review (agent, accepted by the user)

- `test_guards.gd:43-44` and `test_view_cone.gd:49` run at `Engine.time_scale = 3` (guards also at 180
  physics ticks/s), so they are not 60 Hz tick-exact; `test_guards.gd:175` calls `begin_chase()`
  directly (brief F1). New A9 tests pin 60 ticks/s and time_scale 1, and call no decision function.
- Exercise 3's rates, R1's type-dependent radius (10 / 14 / 17 m, `enemy.gd:227`) and S1 being a NORMAL
  enemy, not a PATROL wanderer (`enemy.gd:677,746-749`): brief r1.
