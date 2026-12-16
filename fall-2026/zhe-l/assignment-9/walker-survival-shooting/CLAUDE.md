# CLAUDE.md — Assignment 9 (teach one game-AI technique: a state-machine brain for a patrol drone)

## Project context

### Engine and project
- **Godot version:** 4.7.2-stable: every log in `logs/` starts with `Godot Engine v4.7.2.stable.official.ed1daf0bf` (e.g. `logs/godot_test_drone_brain_60fps.log` line 1); the project declares `"4.7"` (`godot/project.godot` line 15); learners need Godot 4.7.2 (`teach/README.md` line 16).
- **Renderer:** Forward+ (`godot/project.godot` line 15, `"Forward Plus"`; `[rendering]` sets only the Windows driver `d3d12`, line 105). Physics engine: Jolt (line 101).
- **Physics tick:** 60 ticks/s, the default: `project.godot` has no `physics_ticks_per_second`; the logs print `physics 60 frames per second` (`logs/godot_cost_drone_brains_60fps_run1.log` line 3) and `physics 60 ticks/s` (`logs/godot_screen_glow_check_60fps.log` line 11). Drone timing counts physics frames via `Engine.physics_ticks_per_second` (`patrol_drone_brain.gd` lines 267–268, `patrol_drone.gd` lines 198–199).
- **Main scene** is still `base.tscn` (`project.godot` line 14); this change does not use it.

### The scene the drone works in
- `godot/maps/drone_test/drone_test_layout.tscn` (`CHANGE-BRIEF.md` line 11), root `DroneTestLayout` (line 620): `PatrolDrone` at (2, 2, 10.38) (lines 3291–3292), its `Brain` given `patrol_route = ../../PatrolRoute` and `ceiling_lights = ../../CeilingLights` (lines 3294–3296); `PatrolRoute` with `Point_1`..`Point_4`, all at y = 2 (lines 3276–3289); the real `Player` (`player.tscn`) at (5.08, -1.31, 66.34) (lines 3298–3299); `CeilingLights` (line 3049), `LightSwitch` (lines 3272–3274), 36 `OmniLight3D` `CeilingLight_NN` plus `PreviewLighting/PreviewLight`, all in group `ceiling_lights` (lines 3041, 3056–3266); `NoiseRings` (lines 3301–3303); `ambient_light_energy = 0.7` (line 617).
- All drone tests and checks load this map (`godot/tests/test_drone_brain.gd` line 22, `cost_drone_brains.gd` line 22, `teach/solution/tests/check_e1_suspicious_to_patrol.gd` line 18).

### Nodes that own the drone (`godot/characters/mechanical/patrol_drone/`)
- **Body:** root `PatrolDrone` (`CharacterBody3D`, `motion_mode = 1`; `patrol_drone.tscn` lines 36–38), `patrol_drone.gd` (`class_name PatrolDrone`, lines 4–5). It only carries out the intent: `apply_intent(intent, delta)` (lines 57–62) flies, turns at 90°/s, turns the gun (`Gun` / `GunPitch` / `Muzzle`, tscn lines 112–119) and fires in bursts; `shot_fired` (line 17) is for presentation. Lens = `Eye` (tscn line 109; `get_eye_transform()`, line 66).
- **Brain:** child `Brain` (`Node`, `process_physics_priority = 1`, `sight_data = patrol_drone_sight.tres`; tscn lines 121–124), `patrol_drone_brain.gd` (`class_name PatrolDroneBrain`). States `PATROL` / `SUSPICIOUS` / `DISCOVERED` (lines 15–19); state changes only in `_update_state()` through `_enter_patrol/_suspicious/_discovered()` (lines 128–167). Hearing: `hear_noise()` (lines 99–103), called by `Humanoid._make_noise()` through group `noise_listeners` (`humanoid.gd` lines 26, 144–145; footsteps `_count_footsteps()`, line 131). Lights are a query: `ceiling_lights.is_lights_on()` (brain lines 285–286; `ceiling_lights.gd` line 57).
- **Sight calculation:** `drone_sight.gd`, `class_name DroneSight` (`RefCounted`), one static central function `calculate()` (lines 43–57): distance → `_check_frames()` (61–71) → `_cast_rays()` (76–86) → `_decide_level()` (90–107). Data: `DroneSightData` (`drone_sight_data.gd`: frames lines 15 and 17, six cells 19–25, `get_distances()` 33) saved in `patrol_drone_sight.tres`. Targets: `Humanoid.sight_points` (`humanoid.gd` line 54) via `get_sight_points()` (line 257); table row from `get_movement()` (line 242).
- **Debug view:** `Visual/DebugView` (`Node3D` with `Rays` `MeshInstance3D` and `Overlay/Text` `Label`; tscn lines 91–107), `drone_debug_view.gd` (`class_name DroneDebugView`), reads the brain only (line 11). Other presentation under `Visual`: `StateMark` (tscn 77–83), `SightZones` (85–89), `GunVisual` with `MuzzleFlash`, `Tracer`, `Gunshot` (51–75).
- **Brain → body each physics frame:** `PatrolDroneBrain._physics_process()` clears `_intent` (a `DroneIntent`, `drone_intent.gd`), looks (`_look_for_player()` → `DroneSight.calculate()`), runs `_update_state()`, then the state's action, then calls `_body.apply_intent(_intent, delta)` (brain lines 76–91); `_body` = the parent (line 58). Priority 1 lets the player (default 0) move and make noise first in the same frame (brain line 65; the player's brain calls its body the same way, `player_controller.gd` lines 106–109).
- **Debug toggle:** input action `toggle_debug_view`, physical key F3 (`physical_keycode` 4194334, `device` 16; `godot/project.godot` lines 89–93), read in `DroneDebugView._unhandled_input()` (`drone_debug_view.gd` lines 16, 63–64); starts closed (line 59).

