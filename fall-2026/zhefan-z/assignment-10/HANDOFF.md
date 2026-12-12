# HANDOFF — Assignment 10

Each run adds one dated section at the end. Earlier sections are not rewritten.

## 2026-12-12, run 1: paths, baseline, CLAUDE.md draft, inspection (Claude Code, agent)

Started from `3e434ba75` on `zhefan-z/assignment-10`. Prompt: `prompt-1.txt`. No game, test, shader or teach file was
changed. `git diff --stat walker-magic-zhefan/shaders/` printed nothing.

### Files changed

- `CLAUDE.md:3` and `scripts/run-test.sh:4`: `fall-2026/zhefan-z/assignment-9/` → `assignment-10/`. These were
  the only two `assignment-9` paths in CLAUDE.md and `scripts/`.
- `CLAUDE.md`: new sections "Handoff", "A10 test contract" and "Save tests" after "Current change". This is the
  second commit, a draft (agent, unedited).
- `logs/a10-baseline/` (new):
  - three import logs;
  - the 43 game logs and 6 teach logs;
  - `SUMMARY.txt`;
  - `run_baseline.sh`, the script that ran them;
  - `probes/`: two probe scripts and their logs.
- `HANDOFF.md` (new): this file.

**Left as they are (they still say `assignment-9`):**
- Comment headers in four game tests: `walker-magic-zhefan/tests/test_boss_{rules,debug,entry,structure}.gd`.
  Existing tests are not edited.
- Comment headers in the six teach checks (`teach/{solution,starter}/tests/ex*.gd`). The teach projects "stay as
  they are" (brief section 1).
- `teach/TUTORIAL.md:44`. This is the human's prose.
- Records, which are history: `teach/WALKTHROUGH-2026-12-09.md`, the `youtube/…/FACTCHECK.md` and
  `beat_sheet.json`.
- Titles that name Assignment 9 (CLAUDE.md line 1, README.md line 1). These are titles, not paths.

**Not mine, not staged:**
- the crystal-palace deletions under `blender/`;
- a pre-existing change to `fall-2026/zhefan-z/assignment-3/walker-magic-zhefan/project.godot`.

### Tests run (exact commands, real results)

**Import, once per project** (from this folder, Git Bash; `G` is the path in `scripts/run-test.sh:6`). Each exited 0,
and each log has 0 lines matching `ERROR|Failed` (`logs/a10-baseline/*_import.log`):

```bash
"$G" --headless --path walker-magic-zhefan --import
"$G" --headless --path teach/solution --import
"$G" --headless --path teach/starter --import
```

The import created only the ignored `.godot/` folders. It added no `.uid` and no tracked or untracked file.

**The baseline:** `bash logs/a10-baseline/run_baseline.sh`. For each run it calls
`GODOT_PROJECT=<project> ./scripts/run-test.sh <test>.gd <rate> [300 for anim_edges]`, then copies the log into
`logs/a10-baseline/`. It ran 2026-12-12 03:54:39–03:56:23 (-05:00). `APPDATA` was not overridden, as in A9.

Every line below is from `logs/a10-baseline/SUMMARY.txt`. Every game run exited 0 with 0 failures and 0 wrapper error
lines. The counts equal A9's `TEST-REPORT.md` (35 baseline runs plus 8 boss runs) and `logs/recheck-2026-12-12/`.