### The three projects
- **Game** `godot/`; **starter** `teach/starter/` (`config/name="drone_ai_exercise_starter"`); **solution** `teach/solution/` (`"drone_ai_exercise_solution"`) (`teach/README.md` lines 5–8). Both teach projects are copies of the game plus `tests/check_e1_suspicious_to_patrol.gd`, `check_e2_discovered.gd`, `check_e3_run_distance.gd`.
- **Starter vs solution** (tracked files, compared with `diff --strip-trailing-cr`):
  - `characters/mechanical/patrol_drone/patrol_drone_brain.gd` `_investigate()`: E1 blank (starter lines 187–196, only `_fly_toward(...)`; solution lines 187–192).
  - `characters/mechanical/patrol_drone/drone_sight.gd` `_decide_level()`: E2 blank `if false:` (starter lines 103–109; solution line 103).
  - `characters/mechanical/patrol_drone/patrol_drone_sight.tres` line 11: `lit_run = Vector2(50, 32)` vs `Vector2(50, 40)` (E3).
  - `project.godot` line 13 (name) and `tests/test_drone_brain.gd` lines 15, 130, 132, 170, 358 (expects 32 vs 40).
- **Game vs teach copies:** the game has the solution's brain and sight code but the starter's table (32) and `test_drone_brain.gd`; only the game has the gunshot sound (`godot/assets/audio/`, the `Gunshot` node, `drone_gun_visual.gd`); the teach copies of `patrol_drone_gun.tres` write the gun values out, the game's leaves them at the script defaults.

### Checks (always through `scripts/run-test.sh`, from this folder)
- Usage `./scripts/run-test.sh <file.gd> <fps|realtime> [timeout]` (`scripts/run-test.sh` line 5). `GODOT_PROJECT` picks the project, else `godot/` (lines 29–35). `$GODOT`, else `godot_console`, else `godot` (38–44). Always `--headless --script res://tests/<file>`, timeout 120 s, 124 = hung (62–63). Log `logs/<project-folder>_<test>_<mode>.log` (61). Fails on `SHADER ERROR`, `SCRIPT ERROR`, `Failed loading resource` (64).
- Counts = the summary line of each log (all at 60 fps):