| Suite | Rates | Checks / failures |
|---|---|---|
| a3_assets | 60 | 22 / 0 |
| audio | 60 | 13 / 0 |
| cast | 60 | 11 / 0 |
| flow | 60 | 14 / 0 |
| player | 60 | 11 / 0 |
| sound_triggers | 60 | 11 / 0 |
| wolf | 60 | 13 / 0 |
| materials | 60 | 32 / 0 |
| fireball_impact_config | 60 | 54 / 0 |
| fireball_trail_config | 60 | 32 / 0 |
| clip_run | 60 | 17 / 0 |
| clip_lunge | 60 | 18 / 0 |
| clip_flicker | 60 | 12 / 0 |
| anim_structure | 60 | 11 / 0 |
| boss_structure | 60 | 12 / 0 |
| boss_entry | 60 | 12 / 0 |
| hurt_tint | 30, 60, 144 | 17 / 0 each |
| fireball_impact | 30, 60, 144 | 14 / 0 each |
| fireball_trail | 30, 60, 144 | 20 / 0 each |
| pin_behaviour | 30, 60, 144 | 16 / 0 each |
| afterimage | 30, 60, 144 | 6 / 0 each |
| state_transitions | 30, 60, 144 | 17 / 0 each |
| boss_rules | 30, 60, 144 | 36 / 0 each |
| boss_debug | 30, 60, 144 | 20 / 0 each |
| anim_edges | 30, 60, 144 (timeout 300) | 25 / 0 each |

That is 16 suites at 60 and 9 suites at three rates: 43 runs.

| Teach check (60) | Solution | Starter |
|---|---|---|
| ex1_sequence | 4 / 0, exit 0 | 4 / 3, exit 1 |
| ex2_selector | 4 / 0, exit 0 | 4 / 3, exit 1 |
| ex3_condition | 3 / 0, exit 0 | 3 / 1, exit 1 |

Every starter failure is on an assertion: each starter log has 0 wrapper error lines (no `SCRIPT ERROR`). These counts
equal A9's.

**The wrapper overwrote some committed logs.** It writes to `logs/<project>_<test>_<rate>.log`, so 13 committed A9
copies changed. Against the committed copies, only these lines differed:
- Godot's exit warnings (`ObjectDB instances were leaked`, `resources still in use`);
- the `cpu-price` timing in `test_fireball_impact_config`;
- the pin test's `pin_dir`, which now reads `…/assignment-10/logs/pin`. The pin test resolves its folder from the
  project path, so it reads A10's copy of `logs/pin/`.

I restored them with `git checkout -- logs/walker-magic-zhefan_test_*.log`. The A10 versions are in `logs/a10-baseline/`.

### Inspection (nothing changed)

**a. Read-only state property; hysteresis at 160 px.**
- **There is no read-only state property.**
  - `state` is a plain public `var` (`features/boss/great_wolf.gd:69`), written in `_enter()` (`:207`).
  - `hp` (`:68`) and `armoured` (`:77`) are plain public vars too.
- **What the A9 boss tests read:**
  - `wolf.state`, `wolf.hp`, `wolf.facing` and positions (`tests/test_boss_rules.gd:47-49`);
  - the blackboard, `wolf.bb.facts["was_hit"]` (`:50`);
  - `wolf.armoured` and `wolf.anim.current_animation` (`:51`), and two nodes' `modulate` (`:52-53`).
- **What the A9 boss tests write:**
  - `wolf.hp = sc.wolf_hp` as a fixture (`:117-118`);
  - `wolf.rng_seed`, `position` and `min_x` (`:114-120`).
- **Other boss tests:**
  - `test_boss_debug.gd:35-38` reads `wolf.state`, `wolf.armoured` and the debug view.
  - `test_boss_structure.gd:214` reads `wolf.rng.seed`.
  - `test_boss_entry.gd:137-138` calls `boss.set_physics_process(false)`.
  - The A10 contract (CHANGE-BRIEF section 2) allows less than these A9 tests do. The A9 tests are existing tests and
    are not edited.
- **The boundary has no hysteresis.**
  - The rule is `player_distance <= LUNGE_RANGE` (`features/boss/great_wolf_tree.gd:51-52`, `LUNGE_RANGE := 160.0` at
    `great_wolf.gd:35`).
  - The distance is the Euclidean distance between the two feet positions (`great_wolf.gd:180-181`), so a jump
    changes it.