```bash
./scripts/run-test.sh test_drone_brain.gd 60                 # 51 PASS, 0 FAIL (logs/godot_test_drone_brain_60fps.log line 62)
./scripts/run-test.sh cost_drone_brains.gd 60 300            # 6 PASS, 0 FAIL, each of 3 runs (logs/godot_cost_drone_brains_60fps_run1..3.log line 23)
./scripts/run-test.sh a3_asset_check.gd 60                   # 55 PASS, 0 failures (logs/godot_a3_asset_check_60fps.log line 73)
./scripts/run-test.sh screen_glow_check.gd 60                # 29 PASS, 0 failures (logs/godot_screen_glow_check_60fps.log line 36)
./scripts/run-test.sh test_landing_dust_config.gd 60         # 157 passed (logs/godot_test_landing_dust_config_60fps.log line 161)
./scripts/run-test.sh test_landing_dust_events.gd 60         # 27 passed (logs/godot_test_landing_dust_events_60fps.log line 30)
./scripts/run-test.sh test_light_dust_config.gd 60           # 110 passed (logs/godot_test_light_dust_config_60fps.log line 113)
./scripts/run-test.sh test_light_dust_state.gd 60            # 41 passed (logs/godot_test_light_dust_state_60fps.log line 44)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_e1_suspicious_to_patrol.gd 60  # 5 PASS, 2 FAIL (logs/starter_check_e1_suspicious_to_patrol_60fps.log line 12)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_e2_discovered.gd 60            # 9 PASS, 1 FAIL (logs/starter_check_e2_discovered_60fps.log line 17)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_e3_run_distance.gd 60          # 5 PASS, 1 FAIL (logs/starter_check_e3_run_distance_60fps.log line 11)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_drone_brain.gd 60               # 41 PASS, 10 FAIL (logs/starter_test_drone_brain_60fps.log line 62)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh cost_drone_brains.gd 60 300          # 5 PASS, 1 FAIL (logs/starter_cost_drone_brains_60fps.log line 23)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_e1_suspicious_to_patrol.gd 60  # 7 PASS, 0 FAIL (logs/solution_check_e1_suspicious_to_patrol_60fps.log line 12)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_e2_discovered.gd 60            # 10 PASS, 0 FAIL (logs/solution_check_e2_discovered_60fps.log line 17)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_e3_run_distance.gd 60          # 6 PASS, 0 FAIL (logs/solution_check_e3_run_distance_60fps.log line 11)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_drone_brain.gd 60               # 51 PASS, 0 FAIL (logs/solution_test_drone_brain_60fps.log line 62)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh cost_drone_brains.gd 60 300          # 6 PASS, 0 FAIL (logs/solution_cost_drone_brains_60fps.log line 23)
```

- The starter failures are the intended ones: each check fails on an assertion, not a script error (`CHANGE-BRIEF.md` line 96; e.g. `logs/starter_check_e2_discovered_60fps.log` line 5); `test_drone_brain` and `cost_drone_brains` fail in the starter by design (`teach/README.md` line 93).
- Headless runs draw nothing: state, positions and counts can be read back; marks, rings, debug view, flash and tracer are checked by eye (`CHANGE-BRIEF.md` line 78). Tests drive the player body with a scripted `CharacterIntent` (`test_drone_brain.gd` lines 84–89), not keys.

## Current change

@CHANGE-BRIEF.md

## Ownership

- Every file in `godot/shaders/` is hand-written by the human. An agent never creates, edits, reformats or deletes anything there, even to fix an error; it reports the problem instead. The same holds for the copies in `teach/starter/shaders/` and `teach/solution/shaders/`.
- The tutorial's prose (`teach/TUTORIAL.md`) and the learning objectives (`CHANGE-BRIEF.md` section 3) are the human's. An agent never writes or edits them; it reports problems instead.
- The exercise blanks in `teach/starter/` (E1 in `patrol_drone_brain.gd` `_investigate()`, E2 in `drone_sight.gd` `_decide_level()`, E3's `lit_run` cell in `patrol_drone_sight.tres`) stay blanks. Solution code is never copied into the starter to make a check behave; a starter check that fails for the wrong reason (a script error, a failed precondition) is reported, not patched over.
- Game state is decided only by the brain's state machine and `DroneSight.calculate()`; the debug view, marks, rings, flash, tracer and gunshot only read (`CHANGE-BRIEF.md` lines 41, 64; `drone_debug_view.gd` line 11).

## Godot 4 names

- Pinned version: Godot 4.7.2-stable. Use Godot 4 names only, for what the drone uses:
  - `CharacterBody3D` (`velocity`, `move_and_slide()` with no arguments, `motion_mode`): `patrol_drone.gd` lines 5, 60, 106; `humanoid.gd` line 5.
  - `PhysicsDirectSpaceState3D.intersect_ray(query)` with `PhysicsRayQueryParameters3D.create(from, to)`, `.exclude` (`Array[RID]`), `.collide_with_areas = false`, reached through `get_world_3d().direct_space_state`: `drone_sight.gd` lines 81–84, `patrol_drone_brain.gd` lines 239–242. An empty Dictionary means no hit.
  - `RandomNumberGenerator` with `.seed`: `patrol_drone.gd` lines 31, 49 (firing spread only).
  - `AudioStreamPlayer3D` (`max_polyphony`): `patrol_drone.tscn` lines 72–75, `drone_gun_visual.gd` line 30.
  - `ImmediateMesh` on a `MeshInstance3D`: `drone_debug_view.gd` lines 31, 48; `drone_sight_zones.gd` line 23.
  - `Input.parse_input_event(event)` for injected input: `screen_glow_check.gd` line 177, `test_landing_dust_events.gd` line 155, `test_light_dust_state.gd` line 264.
- Not Godot 3 names: no `KinematicBody`, `Spatial`, `move_and_slide(velocity)` with arguments, or `intersect_ray(from, to, exclude)` with positional arguments.
- These scripts load and run in the logged 4.7.2 runs with no `SCRIPT ERROR`, so the names above exist here. Review (2026-12-16, Godot 4.7.2 ClassDB, headless): every class above exists, `KinematicBody` and `Spatial` do not; `CharacterBody3D.MOTION_MODE_FLOATING` = 1, so `motion_mode = 1` is floating; `intersect_ray`, `PhysicsRayQueryParameters3D.create`, `.exclude`, `.collide_with_areas`, `max_polyphony`, `RandomNumberGenerator.seed` and `Input.parse_input_event` all exist. Not checked: any `ImmediateMesh` method beyond those `drone_debug_view.gd` already calls. For anything new, confirm it with `ClassDB` in a headless test first, and if it is missing say so instead of guessing.

## Out of scope

- The player: movement, speeds, jumping, collision, the existing input bindings, the tablet-hold state table and the Assignment 7 tablet animations. The only player additions are the footstep noise event and the nine sight points.
- `godot/shaders/` (and its teach copies), the Assignment 6 dust effects, the light switch and `CeilingLights` code, `base.tscn` and `maps/subway_base/`.
- Existing tests keep their expected values; nothing outside the drone, its test map, its tests and `teach/` changes.
- No navigation (`NavigationAgent3D`), no damage or player health, no states beyond the three, no random numbers in the state machine (`CHANGE-BRIEF.md` lines 7, 47, 118; the only randomness is the seeded firing spread, revision line 143).
- The parts this change is not about keep their original Chinese comments and text, by my decision: the tablet OS and its apps (file system, This PC, memo, Locke) with their tests and debug scenes, `maps/subway_base/`, `debug/vsync/`, `godot/shaders/` and the zh_CN columns of the translation tables (`teach/README.md` line 10). An agent does not translate, reformat or otherwise edit them.

## Unconfirmed

- No `AGENTS.md` and no `README.md` in this folder; `teach/TUTORIAL.md` does not exist yet (`teach/README.md` line 12: "Tutorial: [to be added]").
- Exit codes are not in the logs; the counts above are the summary lines only. Review (2026-12-16, my runs that wrote these logs): every game and solution run exited 0; the five starter runs exited 1, as intended.
- There are no logs for the other game tests (`test_file_*`, `test_layer_boundaries`, `test_locke_*`, `test_mome_window`, `test_tablet_os`) or for the teach projects' non-drone tests. Review: those tests belong to the parts that keep Chinese and print Chinese, so their logs are not uploaded; on the English copy they passed locally with the same counts as before translation (71, 105, 38, 29, 10, 8, 70, 30 PASS, all exit 0).
- `logs/godot_test_drone_brain_60fps.log` ends with `ERROR: 2 resources still in use at exit` (line 65), after the summary; `run-test.sh` does not count it as a failure. Review: my untranslated working copy prints the same line, so the translation did not cause it; the cause is not investigated yet.
- Code beyond the brief: Patrol also stops and looks around 3 s at each point (brain lines 16, 177–182); the gun uses a seeded spread (`random_seed` 7270, `ShotSpread.pick_point()`; `patrol_drone.gd` lines 26, 168), checked by `test_drone_brain` (log lines 51–58). Review: both were decided while building; their revision entries existed only in my working copy and are now in the brief (`CHANGE-BRIEF.md` lines 137 and 143; all revisions lines 131–154).
- Review: in git both copies of `patrol_drone_brain.gd` are stored with LF (`git ls-files --eol`: `i/lf`, `eol=lf`); only my Windows working tree has the solution's copy as CRLF, so a plain `diff` there shows the whole file. Compare with `diff --strip-trailing-cr` or `git diff`.
- Which `godot_console` / `godot` is on `PATH` on the test machine is not recorded; set `GODOT` if neither is found.