- **A player standing at 160 px cannot make the tree switch tick by tick.** This is from reading the code; it was not
  run.
  - The attack branch is one Sequence: condition, condition, Telegraph, Lunge, Recover (`great_wolf_tree.gd:27-29`).
  - A Sequence resumes at its RUNNING child without asking its conditions again (`features/ai/bt/bt_sequence.gd:11-16`).
  - So once Telegraph's first tick runs, the branch is committed for 45 + 24 + 40 ticks. Only Die and Stagger, which are
    above it, can interrupt (the Selector resets the left branch, `bt_selector.gd:13-18`).
  - Re-deciding happens on Telegraph's first tick, and again on the one IDLE tick after RECOVER (`great_wolf.gd:11-12`,
    `:119`).
  - **What a boundary player can cause:** at most one switch per cycle, Pause/Chase → Telegraph, never back mid-cycle.
  - The sight branch's Pause runs once per sighting (`great_wolf_tree.gd:102-120`).
- **A second boundary without hysteresis:** the chase holds still at `dist <= CHASE_STOP` (60 px), else it runs at
  165 px/s (`great_wolf_tree.gd:132`).
  - Its state stays CHASE, but its speed can toggle tick by tick if the player hovers at 60 px.
  - This is the hit-chase case behind the rock (brief prediction 7), because the attack needs sight. Not run.

**b. Esc during a wind-up. Measured by a probe, not a committed test.**
- **The code path:**
  - Esc is the action `pause` (`game/controls.gd:8`).
  - `SessionInput` runs with `process_mode = 3` (ALWAYS) (`game/boss_room.tscn:121`; script
    `game/session_input.gd:6-16`).
  - It calls `toggle_pause()`, which sets `get_tree().paused` (`game/boss_room.gd:41-47`; level 1:
    `game/main.gd:55-63`). The call is refused once cleared or failed.
  - `GreatWolf` sets no `process_mode` (`features/boss/great_wolf.tscn`), so it inherits PAUSABLE. Its
    `_physics_process` (`great_wolf.gd:117`) is where `tree.tick()` (`:122`) and the clip's physics callback run.
- **The probe:** `logs/a10-baseline/probes/probe_pause_windup.gd`. It uses the boss room with `test_mode`, player
  360 and wolf 500 (in range at start, as `hit_telegraph`). It sends Esc through `Input.parse_input_event` at sampler
  tick 20 and again at 50.
- **Result at 30, 60 and 144 fps** (`probes/pause_windup_{30,60,144}fps.log`):
  - The pause lasted 30 ticks.
  - The tree's `bb.tick_id` and the clip position stayed frozen during the pause (one value, e.g. 21 and 0.3333 at 60).
  - Telegraph totalled 45 unpaused ticks, then LUNGE 24. At 60:
    `TELEGRAPH@0 x21, paused x30, TELEGRAPH@51 x24, LUNGE@75 x24`.
  - At 30 fps the pause lands one tick later (tick 22). Two ticks run per frame, so an event sent on tick 20 lands
    after tick 21. That is why the tests send events on even ticks.
- **So today the tree does not tick while paused, and a paused wind-up resumes with the same remaining ticks.**
- **Clocks that do run while paused:**
  - `create_timer(RELOAD_DELAY)` (`boss_room.gd:83`, `main.gd:111`) uses the default `process_always = true`.
    `toggle_pause` is refused after a fail, though.
  - `Engine.get_physics_frames()` keeps counting while paused.

**c. Where a best time could be fed without the tree knowing; which tests reach DEAD.**
- **The defeat moment:**
  - `GreatWolf.defeated` (`great_wolf.gd:22`) is emitted in `_enter(DEAD)` (`:225-228`). That happens inside
    `_physics_process` on the DEAD tick (`:124-125`).
  - Its listeners: `boss_room.gd:37` → `_on_boss_defeated()` (`:87-91`, sets `cleared` and shows the HUD), the
    AudioDirector (`audio/audio_director.gd:50`) and `test_boss_rules.gd:127`.
  - The small wolf has its own `defeated` signal (`features/wolf/wolf.gd:10, 169`), so save code must listen to the
    great wolf's only.
- **The entry moment:** `boss_room.gd:_ready()` (`:29`), the room's first tick.
- **So the room can count the fight** (entry tick → DEAD tick), and the tree only commands the wolf's own state.
  Unverified suggestion: count with a pausable per-tick counter, not `Engine.get_physics_frames()`, which counts
  through pauses. Story scenes could add the same problem.
- **How the tests enter the room:**
  - `test_boss_rules.gd:112-113`, `test_boss_debug.gd:91-92` and `cost_boss.gd:64` instantiate the room and set
    `room.test_mode = true` (`boss_room.gd:13`). `test_mode` is a per-scene variable, not session-wide.
  - `test_boss_entry.gd` Part 2 (`:122`) changes scene for real from level 1 with `main.test_mode = false`. The boss
    room it loads has `test_mode == false`: a non-test-mode session inside a test.
  - Its wolf is held (`:137-138`), so it never reaches DEAD and could not record a best time. It would, however, read
    the real `user://` save file if loading happens in `_ready()`.
- **Tests that reach the great wolf's DEAD:** only `test_boss_rules.gd`, at all three rates. From the 60 fps log
  (`logs/a10-baseline/walker-magic-zhefan_test_boss_rules_60fps.log:8-10, 17`):
  - `ten_hits` (`DEAD@247`);
  - `kill_in_telegraph` (`DEAD@20`);
  - `kill_in_lunge` (`DEAD@49`);
  - `far_shooter` (`DEAD@242`).
  - The `DEAD` in the anim_edges, state_transitions and anim_structure logs is the small wolf's.
  - `boss_debug`, `boss_entry`, `boss_structure` and `cost_boss` have no great-wolf DEAD.

**d. The main scene, pause and mute, the HUD, the A3 prop room.**
- **Main scene:** `res://game/main.tscn`, level 1 (`walker-magic-zhefan/project.godot:14`).
  - Making a title screen the main scene changes `project.godot`.
  - CLAUDE.md "Out of scope" lists `project.godot`. The human has to lift that before this step.
- **Pause:** as in b. Level 1 and the boss room each have their own copy (`main.gd:55`, `boss_room.gd:41`). Each
  calls `hud.show_paused()` (`ui/hud.gd:78`: "PAUSED" / "Esc to resume") and `audio.set_paused()`.
  - The `UI` CanvasLayer is ALWAYS (`main.tscn:109`, `boss_room.tscn:101`).
- **Mute:** M and N (`controls.gd`) → `toggle_mute()` (`main.gd:67`, `boss_room.gd:50`) → `hud.set_mutes()`.
- **Restart:**
  - R works only when cleared (`main.gd:78`, `boss_room.gd:60`). It calls `reload_current_scene()`: a new GreatWolf,
    which builds a new tree in `_ready()` (`great_wolf.gd:112`).
  - In `test_mode` it only sets `restart_requested`.
  - A fail reloads after 1.2 s (`boss_room.gd:78-84`).
- **The HUD:**
  - `ui/hud.gd` is code-drawn. It has no `Button` and no focus anywhere.
  - Text accessors for tests: `message_text()` `:101`, `sub_text()` `:105`, `mute_text()` `:48`. Its screens:
    `show_cleared()` `:85`, `show_boss_down()` `:91` ("THE GREAT WOLF FALLS" / "R to fight again").
  - It has no best-time text.
- **Input map overlaps** (not verified in a menu):
  - `project.godot` has no `[input]` section. `Controls.ensure()` adds only its own actions (`controls.gd:4-13`),
    so `ui_*` are Godot's defaults.
  - Esc is both `pause` and `ui_cancel`.
  - Enter is both `next_level` and `ui_accept`.
  - Space is `jump` and, by default, `ui_accept`. A focused menu button would be pressed by Space.
- **The A3 prop room:** `showcase3d/prop_room.tscn`, a `Node3D`. Its nodes:
  - Floor: a `PlaneMesh`, no collider (`:22-23`);
  - Sun and Camera;
  - Mage: a `Sprite3D` billboard (`:37-44`, `billboard = 2`, `mage_idle.png`), not a body;
  - Rock, Crystal and Chest: instanced `.glb`s (`:46-52`).
- **The rock has no collider.**
  - `rock.glb` has one node, `Rock`, with one mesh, and no `-col` node.
  - `assets/models/rock.glb.import:42` is `_subresources={}`, so it generates no physics.
  - The scene has no `StaticBody3D` or `CollisionShape3D`.
- **Two earlier suites read this scene:**
  - `tests/test_a3_assets.gd:136-151` reads `Mage` as a `Sprite3D`, the props' bounds and the camera.
  - `tests/test_materials.gd:278-290` compares its environment and lights.
  - So a walkable gallery that changes these nodes would fail them. A new gallery scene that instances or copies the
    room keeps them as they are.

**e. The A7 wolf rig, the great wolf's sprites, and a rig run cycle.**
- **The small wolf** (`features/wolf/wolf.tscn`):
  - The rig: `Facing` (`:219`, hidden by default) → `Rig` (`:223`) → `RearPivot` (`:226`, (−11, −22)) / `Rear`
    region (0, 0, 40, 40) (`:230-236`), and `FrontPivot` (`:238`, (15, −22)) / `Front` region (36, 0, 44, 40)
    (`:242-248`). Both parts are cut from `wolf_lunge.png`.
  - The `patrol` clip (`:20-59`, 0.1 s) shows the one-piece `Sprite2D` with `wolf_run.png` and hides `Facing`. Only
    `lunge` keys the rig.
- **The great wolf has no rig.**
  - It is one `Facing/Body/Sprite2D` plus `Eyes` and `WarningLine` (`features/boss/great_wolf.tscn:867-891`).
  - Its clips key that sprite's texture, position and rotation: `patrol` 0.3 s (`:124`), `chase` 0.2 s (`:214`).
  - A rig run cycle for it means adding `Rig/FrontPivot/RearPivot` nodes to its scene, a structural change that
    `test_boss_structure.gd` reads.
- **Keying a run cycle with no new art is possible: only the two existing lunge parts.**
  - Their pose is the stretched lunge (contact sheet `assets/sprites/wolf/wolf-contact-sheet-4x.png`). Swinging them
    gives a gallop from the lunge pose, not from the run pose.
  - `wolf_run.png` is one piece. Using it would need a new region cut (no new pixels).
  - Whether it reads well is a human look check; headless runs draw nothing.
- **The A7 pin's fields:** `["t","p_state","p_pos","p_vel","w_state","w_pos","w_hp","w_mon"]`
  (`tests/test_pin_behaviour.gd:26`; `logs/pin/*.json`).
  - None of them is an animation field. An animation-only run cycle changes no pin field, so the pin cannot show it,
    and there is nothing to re-pin unless gameplay moved.
  - The pin would catch a run cycle that moved the body (`w_pos`), the state (`w_state`) or the hitbox (`w_mon`).
- **What would change: the A7 clip suites.**
  - `test_clip_lunge.gd:85`: exactly the clips `patrol`, `lunge`, `dead`.
  - `test_clip_lunge.gd:140-156`: patrol shows the sprite, not the rig.
  - `test_anim_structure.gd:165-171, 202`: patrol shows `TEX_RUN`.
- **The afterimage stays out of it.** It acts only during LUNGE (`features/wolf/lunge_afterimage.gd:22`), so a patrol
  run cycle would not leave ghosts.

**f. Where `user://` resolves; does `APPDATA` move it.** Both commands and their full output are in
`logs/a10-baseline/probes/user_dir.log`. The script writes nothing itself.

Without an override (with `--log-file` pointed at the scratchpad, so Godot's own log did not go to the real folder):

```text
$ "$G" --headless --path walker-magic-zhefan --log-file <scratch>/probe/run1.log --script "$(pwd -W)/logs/a10-baseline/probes/print_user_dir.gd"
APPDATA=C:\Users\lenovo\AppData\Roaming
user_data_dir=C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic
globalize(user://)=C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic/
config_name=walker-magic
use_custom_user_dir=false
file_logging=true log_path=user://logs/godot.log
exit=0
```

With `APPDATA` pointed at a scratch folder:

```text
$ APPDATA='<scratch>\scratch-appdata' "$G" --headless --path walker-magic-zhefan --script "$(pwd -W)/logs/a10-baseline/probes/print_user_dir.gd"
APPDATA=C:\Users\lenovo\AppData\Local\Temp\claude\s\438617237711\scratchpad\scratch-appdata
user_data_dir=C:/Users/lenovo/AppData/Local/Temp/claude/s/438617237711/scratchpad/scratch-appdata/Godot/app_userdata/walker-magic
globalize(user://)=…/scratch-appdata/Godot/app_userdata/walker-magic/
exit=0
files under <scratch>/scratch-appdata afterwards: ./Godot/app_userdata/walker-magic/logs/godot.log
```

**The override is honoured on this machine.**
- I compared listings (mtime, size, path) of the real `…/app_userdata/walker-magic/` before and after both probe
  runs and the pause probes: unchanged.
- During the baseline, without an override, the real folder did change: Godot's own file logger
  (`debug/file_logging/enable_file_logging.pc` is true by default) added rotated `logs/godot*.log` files. Across the
  real `walker-magic` and `Boss behaviour tree greybox` folders, 10 log files were added and 10 older ones rotated out.
- **So hashing the real folder before and after a suite fails unless `APPDATA` is overridden or `logs/` is excluded.**
- Script paths for `--script` must be absolute when the script is outside the project. A relative path is read as
  `res://…`, and the run fails with `File not found`.

### What the next task may rely on

- The 43 runs and 6 teach checks at the counts above, at `3e434ba75` plus the path update, through
  `logs/a10-baseline/run_baseline.sh`. Rerun it and compare with `logs/a10-baseline/SUMMARY.txt`. Afterwards restore
  the committed A9 logs: `git checkout -- logs/walker-magic-zhefan_test_*.log`.
- `APPDATA=<Windows path> ./scripts/run-test.sh …` moves `user://` to `<path>/Godot/app_userdata/walker-magic/`.
- The project name is `walker-magic` (`project.godot:13`). Every assignment's copy of the game therefore shares the
  same real `user://` folder.
- Pausing freezes the tree and the clip; a paused wind-up keeps its remaining ticks (probe, at 30, 60 and 144).

### Unverified, or open for the human

- a, c, d and e come from reading code. The 160 px claim was not run, nor was the CHASE_STOP toggle.
- b is a probe, not a committed test. Failure case 4 still needs its test.
- The brief's `../scratch-appdata`:
  - From this folder it is `fall-2026/zhefan-z/scratch-appdata`, outside the assignment folder that CLAUDE.md
    confines agents to.
  - From `walker-magic-zhefan/` it would be `assignment-10/scratch-appdata`, which would need a `.gitignore` entry.
  - Which one you mean is your call. I used the session scratchpad.
- The title screen as main scene needs a `project.godot` change, which CLAUDE.md lists as out of scope.
- `test_boss_entry` Part 2 runs a non-test-mode boss room. Under "a test-mode session saves nothing", that room is not
  in test mode.
- Running the boss room with the HD-2D backdrop, menus and save: nothing built yet.
