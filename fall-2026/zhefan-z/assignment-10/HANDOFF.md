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

## 2026-12-12, run 2, Part B: read-only state, chase-stop hysteresis, pause and hysteresis tests, audit (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-2.txt`. Started from `57f6a0e8c`. `git diff --stat walker-magic-zhefan/shaders/`
printed nothing.

### Start of run: run 1's tests, rerun

Command: `APPDATA=E:/7270/scratch-appdata bash logs/a10-baseline/run_baseline.sh`. I created
`E:/7270/scratch-appdata` first.
- Every line of `SUMMARY.txt` matched run 1's (only the two `#` lines differ): 43 game runs exited 0 with 0
  failures; solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1 on assertions; 0 wrapper error lines.
- The summary is kept as `logs/a10-run2/start-SUMMARY.txt`. The committed logs it overwrote were restored with git.
- With the backstop on, the real `user://` folder (86 files, SHA-256 of each) was identical before and after.

### Part A commits

- `2023fc6a7`: `E:/7270/a10/brief-revision-1.md` appended to CHANGE-BRIEF.md unchanged, after one blank line (mine).
- `e3a5edc40`: the CLAUDE.md review (mine, committed by Claude Code at my request):
  - the title says Assignment 10;
  - the `project.godot` exclusion is lifted for the main scene, the input actions and the export, with every suite
    rerun after each change;
  - the backstop is `APPDATA=E:/7270/scratch-appdata` for every run.

### Files changed (Part B)

- `features/boss/great_wolf.gd`: read-only properties `ai_state`, `ai_hp` and `ai_armoured`. Each getter returns
  `state`, `hp` or `armoured`; each setter only calls `push_error`. A new constant, `CHASE_RESTART := 72.0`.
- `features/boss/great_wolf_tree.gd` `Chase`:
  - a `holding` flag, set within `CHASE_STOP` (60 px) and cleared beyond `CHASE_RESTART` (72 px);
  - `reset()` clears it, so leaving the branch forgets it;
  - entry behaviour is unchanged (it runs if the player is more than 60 px away).
- New tests: `tests/test_boss_pause.gd` and `tests/test_boss_hysteresis.gd`, each with its `.uid` from one
  `--import`.
- New audit: `audit/audit_hide_after_hit.gd`, with its `.uid`.
- New runner: `scripts/run-all.sh <out-dir>`. It runs every suite at its rates, the audit and the teach checks with
  `APPDATA=E:/7270/scratch-appdata`. It also records the real `user://` folder's SHA-256 list before and after.
- Logs: `logs/a10-run2/` (the start summary, `after-element/` with its SUMMARY, two mutation logs, and the audit before
  the hysteresis change).

### Tests (exact commands, real results)

`bash scripts/run-all.sh logs/a10-run2/after-element` ran at `e3a5edc40` plus the Part B changes;
`logs/a10-run2/after-element/SUMMARY.txt` holds the lines.
- **Earlier runs:** all 43 exited 0 with 0 failures, at the A9 counts. boss_rules is 36/0 at 30, 60 and 144 (the
  A9 rules test is unchanged), boss_structure 12/0, boss_debug 20/0 at each rate, boss_entry 12/0. The other 35
  are as in run 1.
- **New:** `test_boss_pause` is 8/0 at 30, 60 and 144; `test_boss_hysteresis` is 7/0 at 30, 60 and 144.
- **The audit** at 60 ended with `AUDIT DONE (no assertions)`, exit 0.
- **Teach checks:** solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1 (exit 1, assertions only).
- **Wrapper errors:** 0 lines in every run.
- **Real `user://`:** 86 files, byte-identical before and after (`real-userdir-{before,after}.txt`).
- **Single commands:**
  - `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_boss_pause.gd 60`; also 30 and 144, and the same
    for `test_boss_hysteresis.gd`.
  - `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh ../audit/audit_hide_after_hit.gd 60`.

**Mutations, planted one at a time, run, then reverted** (`logs/a10-run2/mutation-*.log`):
- `CHASE_RESTART := 60.0`, which is the A9 chase: `test_boss_hysteresis` fails 5 of 7. The wolf follows every step,
  so the player never stands in the 60–72 px band with the wolf still.
- `process_mode = PROCESS_MODE_ALWAYS` on the great wolf: `test_boss_pause` fails 4 of 8. The runs are
  `TELEGRAPH (paused)@20 x25, LUNGE (paused)@45 x5`.

### The audit (`audit/audit_hide_after_hit.gd`, 300 ticks each, at 60)

| Scenario | Runs | Hit | Attack after the hit | Your prediction |
|---|---|---|---|---|
| hide_after_hit: player 340 → behind the rock at x ≤ 250; wolf 560 | `IDLE@0 x24, CHASE@24 x1, PATROL@25 x11, CHASE@36 x60, TELEGRAPH@96 x45, LUNGE@141 x24, RECOVER@165 x40, IDLE@205 x6, TELEGRAPH@211 x45, LUNGE@256 x24, RECOVER@280 x20` | tick 36 | TELEGRAPH at 96, from 143 px | did not hold |
| hit_from_hiding: player 265 behind the rock; wolf 500 | `PATROL@0 x38, CHASE@38 x32, TELEGRAPH@70 x45, LUNGE@115 x24, RECOVER@139 x40, IDLE@179 x3, TELEGRAPH@182 x45, LUNGE@227 x24, RECOVER@251 x40, IDLE@291 x1, PATROL@292 x8` | tick 38 | TELEGRAPH at 70, from 118.5 px | did not hold |
| at_160: player 340, wolf 500 | `TELEGRAPH@0 x45, LUNGE@45 x24, RECOVER@69 x40, IDLE@109 x1, PATROL@110 x190` | — | — | — |

The player ended both hide scenarios at 1 HP of 5, after two lunges.
- **Why it attacks:** the wolf chases the hit without sight. Its eye is 58 px ahead of its feet. The rock collides
  with nothing, so the wolf walks into it.
  - The oracle shows `vis` turning true at wolf x 383.5–384, where the eye (x ≈ 325.5–326) is inside the rock box
    (x 272–328).
  - A ray that starts inside a shape does not report that shape: `PhysicsRayQueryParameters2D.hit_from_inside` is false
    by default.
  - So the wolf "sees through" the rock from inside it, and attacks within 160 px.
  - This is my reading of the rows and the Godot default, not a separate experiment.
- **The 60–72 px band behind the rock:** it never stood by the player there. The chase-speed toggles were 0 in every
  scenario, before and after the hysteresis change; the audit rows are byte-identical in both
  (`logs/a10-run2/audit_hide_after_hit_before-hysteresis_60fps.log`).
- **at_160:** the distance at tick 0 is 160.0 exactly, in sight, so it telegraphs on tick 0 (`<=`). After the lunge's
  knockback the player is at x 314, inside the rock, and the wolf patrols.

### What the next task may rely on

- `ai_state`, `ai_hp` and `ai_armoured` on `GreatWolf`. New tests read these, not `state`, `hp` or `armoured`.
- The chase holds within 60 px and runs again only beyond 72 px (`test_boss_hysteresis`, 3 rates).
- Pausing freezes the great wolf (`test_boss_pause`, 3 rates).
- `scripts/run-all.sh <out-dir>` reruns everything with the backstop and checks the real `user://`. Afterwards,
  restore the committed logs with
  `git checkout -- 'logs/walker-magic-zhefan_test_*.log' 'logs/solution_*' 'logs/starter_*'` and delete the wrapper's
  new root-level logs.

### Unverified, or for you

- **The hysteresis test needs a fixture.** It sets `player.invulnerable = 30.0` before the first tick.
  - In sight within 160 px the wolf attacks, unless "Lunge ready?" fails.
  - Behind the rock it sees the player before 72 px (the audit).
  - So a 60–72 px chase happens in play only while the player blinks after a hit.
  - The revision's "behind-the-rock case" premise came from my run-1 reading and was wrong.
  - Whether the fixture is acceptable under your test contract is your call.
- **Seeing from inside the rock:** a gameplay question for you, not changed.
- **No human has watched the hysteresis in play.**

## 2026-12-12, run 2, Part C: persistence, the best fight time (Claude Code, agent)

Started from `0959c0344`. `git diff --stat walker-magic-zhefan/shaders/` printed nothing.

### Files changed (Part C)

- **New `features/save/best_time.gd`** (`class_name BestTime`, with its `.uid`): the save rules of CHANGE-BRIEF section 3
  and the revision.
  - Session state is held in static variables, not an autoload, so `project.godot` is unchanged.
  - `path` is empty unless something sets it. Nothing sets it yet: the title screen will set it to
    `user://best_time.json`.
  - `load_best()` reads the file, parses it, then reads `version` before any other field. A newer file is locked
    for the session.
  - `record(ticks)` writes `best_time.json.tmp`, then calls `DirAccess.rename_absolute` over `best_time.json`.
    - A corrupt file is first renamed to `best_time.corrupt.json`, or to `best_time.corrupt.N.json` if that exists.
    - If the write fails, the module warns and keeps the best in memory for the session.
- **`game/boss_room.gd`:**
  - `fight_tick` counts in the room's own `_physics_process`, from the room's first physics tick.
  - On the wolf's `defeated` signal, the room hands it to `BestTime.record()`.
  - `_ready` calls `BestTime.load_best()` and shows any warning. The behaviour tree is not touched.
- **`ui/hud.gd`:**
  - `show_boss_down(result)` keeps the message `THE GREAT WOLF FALLS`. The sub text becomes
    `Time X s   Best Y s   NEW BEST` (or `NEW BEST (not saved)`), then `R to fight again`.
  - A new label for the save warning, read by `save_warning_text()`.
- **New tests, all at 60:**
  - `tests/test_save_roundtrip.gd`, `test_save_missing.gd`, `test_save_corrupt.gd`, `test_save_newer.gd`,
    `test_save_unwritable.gd` and `test_save_isolation.gd`;
  - a shared helper, `tests/save_fight.gd`, which plays a real fight by input events only;
  - each file has its `.uid`, from one `--import`.
- **`scripts/run-all.sh`:** unchanged since Part B. It already ran the save tests if present, with
  `test_save_isolation` last.
- **Logs:**
  - `logs/a10-run2/after-persistence/`, with its SUMMARY and the real-folder lists;
  - three mutation logs: `mutation-newer-treated-as-valid`, `mutation-room-sets-default-path` and
    `mutation-manifest-one-hash-changed`.

### Tests (exact commands, real results)

`bash scripts/run-all.sh logs/a10-run2/after-persistence` ran at `0959c0344` plus the Part C changes; the lines are in
`logs/a10-run2/after-persistence/SUMMARY.txt`.
- **Earlier runs:** all 43 exited 0 with 0 failures, at the A9 counts. boss_rules is 36/0 at 30, 60 and 144.
- **Part B tests:** boss_pause 8/0 and boss_hysteresis 7/0 at 30, 60 and 144.
- **Save tests:** roundtrip 7/0, missing 5/0, corrupt 15/0, newer 10/0, unwritable 7/0, isolation 7/0 (run last).
- **The audit:** `AUDIT DONE (no assertions)`.
- **Teach checks:** solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1 (exit 1, assertions only).
- **Wrapper errors:** 0 lines in every run.
- **Real `user://`:** `C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic` held 86 files,
  byte-identical before and after the whole run. Two checks agree:
  - `run-all.sh`'s own before and after lists;
  - `test_save_isolation`'s whole-suite check, which prints every file and its hash as `REAL <sha256> <path>`.
- **The first full run had a test bug:** `test_save_isolation` scored 7/1.
  - Git Bash's `sha256sum` writes `<hash> *./<path>`, its binary-mode marker. The test parsed only
    `<hash>  ./<path>`, so it read an empty manifest.
  - The parser now accepts both forms, and any line in neither form fails the check.
  - Rerun: 7/0.
  - With one hash in the manifest changed, the check fails 1 of 7 and names `logs/godot.log`
    (`mutation-manifest-one-hash-changed_60fps.log`).
- **Single command:** `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_save_roundtrip.gd 60`, and the same
  for the other five. Run alone, `test_save_isolation` has no manifest: it prints a NOTE and scores 6 checks.

**What the save tests check, in brief:**
- **roundtrip:**
  - fight 1 saves 247 ticks;
  - a faster fight (242) renames over the existing file, leaving no `.tmp` and only `best_time.json`;
  - a slower fight saves nothing;
  - a file written by hand (100 ticks) is read back as `Best 1.67 s`.
- **missing:** no warning, playable, `NEW BEST`, and the file is created.
- **corrupt:**
  - 12 kinds: not JSON; empty; an array; `version` missing, a string, 1.5 or 0; `best_ticks` missing, a string, 0,
    negative or a fraction.
  - Each is warned and playable. It is kept as `best_time.corrupt.json` on the next save and replaced with a valid
    file.
  - Reading alone changes nothing.
  - An older corrupt copy is not overwritten: the new one becomes `best_time.corrupt.2.json`.
- **newer:** `{"version": 2, ...}`, a version 3 with other fields, and `{"version": 2}` alone. Each gets three fights;
  it is warned on every start, no best is shown, and it is byte-identical after.
- **unwritable:**
  - a read-only `best_time.json`, and a "folder" that is really a file;
  - each case warns, stays playable and shows `NEW BEST (not saved)`;
  - the best is kept in memory across three rooms, and nothing on disk changes.
- **isolation:**
  - no path in a fresh session;
  - a full fight with no path shows only `Time 4.03 s`;
  - before and after that fight, `res://` (569 files), the scratch `user://` (excluding Godot's `logs/`) and the
    real folder are unchanged;
  - plus the whole-suite check above.

**Mutations, planted one at a time, run, then reverted:**
- A newer version treated as valid: `test_save_newer` fails 8 of 10.
- The boss room sets `DEFAULT_PATH` itself: `test_save_isolation` fails 2 of 6. A stray `best_time.json` appeared in
  the scratch `user://` and was deleted; the real folder was not touched, because the backstop held.

### The rename finding (Windows 11, Godot 4.7.2)

- I checked `DirAccess.rename_absolute(tmp, target)` with a probe script in my scratchpad (not committed). With
  `target` already existing, it returns `OK`, the target has the new content, and no `.tmp` is left.
- `test_save_roundtrip` covers the same case: `a-faster-fight-renames-over-the-existing-file`.
- Over a read-only target it returns `FAILED` (1) and the old content stays. The `.tmp` stays too, so the module
  removes it (`test_save_unwritable`).
- Failure case 2 in the brief (only `.tmp` left) did not occur.
- **Not known:** whether Godot replaces the file atomically (`MoveFileExW` with `MOVEFILE_REPLACE_EXISTING`) or
  removes, then moves. I did not read the engine source, and a crash between the two steps was not tested.

### What the next task may rely on

- **`BestTime.path`:** empty means nothing is read or saved. The title screen's game start should set
  `BestTime.path = BestTime.DEFAULT_PATH`. No other scene should set it, and no test may set it to anything but a
  scratch path.
- **The boss room:** calls `BestTime.load_best()` in `_ready`, and `BestTime.record(fight_tick)` on the wolf's
  `defeated` signal.
- **`record()`'s result:** a dictionary `{ticks, best, new_best, saved}` that an end screen can show. The HUD shows it
  today.
- **`tests/save_fight.gd`:**
  - `Fight.scratch(name)`, `Fight.clear()` and `Fight.put()` handle scratch files;
  - `Fight.fight()` plays a real fight: "far" dies at tick 242, "ten" at 247;
  - `Fight.hashes()` hashes a folder.
- **`scripts/run-all.sh <out-dir>`:** reruns everything with the backstop. Afterwards, restore the committed logs with
  `git checkout -- 'logs/walker-magic-zhefan_test_*.log' 'logs/solution_*' 'logs/starter_*'`, and delete the new
  root-level logs the wrapper wrote.

### Unverified, or for you

- **Only you can check this in real play:** quit, relaunch, and see the best time again. Nothing sets the real path
  until the title screen exists, so real play saves nothing yet; this check waits for the title screen. No human has
  seen the HUD's time line or the save warning.
- **My readings of the brief:**
  - A `version` below 1, or not an integer, is corrupt; the brief names only "missing or not an integer".
  - JSON `5.0` counts as an integer, because Godot parses every JSON number as a float.
  - A tie with the best is not a new best.
  - The fight's time is counted from the boss room's first physics tick, up to the tick whose `defeated` signal
    fires.
  - A paused tick is not counted: the room's root node is pausable, and only `UI` and `SessionInput` are ALWAYS.
    I read this from `game/boss_room.tscn`; no test pauses during a timed fight.
- **The "real folder unchanged" check covers only the tests' runs.** An editor or game window opened during a suite
  writes its own logs and shader cache to the real folder, and the check would report that, correctly. No window
  was opened in this run.
- **The scratch `user://`** (`E:/7270/scratch-appdata/Godot/app_userdata/walker-magic/a10-save-tests/`) keeps the
  tests' last files. Each test clears its own folder before use.

## 2026-12-12, run 3: the rock fix, then the front door (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-3.txt`. Started from `e868a4379`. `git status` was clean for assignment-10.

### Start of run: everything, rerun

`bash scripts/run-all.sh logs/a10-run3/start` (APPDATA=E:/7270/scratch-appdata, set by the script): every line of
`logs/a10-run3/start/SUMMARY.txt` matches `logs/a10-run2/after-persistence/SUMMARY.txt` (the `#` lines aside). The
real `user://` held 86 files, byte-identical before and after. The committed logs the wrapper overwrote were restored.

### Part A commit

`326b8c5eb`: `E:/7270/a10/brief-revision-2.md` appended to CHANGE-BRIEF.md unchanged (mine).

### The rock fix: the plan, written before any code changed

**What I will change:** one place, `GreatWolf._line_of_sight()` in `features/boss/great_wolf.gd`.
- The ray against the world and the rock stays as it is.
- If that ray is clear, a second ray runs from the same eye to the same point, against the sight-blocker layer only
  (layer 6, the rock), with `hit_from_inside = true`.
- So an eye inside the rock is blocked by the rock. Nothing else changes.

**Why not just `hit_from_inside = true` on the one ray:** that also applies to the world layer. The wolf's body is
96 px wide, offset −16, and its eye is 58 px ahead of its feet. Facing the right wall (x 632–648), it can stand at
x ≥ 574 with its eye inside the wall. It would then be blind to everything there, which the one-ray change would add
and the brief did not ask for.

**One case it could make worse:**
- The wolf patrols through the rock, which blocks only sight; nothing collides with it. For about 56 px of its walk
  (about 1.2 s at 45 px/s), its eye is inside the rock.
- A player in the open on the side the wolf came from, behind it, was visible before the fix: the ray left the rock
  and met nothing. After the fix that player is invisible until the eye leaves the rock, so the wolf can ignore a
  player standing next to it for up to about 1.2 s.
- The same holds for a wolf chasing into the rock, if the player gets past it to the side it came from.

**A9 test at risk:** `test_boss_rules` R8 (`hit_behind_rock`, player 265 behind the rock, wolf 500).
- Its oracle ray is the Godot default, which sees from inside the rock.
- Its check `the-chase-lasts-until-r1-takes-over` asserts the telegraph starts within one tick of that oracle seeing
  the player within 160 px.
- If the fix makes it fail, I stop and ask (prompt step 5), and do not edit the test.

### The fix, applied: stopped, because an A9 assertion changes

The fix is in the working tree only (`features/boss/great_wolf.gd`: `SIGHT_BLOCKER_LAYER` and the second ray in
`_line_of_sight()`); nothing is committed. The commands:
`APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh <test> <rate>`, logs copied to `logs/a10-run3/fix-check/`.

| Suite | Result with the fix | Before |
|---|---|---|
| test_boss_rules 30 / 60 / 144 | 36 checks / **1 failure** each (exit 1) | 36 / 0 |
| test_boss_debug 30 / 60 / 144 | 20 / 0 | 20 / 0 |
| test_boss_entry 60, test_boss_structure 60 | 12 / 0, 12 / 0 | same |
| test_boss_pause 60, test_state_transitions 60 | 8 / 0, 17 / 0 | same |
| test_boss_hysteresis 60 (A10, mine) | 7 checks / **1 failure** (exit 1) | 7 / 0 |

- **A9, `R8 the-chase-lasts-until-r1-takes-over`**, the same at all three rates:
  `{"chase":["CHASE",38,52],"oracle_in_range_tick":69,"telegraph_tick":90}`.
  - The test's oracle ray uses the Godot default, so it "sees" from inside the rock at tick 69. The wolf no longer
    does, and telegraphs at 90.
  - The assertion is about the old behaviour itself. I did not edit the test.
- **A10, `test_boss_hysteresis` `the-player-moved-both-ways-inside-the-band`:**
  `{"highest":70.5,"lowest":60.25,"ticks_in_band":58,"ticks_moving_away":19,"ticks_moving_toward":5}`.
  - Its setup puts the wolf at x 380 facing left, eye at x 322, inside the rock. The first ticks therefore change, and
    the scripted walk no longer gets both directions inside the band.
  - Not investigated further.

**The audit with the fix** (`logs/a10-run3/fix-check/walker-magic-zhefan_audit_hide_after_hit_60fps.log`; the
audit itself is unchanged, and its own oracle still uses the default ray):
- hide_after_hit: `IDLE@0 x24, CHASE@24 x1, PATROL@25 x11, CHASE@36 x80, TELEGRAPH@116 x45, LUNGE@161 x24, RECOVER@185
  x40, IDLE@225 x1, TELEGRAPH@226 x45, LUNGE@271 x24, RECOVER@295 x5`. The wolf is hit at 36 and telegraphs at 116
  (was 96). The player ends at 1 HP.
- hit_from_hiding: `PATROL@0 x38, CHASE@38 x52, TELEGRAPH@90 x45, LUNGE@135 x24, RECOVER@159 x40, IDLE@199 x1,
  TELEGRAPH@200 x45, LUNGE@245 x24, RECOVER@269 x31`. The wolf is hit at 38 and telegraphs at 90 (was 70).
- at_160: unchanged.
- **Your original prediction still does not hold.** The wolf attacks the hidden player about 20 ticks later than
  before, but it attacks.
- **Why:** the rock blocks sight only, so the chasing wolf walks over it.
  - At tick 89 its feet are at x 328.5, its body (x 264.5–360.5) covers the whole rock (272–328), and its eye, 58 px
    ahead, is at x 270.5: past the rock, on the player's side.
  - From there it sees the player at 265 (63.5 px) and telegraphs.
  - So with the rock blocking only sight, a player behind the rock is not hidden from a wolf that has walked over it.
  - The rock-sight test as specified (no wind-up while hidden, then patrol) would fail with this fix alone.

**What I need from you before going on:** whether the A9 R8 assertion may change, and what should stop the wolf at
the rock, if anything. Part B (the front door) has not been started.

### Your decision (rock stops the wolf), applied: stopped again on a lunge assertion

Applied, in the working tree only:
- **`features/boss/great_wolf.gd`:** `ROCK_STOP_LAYER := 1 << 6` (layer 7), and `collision_mask` changed from
  `1 << 0` to `(1 << 0) | ROCK_STOP_LAYER`.
- **`game/boss_room.tscn`:** the Rock's `collision_layer` changed from 32 to 96.
- **`game/boss_room.gd`:** the constant `WOLF_STOP_LAYER` and the header comment.
- Nothing else masks layer 7, so the player and the small wolf are unchanged.

Logs are in `logs/a10-run3/rock-stop/`; the command is the same as above.

| Suite | Result |
|---|---|
| test_boss_rules 30 / 60 / 144 | 36 / **5 failures** each, the same 5 |
| test_boss_entry 60 | 12 / **1 failure** |
| test_boss_debug 30 / 60 / 144, test_boss_structure 60, test_boss_pause 60 | 20 / 0, 12 / 0, 8 / 0 |
| test_boss_hysteresis 60 | 7 / 0 (the rock now stops the wolf before its eye can enter it) |

The 6 failing A9 checks, with old and new values:
1. **R8 `chases-toward-the-player-without-line-of-sight`:** before, 30+ blind chase ticks, x falling every tick. Now
   `{"blind_chase_ticks":0,"x_from_to":[]}`. The wolf is never seen again, so the test's window (hit to first
   sighting) is empty.
2. **R8 `the-chase-lasts-until-r1-takes-over`:** before, telegraph within one tick of the oracle's sighting (tick
   69/70). Now `{"chase":["CHASE",38,162],"oracle_in_range_tick":-1,"telegraph_tick":-1}`. The wolf chases to the
   rock for the whole scenario and never telegraphs.
3. **R8 `r1-clears-the-hit-flag`:** now `{"hits":[38],"telegraph_tick":-1}`. There is no telegraph to clear it.
4. **R8 `standing-still-at-the-far-side-the-wolf-reaches-r1-alive`:** now
   `{"runs":"PATROL@0 x78, CHASE@78 x204, DEAD@282 x18","telegraph_tick":-1}`. The wolf is stopped at the rock and
   shot dead, never reaching R1.
5. **`-` `the-lunge-moves-and-costs-the-player-2-hp`** (walk_in, R1/R2/R5): before, `dx < -150` and the player loses
   2 HP. Now `{"dx":-45.75,"player_hp_before_after":[5,3]}`. The wolf lunges left into the rock, which stops it after
   45.75 px. The player still loses 2 HP. **This is a position assertion outside R8, so I stopped (your condition 2).**
6. **test_boss_entry `rock-is-a-sight-blocker-only`:** before, `layer == 32, mask == 0`. Now `{"layer":96,"mask":0}`.
   Not a position, HP or damage check.

**One alternative measured, then reverted:** the rock stops the wolf except during LUNGE
(`set_collision_mask_value(7, state != State.LUNGE)` before `move_and_slide()`). Logs are in
`logs/a10-run3/experiment-lunge-passes-rock/`.
- **test_boss_rules at 60 and 30:** only the 4 R8 checks fail; the lunge check passes.
- **At 144, one more failure:** `seeded-pause-same-run-twice {"identical":false}`. The "approach" scenario, played
  twice, is no longer identical. Not investigated. With the plain rock stop it passes at all three rates.
- **test_boss_debug at 60:** 20 / 0.
- **Audit:** hide_after_hit `IDLE@0 x24, CHASE@24 x1, PATROL@25 x11, CHASE@36 x180, PATROL@216 x84`; hit_from_hiding
  `PATROL@0 x38, CHASE@38 x180, PATROL@218 x82`; at_160 unchanged.
  - Your original prediction holds there: the wolf stands at the rock without attacking for the 180 ticks, then
    patrols.
  - With the plain rock stop, the audit shows the same: `logs/a10-run3/rock-stop/`.
- The working tree holds the plain rock stop, not this alternative.

### The A8 portraits (found read-only, nothing copied yet)

`git ls-tree -r --full-tree --name-only zhefan-z/assignment-8` (the same commit, `1020be792`, as
`origin/zhefan-z/assignment-8`) lists:
- `fall-2026/zhefan-z/assignment-8/pitch/art/witch_expressions.png`: 2048×2048, a 2×2 sheet: curious, determined,
  laughing, displeased. It is not byte-identical to the sheet on this branch.
- `.../pitch/art/witch_fullbody_talk.png`, `witch_fullbody_smile.png`, `wolf_snarl.png` and `wolf_calm.png`: each
  1792×2388.
- All five are RGB with no alpha channel, on a flat green background.
- I extracted them with `git show <branch>:<path>` to my scratchpad, outside the repository, only to look at them.

### Your decisions, applied: the plain rock stop

Your answers: the rock stops only the great wolf's body, including its lunge (the plain version); six A9 assertions
may be rewritten to the new behaviour; the commits come in this order: the fix, then the A9 changes, then revision 3.

**Final fix (commit 1):**
- `features/boss/great_wolf.gd`: `SIGHT_BLOCKER_LAYER` and the second sight ray (revision 2). Also `ROCK_STOP_LAYER`
  (layer 7) in the great wolf's `collision_mask`.
- `game/boss_room.tscn`: the Rock's layer goes from 32 to 96.
- `game/boss_room.gd`: `WOLF_STOP_LAYER` and the header.
- The player (mask 1) and the small wolf (`features/wolf/`, unchanged) do not collide with layer 7.

**`tests/test_boss_rock_sight.gd`** (new; input only; reads `ai_state`, `ai_hp`, positions and the player's HP):
- Two scenarios, 6 checks each, at 30, 60 and 144:
  - hide_after_hit: player 340, wolf 560, cast at tick 2, then A until x ≤ 250 and stay;
  - hit_from_hiding: player 265, wolf 500, cast at tick 4.
- The checks: the hit starts a chase; the player hides (body wholly left of the rock, x ≤ 265) and stays; no
  TELEGRAPH or LUNGE while hidden; the rock stops the wolf (body left edge ≥ 328); the player is not hurt; PATROL
  comes exactly `PROVOKED_TICKS` (180) after the hit.
- **12 checks / 0 failures** at 30, 60 and 144. At 60: hit at 36, CHASE x180, PATROL at 216; and hit at 38, CHASE
  x180, PATROL at 218. The wolf stops at x 392.01 and 392.0.
- **Mutation** (the Rock's layer set back to 32, so no layer 7): **12 checks / 8 failures**
  (`logs/a10-run3/mutation-rock-without-layer-7_60fps.log`). The wolf walks over the rock, telegraphs at 116 and 90,
  and the player ends at 1 HP. Restored to 96.
- **Not exercised:** in both scenarios the wolf is right of the rock, where the rock stops it before its eye can enter
  it. So this test does not reach the sight-from-inside ray (revision 2). That ray matters for a wolf left of the rock
  facing right: its eye is 58 px ahead, its body only 32 px. No test covers that side.

**`tests/test_boss_hysteresis.gd`** (your condition 3):
- The setup moved 40 px right: wolf 380 → 420, player 520 → 560. At 380 the wolf's body (x 316–412) overlapped the
  rock and its eye (x 322) started inside it.
- The header says why, and notes that revision 2 accepts the fixture; the fixture's explanation was already there.
- **Count unchanged: 7 / 0** at 30, 60 and 144, with the same numbers as before (hold at tick 54, 57.5 px; band 60.0–71.75).

**Save tests (my run-2 A10 tests; recipes renamed by role in `tests/save_fight.gd`):**
- The rock changed both fights' times. "far" (player 60) used to fall at tick 242; the rock now stops the wolf and it
  is shot there, at 282. "ten" (player 265, behind the rock) used to fall at 247, now at 235. So the two swapped
  places.
- The recipes are now "fast" (the old "ten", 235, 3.92 s) and "slow" (the old "far", 282, 4.70 s). The expected HUD
  times changed from 4.03 to 3.92 and from 4.12 to 4.70 s in `test_save_roundtrip`, `_missing`, `_corrupt`, `_newer`,
  `_unwritable` and `_isolation`.
- No check was removed and no count changed: 7, 5, 15, 10, 7 and 7 (6 alone).

**`scripts/run-all.sh`:**
- Runs `test_boss_rock_sight` at 30, 60 and 144.
- Runs the Part B tests (`test_save_pause_time`, `test_title_menu`, `test_pause_menu`, `test_story_scenes`,
  `test_end_screen`, `test_gallery`, `test_session`) at 60 if present.
- A missing test is skipped.

**The audit, rerun unchanged with the final fix** (`logs/a10-run3/audit_hide_after_hit_rock-stops-wolf_60fps.log`):
- hide_after_hit: `IDLE@0 x24, CHASE@24 x1, PATROL@25 x11, CHASE@36 x180, PATROL@216 x84`.
- hit_from_hiding: `PATROL@0 x38, CHASE@38 x180, PATROL@218 x82`.
- at_160: unchanged (`TELEGRAPH@0 x45, LUNGE@45 x24, RECOVER@69 x40, IDLE@109 x1, PATROL@110 x190`).
- **Your original prediction now holds:** after the hit, the wolf stands at the rock without attacking for the 180
  ticks, then patrols.
- All the audit outputs are kept:
  - `logs/a10-run2/audit_hide_after_hit_before-hysteresis_60fps.log` (A9 code);
  - `logs/a10-run2/after-element/walker-magic-zhefan_audit_hide_after_hit_60fps.log` (hysteresis);
  - `logs/a10-run3/fix-check/…audit…` (sight from inside only);
  - `logs/a10-run3/rock-stop/…audit…` (the first rock stop);
  - `logs/a10-run3/experiment-lunge-passes-rock/…audit…`;
  - the final one above.

**Finding, recorded: the lunge-passes-the-rock experiment** (measured, reverted, not used):
- The rock stopped the wolf except during LUNGE (`set_collision_mask_value(7, state != State.LUNGE)` before
  `move_and_slide()`).
- `test_boss_rules` failed only the 4 R8 checks at 30 and 60. At 144 it also failed
  `seeded-pause-same-run-twice {"identical":false,"idle_pause_ticks":24}`: the "approach" scenario, played twice in
  one process with the same seed, gave different rows. It passes at all three rates with the plain rock stop.
- **Unexplained:** I did not find the cause. A guess, not tested: changing the mask in the middle of a run leaves
  physics contact state that depends on what happened before.
- Logs: `logs/a10-run3/experiment-lunge-passes-rock/`.

**A design consequence for you to look at in play:** `far_shooter` is A9's 2026-12-08 playtest rule, "the far side is
no refuge". It no longer holds. From x 60, the rock now stops the wolf at x 392, and the player shoots it dead (tick
282) without being hurt. You approved this change, along with the other R8 checks; it reverses that playtest's fix.

**At commit 1** (the fix, before the A9 rewrites), `test_boss_rules` is 36 / 5 failures at each rate and
`test_boss_entry` 12 / 1, as listed in the section above. Commit 2 rewrites those six checks.

### The six A9 assertion changes (approved by you; commit 2)

Each check is rewritten to the new behaviour; none is deleted. The counts stay `test_boss_rules` 36 and
`test_boss_entry` 12. The "new" values are from `logs/a10-run3/after-rock/` at 60; 30 and 144 are the same.

| # | Test, old id → new id | Old assertion | New assertion (observed) |
|---|---|---|---|
| 1 | rules R8 `chases-toward-the-player-without-line-of-sight` → `chases-toward-the-player-without-line-of-sight-until-the-rock-stops-it` | 30+ blind ticks, CHASE, facing left, x falling every tick, up to the oracle's first sighting | from the hit, CHASE, facing left, x falling every tick until the rock stops it (body left edge within 1 px of x 328), never seen (29 ticks, x 468.75 → 392.0, stopped at tick 67) |
| 2 | rules R8 `the-chase-lasts-until-r1-takes-over` → `the-rock-holds-the-chase-and-r1-never-takes-over` | CHASE until TELEGRAPH, within one tick of the oracle's sighting within 160 px | CHASE from the hit to the scenario's end, held at the rock, no TELEGRAPH, never seen (`CHASE@38 x162`) |
| 3 | rules R8 `r1-clears-the-hit-flag` → `without-r1-the-hit-flag-stays-set-through-the-chase` | `was_hit` set through the TELEGRAPH tick, cleared after | one hit; `was_hit` set on every tick of the chase, which ends within 180 ticks (162) |
| 4 | rules R8 `standing-still-at-the-far-side-the-wolf-reaches-r1-alive` → `standing-still-at-the-far-side-the-rock-stops-the-wolf-and-it-falls` | from more than 400 px, the wolf reaches TELEGRAPH within 160 px with HP left, within 150 ticks of the first hit | no TELEGRAPH; the body's left edge never passes x 328; DEAD after the first hit; the player unhurt (`PATROL@0 x78, CHASE@78 x204, DEAD@282 x18`, HP 5 → 5) |
| 5 | rules `-` `the-lunge-moves-and-costs-the-player-2-hp` → `the-lunge-is-stopped-by-the-rock-and-costs-the-player-2-hp` | walk_in: lunge dx < −150 px and the player loses 2 HP | walk_in: dx < 0, ending with the body's left edge within 1 px of the rock (x 328), and the player loses 2 HP (dx −45.75, edge 328.0, HP 5 → 3) |
| 6 | entry `rock-is-a-sight-blocker-only` → `rock-blocks-sight-and-only-the-great-wolfs-body` | Rock layer == 32 (sight only), mask 0 | Rock layer == 96 (sight 32 + great-wolf stop 64), mask 0; the player's mask has no 64; the great wolf's has it (observed: layer 96, mask 0, player mask 1, great wolf mask 65) |

- Constants added to the tests: `ROCK_RIGHT := 328.0` and `ROCK_STOP_EDGE := 64.0` in `test_boss_rules`;
  `WOLF_STOP_LAYER := 1 << 6` in `test_boss_entry`. Each rewritten check has a comment saying what it was.
- Two of my own choices while rewriting:
  - The "where the wolf stops" rule is "the first tick x stops falling". The body settles from 392.0 to 392.01
    against the rock.
  - Check 1 has no fixed minimum length. A9's "at least 30 ticks" would fail at 29, because the chase from x 500 now
    reaches the rock in 29. Instead the check asserts movement on every tick until the stop.
- **Whole suite after commits 1 and 2:** `bash scripts/run-all.sh logs/a10-run3/after-rock`.
  - Every line matches `logs/a10-run3/start/SUMMARY.txt`; `test_boss_rules` is back to 36 / 0 at each rate.
  - Plus `test_boss_rock_sight` 12 / 0 at 30, 60 and 144.
  - The real `user://` was byte-identical (86 files).

### Part B: the front door (prompt-3 steps 6 to 13)

**Files.**
- New, game:
  - `game/title.gd`, `game/title.tscn`: the title screen, now the main scene.
  - `game/session.gd`: `Session`, one game started from Start. It uses static variables and no autoload.
  - `ui/story.gd`: `StoryScene`.
  - `ui/pause_menu.gd`: `PauseMenu`.
  - `ui/menu_style.gd`: `MenuStyle`, the menus' look in the HUD's style: the default font, pale text with a dark
    outline, the gold of the palette for focus.
  - `game/end_screen.gd`, `game/end_screen.tscn`.
  - `game/gallery.gd`, `game/gallery.tscn`.
  - The `.uid` file for each of these scripts.
- New, portraits: `assets/portraits/*.png` (6, with their `.import` files), `assets/portraits/SOURCES.md`,
  `tools/key_portraits.gd`.
- Changed:
  - `game/main.gd`, `game/boss_room.gd`: the pause menu, and Restart / Title / Quit. The boss room also opens the
    before and after scenes and goes on to the end screen.
  - `features/save/best_time.gd`: `peek()`, so the title can show the best without setting the path.
  - `project.godot`: the main scene and the input map (below).
- New tests: `tests/front_door.gd` (a shared helper) and seven `test_*.gd`, below.
- `scripts/run-all.sh`: unchanged in Part B. Commit 1 already listed these tests, each guarded by "if the file
  exists".

**`project.godot`.**
- `run/main_scene`: `res://game/main.tscn` → `res://game/title.tscn`.
- **The input map before:** `project.godot` had no `[input]` section, so the engine's defaults applied. Probed in this
  run (Godot 4.7.2):
  - `ui_accept` = Enter, Kp Enter, **Space**.
  - `ui_select` = Joypad Y, Space.
  - `ui_up` and `ui_down` = the arrows and joypad only.
  - `ui_cancel` = Escape.
- **What I changed:** a new `[input]` section, written by Godot's own `ProjectSettings.save_custom` and pasted in. It
  overrides three actions:
  - `ui_accept` = Enter and Kp Enter only (Space removed);
  - `ui_up` = the defaults plus physical W;
  - `ui_down` = the defaults plus physical S.
- Not changed:
  - `ui_select` still has Space. Buttons do not react to `ui_select`, and no menu uses it.
  - The game's own actions are still defined in code (`game/controls.gd`).
  - Esc is both `pause` and `ui_cancel`.
- Checked: `test_title_menu`, `test_pause_menu` and `test_end_screen` each assert that Space activates nothing. With
  `ui_accept` back to the default, all three fail (mutation 1 below).

**How it fits together.**
- **Title.**
  - Start calls `Session.start()` and sets `BestTime.path = save_path`, which is `user://best_time.json` unless a test
    set it before the scene entered the tree. Then the opening scene, then level 1.
  - No other code sets the real save path.
  - The title shows the best time with `BestTime.peek()`, which reads only. Entering the title calls `Session.end()`.
- **Level 1 → boss room:** Enter on CLEARED, as in A9.
- **Story scenes (`StoryScene`).**
  - In the boss room, the before scene opens in `_ready` when `Session.first_time("before")`, so once per game. A
    Restart does not replay it.
  - The after scene opens `AFTER_STORY_DELAY` = 60 ticks after the wolf falls (my choice: 1 s to see the fall). It
    opens only in a game started from Start; a room a test loads directly behaves exactly as before.
  - A scene pauses the whole tree and swallows every key and click.
  - **One addition I made after a probe:** the key or click that closes a scene must not also act in the game.
    `Input.is_action_just_pressed()` stays true for the tick the event arrived in, so a closing Space made the witch
    jump (mutation 2: y 312 to 324). So `_close()` hides the box at once, keeps swallowing input, and unpauses two
    physics ticks later.
- **Pause menu.**
  - Added under `UI` in `_ready`, not in the scene files, so no node path changes.
  - Opened and closed by the existing `toggle_pause()`. Focus on Resume when it opens; focus is released when it
    closes.
  - Restart: `reload_current_scene()`. Title: the title screen. Quit: `get_tree().quit()`; in `test_mode` it only sets
    `quit_requested`.
- **End screen:** reads `Session.last_result`, which is the boss room's `BestTime.record()` result.
- **Gallery:**
  - `RockCollider`: a `StaticBody3D` with a 1 × 0.7 × 0.8 box at (−1.2, 0.35, 0), the rock's measured AABB.
  - `MageBody`: a `CharacterBody3D` with no gravity and a 0.5 × 1.4 × 0.4 box. The A3 room's `Sprite3D` mage is
    reparented under it at runtime; the A3 scene file is not edited.
  - Walks with move_left / move_right (A/D, arrows), left limit x −3.4. Esc returns to the title.

**Portraits: which went where.** Sources, blob ids, crops and the bake command are in `assets/portraits/SOURCES.md`.
All come from `zhefan-z/assignment-8:fall-2026/zhefan-z/assignment-8/pitch/art/` (Gemini).
- Title: `witch_title` (from `witch_fullbody_smile.png`).
- Opening: `witch_curious` (`witch_expressions.png`, top row, 1st).
- Before: `wolf_snarl` (`wolf_snarl.png`), then `witch_determined` (expressions, top row, 2nd).
- After: `wolf_calm` (`wolf_calm.png`), then `witch_victorious` (expressions, bottom row, 1st).
- End screen: `witch_victorious`.
- Unused: `witch_fullbody_talk.png`.
- The title's credits line says "Witch and wolf portraits: AI-generated (Gemini), Zhefan Zhang".
- Rerunning the bake reproduced all six SHA-256s.

**The story lines: drafted by Claude Code, for you to change** (`ui/story.gd`, `SCENES`):

| Scene | Speaker (portrait) | Line |
|---|---|---|
| opening | Witch (witch_curious) | Paw prints in the frost... and a warm light, far below. |
| opening | Witch (witch_curious) | Whoever lit it, I want to meet them. |
| before | Great Wolf (wolf_snarl) | Grrr... Turn back, little flame. This cave is mine. |
| before | Witch (witch_determined) | Not until I see what you are guarding. |
| after | Great Wolf (wolf_calm) | ...Your fire burns brighter than my teeth. Go on. |
| after | Witch (witch_victorious) | Thank you. I will keep it burning. |

**The level 1 route, input only.** The prompt said to stop if level 1 could not be played by input alone; a scratch
probe found it can:
- hold D;
- at x ≥ 500, hold Space until x ≥ 540. A one-tick Space is a cut jump and falls into the pit; a jump from x 470 or
  490 also fell in;
- past x 640 on the floor, release D;
- aim at the small wolf and click every 20 ticks until its HP is 0;
- hold D to the exit. CLEARED on level tick 730 or 731, player HP 5.

The probes were deleted. The route is `route_level_1()` in `tests/front_door.gd`.

**The tests** (all at 60; input only through `Input.parse_input_event`). Each reads only the focus owner, the current
scene, label, HUD and story text, positions, the great wolf's getters and the save file at the test's path. Each runs
from this folder as `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh <test>.gd 60`.

| Test | Checks | What |
|---|---|---|
| `test_title_menu` | 13 / 0 | focus on Start; Down/Up and S/W move and stop at the ends; Left/Right nothing; Space nothing (on Start and on Quit); best shown from a scratch file, none without one; Enter on Quit says "Goodbye." (test_mode); Enter on Start: the opening scene, then level 1; Enter on 3D Gallery: the gallery |
| `test_pause_menu` | 11 / 0 | boss room: Esc opens with focus on Resume and PAUSED; focus moves and stops; Space nothing; frozen (state, HP, positions, room tick); Enter on Resume and Esc again resume; Restart reloads (new instance, HP 10, x 60 and about 500); Title goes to the title, focus on Start. Level 1: Esc while walking freezes her; Restart reloads level 1 |
| `test_story_scenes` | 10 / 0 | the opening on Start (witch_curious); Esc skips to level 1; before when the boss room starts (wolf_snarl, then witch_determined); D held for 90 frames and a mouse move: nothing moves, room tick 0; the closing Space does not jump; the fight still 282 ticks, "Time 4.70 s"; after on room tick 342 (wolf_calm, then witch_victorious), nothing moves; Esc skips to the end screen |
| `test_end_screen` | 7 / 0 | no file: Time 4.70 s, Best 4.70 s, NEW BEST, file 282; focus on the button; Space nothing; Enter to the title, focus on Start; a best of 100 on disk: Best 1.67 s, no NEW BEST, file unchanged; a version 2 file: Best -, no NEW BEST, file unchanged |
| `test_gallery` | 5 / 0 | Down and Enter on the title: the gallery, mage at x −2.5; D: she stops at x −1.95 (the rock's left face −1.7 minus her half-width 0.25) from frame 20; A: to −3.4; the right arrow: the rock again; Esc: the title, focus on Start |
| `test_save_pause_time` | 5 / 0 | the slow fight unpaused: 282 ticks, file 282, "Time 4.70 s"; paused 45 ticks at room tick 110: 282 and 4.70 s, with 45 more wall-clock ticks; paused 90 ticks at room tick 210: 282 and 4.70 s |
| `test_session` | 9 / 0 | the main scene is the title; focus on Start; no best; Enter, opening (two keys), level 1 by input, CLEARED, Enter, before (two keys), the fight (282), after (two keys), the end screen (4.70, 4.70, NEW BEST), Enter, the title shows "Best time 4.70 s"; `user://best_time.json` is `{"version":1,"best_ticks":282}` at `E:/7270/scratch-appdata/Godot/app_userdata/walker-magic/best_time.json`, no tmp; the real `user://` is byte-identical (86 files) |

**What the tests set up (fixtures, not play):**
- `test_title_menu`, `test_story_scenes`, `test_end_screen` and `test_gallery` make a title instance themselves and set
  its `save_path` (a scratch file, or "" so nothing saves) and `test_mode` (so Quit does not end the run) before it
  enters the tree.
- `test_story_scenes` and `test_end_screen` load the boss room with `change_scene_to_file` once level 1 starts, instead
  of walking level 1; `test_session` walks it.
- `test_title_menu` loads the title again with `change_scene_to_file` before its Gallery part.
- `test_save_pause_time` sets `BestTime.path` to a scratch file, as the run-2 save tests do.
- `test_pause_menu` does not press Quit: in play it ends the game. That is a play check.

**A deviation from CLAUDE.md, at your request (prompt-3 step 12):**
- `test_session` lets Start set the real save path `user://best_time.json`. CLAUDE.md says a saving test never uses it.
- With the backstop on, that file is `E:/7270/scratch-appdata/...`. The test fails at once, playing nothing, if
  `user://` is the real folder.
- It removes the scratch `best_time.json` (and `.tmp`, `.corrupt.json`) before and after.

**Two test mistakes of mine, fixed (not game changes):**
- `test_story_scenes` first sent a click while the before scene's last line was open; that click closed it.
- `test_save_pause_time` first paused on room tick 200, the click release of the cast at 196; the button stayed held
  and a cast was lost, so the wolf fell on 306.
- Also, in `test_end_screen` my first expectation for the newer-version file ("NEW BEST (not saved)") was wrong. The
  committed run-2 rule records nothing and shows no best, as `test_save_newer` asserts on the HUD; the test now
  asserts that.

**Mutations** (each run, then restored; SHA-256 of the three files checked after). Logs are in
`logs/a10-run3/front-door-mutations/`.
1. Space back in `ui_accept` (the `[input]` override removed):
   - `test_title_menu` fails `space-activates-nothing-on-start` (the opening scene opened);
   - `test_pause_menu` is 11 / 2 (Space resumed);
   - `test_end_screen` is 7 / 1 (Space went to the title).
2. The story scene unpauses on the closing tick: `test_story_scenes` is 10 / 1,
   `any-key-closes-the-last-line-and-space-does-not-jump` (y 312.4 to 323.7).
3. The gallery's rock collider disabled: `test_gallery` is 5 / 2. She walks on to x 1.5.

**Everything, rerun** (`bash scripts/run-all.sh logs/a10-run3/after-front-door`, `SUMMARY.txt`):
- Every earlier line equals `logs/a10-run3/after-rock/SUMMARY.txt`, the same count with 0 failures, and 0 wrapper
  error lines everywhere. The 13 baseline suites, the A9 and A10 boss suites at 30, 60 and 144, the five save tests,
  `test_save_isolation` 7 / 0 and the teach checks: solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1 on assertions, no
  SCRIPT ERROR.
- Added: `test_save_pause_time` 5/0, `test_title_menu` 13/0, `test_pause_menu` 11/0, `test_story_scenes` 10/0,
  `test_end_screen` 7/0, `test_gallery` 5/0, `test_session` 9/0.
- The real `user://`: 86 files, byte-identical before and after.
- The committed top-level logs were restored from git afterwards, and the new tests' top-level logs removed; the run's
  logs are in `logs/a10-run3/after-front-door/`.
- `git diff --stat walker-magic-zhefan/shaders/`: empty.

**What the next task may rely on:**
- The title is the main scene.
- Only Start sets the real save path.
- `Session.active` is false in every scene a test loads directly, so those scenes behave as in run 2.
- Menus: Enter activates, Space never does, the arrows and W/S move focus, Esc goes back or resumes.
- `tests/front_door.gd` drives a whole game by input, and is deterministic at 60.

**Unverified:**
- Nothing in Part B has been seen or played by a person: layout, font sizes, the portraits' keyed edges, the dialogue
  box, and whether the text fits at 640 × 360.
- Only 60 fps was run for the front-door tests. The prompt asked for 60 unless timing needed more; the pause-time
  rule is a count of room ticks, and the boss pause test already covers 30 and 144.
- Quit really quitting, the window, mouse hover on the menus (Buttons also react to the mouse; not tested), and the
  joypad.
- Esc on the CLEARED or FAILED screens with the new menu: read from the code only (`toggle_pause` returns early
  there), not tested.
- The end screen does not show the save warning; the boss room's HUD shows it before the after scene.

**Your play checks:**
1. The title: the portrait over the cave, the credits line, focus on Start. Arrows and W/S move; Space does nothing;
   Enter selects.
2. The opening scene: the lines and portrait; any key advances; Esc skips.
3. Level 1 and the pause menu by keyboard: Esc opens it with focus on Resume; Resume, Restart, Title, Quit; Esc again
   resumes.
4. A full fight: the before scene, then the fight, then the after scene 1 s after the fall, then the end screen (time,
   best, NEW BEST). Enter returns to the title.
5. Quit and relaunch: the title shows the best time from `%APPDATA%\Godot\app_userdata\walker-magic\best_time.json`.
   That is your real folder, written by your play, not by an agent.
6. The 3D Gallery: walk into the rock and stop; Esc returns to the title.
7. The portraits' edges (green leaves on the staff), and whether the story lines read well. They are mine to draft
   and yours to change.
8. The rock: the far side is no refuge any more (above). Does the fight still feel right?

## 2026-12-12, run 4: playtest decisions, the boss-room fireball interval, the HD-2D cave, the wolf run cycle (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-4.txt`. Started from `ac3c54496`; `git status` was clean for assignment-10.

### Start of run

`bash scripts/run-all.sh logs/a10-run4/start` (APPDATA=E:/7270/scratch-appdata, set by the script):
- every line of `logs/a10-run4/start/SUMMARY.txt` equals `logs/a10-run3/after-front-door/SUMMARY.txt`;
- the real `user://` held 87 files (86 in run 3: the human's play added one), byte-identical before and after.

### Commits (none pushed)

| Commit | What | Writer |
|---|---|---|
| `e70b6a762` | `PLAYTEST-2026-12-12.md`, the prompt's text unchanged | mine, recorded by claude.ai |
| `83c66cfaf` | CHANGE-BRIEF revision 4, the prompt's text appended unchanged | mine |
| `8cfb1847a` | boss-room fireball interval, ready cue, `test_boss_cooldown`, `audit_hide_and_shoot` | agent |
| `cb9e651ab` | boss-room test expectations for the doubled interval | mine, approved; committed by Claude Code |
| `45e4b4352` | 3D Gallery entry line, `test_gallery` 5 → 6 | agent |
| `99576a30e` | the cave backdrop, the rock from rock.glb, screenshots, contrast, frame time | agent |
| (this one) | HANDOFF and the run-cycle logs; the run cycle itself is **not committed** | agent |

### Part B: the fireball interval (boss room only)

**Where it was.**
- `Tuning.CAST_COOLDOWN` = 0.35 s (`features/player/tuning.gd:13`).
- `player.gd` set `_cast_cooldown` to it on each cast and counted it down by `delta` every physics tick. A cast fires
  only on a just-pressed click with the cooldown at 0 and no knockback.
- Physics runs at 60 Hz at every frame rate, so 0.35 s = 21 ticks. A click needs a press and a release, so the fastest
  clicking (a press every 2 ticks) cast every 22 ticks.

**Now.**
- `player.gd`: new `cast_cooldown_time` (default `Tuning.CAST_COOLDOWN`), set on each cast. Two read-only getters:
  - `cast_ready`: repeats the next tick's arithmetic, so it is true exactly when a click arriving now casts;
  - `cast_charge`: how far the cooldown has run, 0 to 1.
- `game/boss_room.gd`: `BOSS_CAST_COOLDOWN = 2 × Tuning.CAST_COOLDOWN = 0.70 s = 42 ticks`, set on the player in
  `_ready`.
- Level 1 is untouched. `tuning.gd` is unchanged.

**The ready cue** (`ui/cast_ready_cue.gd`, added by the boss room under the player, so `player.tscn` and level 1 have
none):
- above the hat, a 5 × 7 px flame (pale gold core, pulsing orange rim, dark outline) when a click would cast;
- otherwise a 12 × 2 px bar filling with the cooldown.
- Code-drawn, no new art, no sound.

**"Holding attack".** A held button casts once: the cast reads just-pressed (the A6 SFX-CAST guard), and I did not
change that. So the playtest's "holding attack" can only have been fast clicking. `test_boss_cooldown` tests fast
clicking and also asserts that a held button casts once.

**`test_boss_cooldown.gd`**: 9 / 0 at 30, 60 and 144.
- Fast clicks in the boss room cast every 42 ticks (0.70 s) at 60 and 144, and every 44 at 30, where a press arrives
  only every 4 ticks.
- For every press, it cast on its tick exactly when the cue showed ready the tick before.
- Between casts, the cue turns ready 41 ticks after a cast.
- Knocked back (open floor, hurt on tick 160): the cue is not ready for 17 ticks, and no click casts.
- Level 1: every 22 ticks (24 at 30); no cue.
- It reads the cue's `shows_ready` and the player's `cast_fired` signal. That is beyond the A10 list of what tests read;
  the header says why.
- Mutation (the room does not set the interval): 9 / 2, `logs/a10-run4/mutations/`.

**Assertions whose expectations changed** (commit `cb9e651ab`, old → new; nothing deleted). Every recipe that clicked
every 24 ticks lost every other click, so the wolf never fell.
- `tests/save_fight.gd`:
  - "slow": 12 casts every 24 ticks → 20 every 48; DEAD tick 282 → 498.
  - "fast": 14 / 24 → 20 / 48; DEAD tick 235 → 451.
  - `MAX_TICKS` 420 → 1000.
- `tests/front_door.gd` `fight_slow`: 12 / 24 → 20 / 48; DEAD on room tick 282 → 498.
- `test_boss_rules`, the checks unchanged:
  - `ten_hits`: 14 / 24 and 360 ticks long → 20 / 48 and 520 long. Hit ticks `38,53,68,91,115,139,163,187,211,235`
    → `38,68,115,163,211,259,307,355,403,451`.
  - `far_shooter`: 12 / 24 and 300 long → 20 / 48 and 560 long. DEAD 282 → 498; player HP 5 → 5 both times.
- Expected text and file contents:
  - In `test_save_roundtrip`, `_missing`, `_corrupt`, `_unwritable`, `_isolation`, `_pause_time`,
    `test_story_scenes`, `test_end_screen` and `test_session`:
    - 282 → 498 and 235 → 451;
    - "4.70 s" → "8.30 s" and "3.92 s" → "7.52 s".
  - One check id: `unpaused-fight-282-ticks-4-70-s` → `unpaused-fight-498-ticks-8-30-s`.
  - The after scene now opens on room tick 498 + 60.
- **Unchanged but worth knowing:** `test_boss_rules` `still_in_range` still clicks every 24 ticks and still passes.
  Fewer of its clicks now cast: the wolf's HP when the player is hurt is 5 → 7.

**The audit** (`audit/audit_hide_and_shoot.gd`, new: the player never moves and clicks as fast as possible).
Before: `logs/a10-run4/audit-before/`. After: `logs/a10-run4/after-interval-rewritten/`. At 60 and 144 (identical):

| Scenario | Before (0.35 s) | After (0.70 s) |
|---|---|---|
| far side of the rock (player 60, wolf 500) | DEAD tick 258 (4.30 s), 12 casts, player HP 5 | DEAD 438 (7.30 s), 11 casts, HP 5 |
| behind the rock (265) | 211 (3.52 s), 10 casts, HP 5 | 391 (6.52 s), 10 casts, HP 5 |
| open floor (360, wolf 560; control) | 203 (3.38 s), HP 3 | 405 (6.75 s), HP 1 |

At 30 fps, clicks arrive every 4 ticks: before 276 / 229 / 233, after 456 / 409 / 423, player HP the same as at 60.
- **Hiding behind the rock and shooting still wins, unhurt**, in 391 ticks instead of 211 (the far side: 438 instead
  of 258).
- The doubled interval makes the fight slower, not riskier, from behind the rock. In the open it costs 4 HP instead
  of 2.
- The refuge comes from revision 3 (the rock stops the wolf's body, its lunge included), not from the interval.
- `audit_hide_after_hit` (run 3's audit) is unchanged in every run.

**Gallery** (`45e4b4352`):
- A line under the heading: "The game's 3D assets from Assignment 3, with real 3D collision: walk into the rock."
- `info_text()` returns it.
- `test_gallery` has 6 checks (was 5); the new check reads that line.

### Part C: the HD-2D cave and the rock (boss room)

**The backdrop** (`effects/cave_backdrop.tscn`, written once by `tools/make_cave_backdrop.py`, seed 7270; script
`effects/cave_backdrop.gd`):
- **Rendering:** a Node3D in the boss room, rendered by the root viewport behind the 2D canvas, at 640 × 360 like
  the sprites.
- **Scale:** 1 unit = 32 px at the gameplay plane z = 0. The floor's top (y 0) is the 2D floor's top (y 327).
- **Camera:** fov 40, at y 4.594, z 15.455, looking straight down −z. It follows 0.35 of the player's x offset from
  the room centre, eased, for parallax.
- **Geometry:** a floor, a back wall and 74 low-poly rocks (BoxMesh/PrismMesh) for the wall, ceiling, pillars and
  floor.
- **Zhefan's A3 assets:** the rock (×2.4), the chest (×1.8) and three crystals, each from its `.glb`.
- **Lights:** two torches (an emissive flame and a warm OmniLight3D each), a crystal glow, and a cold
  DirectionalLight3D with shadows.
- **Atmosphere:** fog (density 0.035), glow, and far depth of field (from 4 units behind the gameplay plane, amount
  0.035).
- **While it shows:** it hides `Backdrop`, `Level/Floor/Box`, `Level/WallLeft/Box` and `Level/WallRight/Box`; only
  their `visible` changes. `-- --no-backdrop` turns it off.
- **Tuning:** one pass after the first screenshots. Ambient 0.55 → 0.3, darker fog, blur 0.06 → 0.035; it raised the
  mage's contrast from 2.09 to 2.62.

**The rock: my choice, and why.**
- **What:** a pixel sprite rendered live from the `.glb`. `Level/Rock/Look` is a Sprite2D showing a 56 × 100 SubViewport
  with its own 3D world: an orthographic camera, `rock.glb`, a cold and a warm light. `Level/Rock/Box` is hidden.
- **Why not the 3D rock inside the backdrop:** the backdrop's camera moves for parallax, so a rock there would drift
  off its collider.
- **Why not a PNG baked once:** that needs a render I can make only in a window; a live SubViewport gives the same
  result with no file.
- **Fitting it to the collider:**
  - the rock's bounds, probed headless: x −0.5..0.5, y 0..0.7, z −0.4..0.4;
  - turned 90° about z and scaled 0.8 across, they become 0.56 × 1.0, centred; the camera sees 1.0 tall and 0.56 wide;
  - the stretch is 0.8 across. Upright, it would have needed 0.56 across and 1.43 tall.
- **Measured in a window:** the drawn rock differs from the frame without it inside exactly x 272–328, y 227–327,
  the collider's rectangle (3838 of 5600 px).
- The body, shape and layers are unchanged.

**Node paths:** none removed. Added: `CaveBackdrop`, `Level/Rock/Look`, and `Level/Rock/Look/View` with its
`WorldEnvironment`, `Camera`, `Model`, `ColdLight`, `WarmLight`.

**Windows opened this run.** Each was started by me with `--quit-after` and a 90 s timeout, closed itself, and exited 0.
Logs are in `logs/a10-run4/window/`. The device in every log: Vulkan 1.4.351, Forward+, NVIDIA GeForce RTX 5060
Laptop GPU.
- 07:40:26–07:40:31: boss shots, the first look; these files were overwritten.
- 07:41:39–07:41:42: level 1 shots, the contrast baseline.
- 07:42:26–07:42:30: boss shots after tuning; also overwritten.
- 07:42:56–07:43:03: boss shots with the backdrop, then without it (the final files).
- 07:43:09–07:43:48: four frame-time runs, alternating on and off.

**Screenshots** (`screenshots/`, 640 × 360 plus `@2x`):
- `boss_{start,telegraph_red,fireball,stagger,telegraph_gold,lunge}.png` with the backdrop;
- `flat_boss_*` without it;
- `level1_a7*`;
- the `_no_player`, `_no_wolf` and `_no_rock` frames are for the measurements.

**Contrast.** Method: `tools/measure_contrast.py`, WCAG ratio of a sprite's pixels to the cave behind them, in the
gold telegraph frame. A7's 3.07 recorded no pixel method, so these numbers are not comparable to it; level 1 measured
the same way is the baseline.

| | mage mean | robe (brown pixels) | wolf body | gold telegraph line |
|---|---|---|---|---|
| boss room, backdrop | 2.62 | 1.86 | 3.90 | 2.58 |
| boss room, flat grey (before) | 1.46 | 1.45 | 2.47 | 2.44 |
| level 1, A7 look | 2.42 | 1.85 | 2.05 (small wolf) | none |

- With the backdrop, the mage's dark outline nearly matches the cave, so it drops out of the mask (708 px against
  1003 flat). That raises the mage mean.
- Fireballs were not measured: bright orange on a dark cave, by eye in the screenshots.

**Frame time.** `tests/capture_backdrop.gd` in time mode, two runs each: vsync off, no frame cap, the player running
across the room, 6 s measured after 1 s of warm-up.

| | mean frame | median | p99 | root viewport GPU | root viewport CPU |
|---|---|---|---|---|---|
| backdrop on | 0.687 / 0.679 ms | 0.552 / 0.545 | 3.109 / 2.959 | 0.235 / 0.235 ms | 0.161 / 0.159 ms |
| backdrop off | 0.383 / 0.386 ms | 0.312 / 0.316 | 1.932 / 1.899 | 0.012 / 0.012 ms | 0.037 / 0.039 ms |

The rock's SubViewport is in both, as part of the frame time.

**Everything, rerun:** `logs/a10-run4/after-backdrop/SUMMARY.txt` equals `after-interval-rewritten` line for line.

### Part D: the wolf run cycle (NOT committed, waiting for your look check)

**What changed (in the working tree only):**
- `features/wolf/wolf.tscn`, the small wolf's rig as it is:
  - `patrol` was 0.1 s and not looped, showing the whole `wolf_run.png` sprite. It is now 0.4 s, `LOOP_LINEAR`.
  - It shows the rig (`Sprite2D:visible` false, `Facing:visible` true) and keys a gallop: `Facing/Rig` position, scale
    and both pivots' rotation.
  - The gallop has two keys, linear and wrapping: gather at 0 (scale 0.96 × 1.04, front +0.14 rad, rear −0.12) and
    extend at half the loop (bob −1 px, scale 1.05 × 0.97, front −0.16, rear +0.12).
- `features/boss/great_wolf.tscn`:
  - a new `Facing/Body/Rig`, with `RearPivot/Rear` and `FrontPivot/Front`, cut from `wolf_run.png`. The cut and
    pivots are the small wolf's: regions (0, 0, 40, 40) and (36, 0, 44, 40), pivots (−11, −22) and (15, −22), so at
    rest the parts draw where the sprite draws.
  - `patrol` (0.3 s) and `chase` (0.2 s) show the rig and key the same gallop (bob −0.5, which is 1 px at the 2× body
    scale).
  - The other seven clips show the sprite and key the rig at rest. That is my choice: it keeps A9's rule that every
    state's clip keys the same tracks, and it resets the rig on every clip change.
- `features/boss/great_wolf.gd`: one line gives the rig the duplicated flash material, so a hit flashes it.

**Rerun** (`logs/a10-run4/run-cycle-uncommitted/SUMMARY.txt`): every line equals `after-backdrop` except one.
- The full outputs of these are byte-identical to `after-backdrop`, so positions, states, HP and timing are unchanged:
  - `test_pin_behaviour`, `test_state_transitions`, `test_boss_rules`, `test_anim_edges` and `test_afterimage` at 30,
    60 and 144;
  - `test_wolf` at 60.
- **The one failing assertion** (animation structure, waiting for your look check; the test is not edited):
  - `test_clip_lunge` `visibility-patrol-dead-sprite-lunge-rig`.
  - Old: `patrol` shows `[Sprite2D, Facing] = [true, false]`. New: `[false, true]`, because the run cycle is the rig.
  - `dead` `[true, false]` and `lunge` `[false, true]` are unchanged.
- **Failed in my first version, then passing:** `test_boss_structure` `every-state-has-a-clip-keying-the-same-tracks`.
  It failed while only `patrol` and `chase` keyed the rig; it passes since the rest keys were added (12 / 0).
- `logs/a10-run4/after-run-cycle/` is that first version's run.

### Test commands and results (this run's last full run)

`bash scripts/run-all.sh logs/a10-run4/run-cycle-uncommitted`, from this folder; it sets APPDATA. Every suite at its
rates; the audits; the teach checks. Each line is the wrapper's exit and the log's summary line.
- **The 13 baseline suites:** unchanged.
- **A7 at 60:** `test_clip_run` 17/0, `test_clip_flicker` 12/0, `test_anim_structure` 11/0. `test_clip_lunge` is
  18/1, exit 1 (Part D, uncommitted); it was 18/0 at `99576a30e`.
- **A9 and A10 boss at 30, 60 and 144:** pin 16/0, afterimage 6/0, state_transitions 17/0, boss_rules 36/0,
  boss_debug 20/0, anim_edges 25/0, boss_pause 8/0, boss_hysteresis 7/0, boss_rock_sight 12/0, **boss_cooldown 9/0
  (new)**.
- **At 60:** boss_structure 12/0, boss_entry 12/0.
- **Save tests at 60:** roundtrip 7/0, missing 5/0, corrupt 15/0, newer 10/0, unwritable 7/0, pause_time 5/0,
  isolation 7/0.
- **Front door at 60:** title_menu 13/0, pause_menu 11/0, story_scenes 10/0, end_screen 7/0, **gallery 6/0 (was
  5)**, session 9/0.
- **Audits:** `audit_hide_after_hit` and `audit_hide_and_shoot` (30, 60, 144): AUDIT DONE.
- **Teach:** solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1, on assertions, with no SCRIPT ERROR.
- **Errors:** 0 wrapper error lines in every log.
- **Real `user://`:** 87 files, byte-identical before and after each of the six full runs this run.
- `git diff --stat walker-magic-zhefan/shaders/`: empty.

### What the next task may rely on

- In the boss room the fireball interval is 0.70 s (42 ticks), and the cue shows ready exactly when a click casts.
  Level 1 is unchanged.
- The boss-room fights that tests use: "slow" DEAD on tick 498 (8.30 s), "fast" on 451 (7.52 s).
- The boss room's node paths are A9's plus the additions above.
- The backdrop is visual only, and `-- --no-backdrop` turns it off.
- The rock look's outline equals the collider.

### Unverified

- **Not seen by a person:** the cave, the rock look, the cue, the gallop on both wolves.
- I only looked at screenshots, at 1280 × 720.
- The level 1 backdrop was not started (the prompt: after you look at the boss room).
- **Contrast:** my method, not A7's. Readability "at normal speed with the sound off" is a human check.
- **Frame time:** at 640 × 360 with vsync off, from a `--script` run, not the exported game.
- **The run cycle:** foot sliding and whether a two-key gallop reads as running. Nothing headless can show it.
- **Not run:** the export.

### Your play checks

1. The boss room: the cave behind the fight, the parallax as you run, the blur and the fog. Are the mage, the wolf, the
   red and gold telegraphs and the fireballs readable at normal speed with the sound off?
2. The rock: does it read as a rock? Its edges should be where you are stopped from hiding: the wolf stops at it.
3. The ready cue above the hat: flame when ready, bar while charging. Is 0.70 s right? From behind the rock the fight
   is still won unhurt, only slower.
4. The gallery's line on entry.
5. The run cycle (uncommitted, in the working tree): the small wolf in level 1 and the great wolf patrolling and
   chasing. If you keep it: approve the one `test_clip_lunge` change (patrol `[true, false]` → `[false, true]`), then
   the run cycle and that assertion are committed separately.

## 2026-12-12, run 5: the rock as a hiding place, the run cycle from the lunge poses, the lavish look (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-5.txt`, plus one message during the run replacing Part C (the run cycle from
the lunge's gathered and stretched poses). Started from `de8eb38f9`, with run 4's run cycle uncommitted in the tree.

### Start of run

- `bash scripts/run-all.sh logs/a10-run5/start-with-run-cycle`: every line equals run 4's
  `logs/a10-run4/run-cycle-uncommitted/SUMMARY.txt` (test_clip_lunge 18/1, the rest as listed there).
- Run 4's run cycle was then stashed (`git stash`, "run4 run cycle"; later replaced, see Part C), and
  `logs/a10-run5/start`: every line equals `logs/a10-run4/after-backdrop/SUMMARY.txt`.
- The real `user://` held 88 files, byte-identical before and after every full run this run.

### Commits (none pushed)

| Commit | What | Writer |
|---|---|---|
| `4938d3b79` | CHANGE-BRIEF revision 5, the prompt's text appended unchanged | mine |
| `bfa1a413e` | the rock as a hiding place: fireballs burst on its face, she is drawn behind it, it fades; `test_rock_hiding` | agent |
| `a97dc9b69` | boss-room test expectations for the rock stopping fireballs | mine, approved; committed by Claude Code |
| `d61abd7af` | CHANGE-BRIEF revision 5 addendum (the run cycle from the lunge's poses), unchanged | mine |
| `8ee902143` | boss room: the lavish look and effects | agent |
| `b0ebc6eb9` | level 1: the 3D cave and the look, the A7 torches, embers and grade in front | agent |
| `7fb24ffc5` | title: the cave drifting behind the portrait, embers, title glow | agent |
| (this one) | HANDOFF and `logs/a10-run5/`; the run cycle itself is **not committed** | agent |

### Part B: the rock is a hiding place (`bfa1a413e`, `a97dc9b69`)

- **Fireballs stop at the rock** (`features/fireball/fireball.gd`, `Player.fireball_stop_mask`, set only by the boss
  room to the sight layer): a fireball that touches the rock moves to the rock's face along its path and bursts
  there (the A6 impact, unchanged). One that is cast from behind the rock (her body centre, `cast_from`, behind the
  face while the staff tip pokes out) bursts on the face at once. Measured impacts at x 271.05–271.3 for the left
  face at 272: the physics ray reports its hit 0.7–0.95 px outside the face; the test allows 1.5 px.
- **She is drawn behind it** (`features/level/rock_look.gd`): while her body's rectangle overlaps the rock's, the
  rock's `z_index` is 1 and its alpha eases to 0.5 over 0.15 s; otherwise 0 and 1.0. The rock is the only writer.
- **`test_rock_hiding.gd`**, 11/0 at 30, 60, 144: shooting through, from behind and from the edge (bursts on the
  face, no hit), the open-floor control (hits), walking in and out (alpha 0.5 and z above her, then back).
- **Expectations that changed** (`a97dc9b69`, old → new, nothing deleted). Every fight that won by shooting from
  behind the rock or across it no longer ends:
  - `tests/save_fight.gd`: "fast" player 345 (was behind the rock), "slow" player 60; both now peek: stand at
    x 345, cast every 48 ticks, step behind the rock (x 290) while the wolf is in an armoured telegraph or lunge.
    DEAD tick: "fast" 451 → 631 (7.52 s → 10.52 s), "slow" 498 → 775 (8.30 s → 12.92 s).
  - `tests/front_door.gd` `fight_slow`: peeks the same way; DEAD on room tick 498 → 727 (8.30 → 12.12 s). Why it is
    727 and not 775 from the same recipe was not investigated (it starts from the spawn, through the front door).
  - `test_boss_rules`: the R8 hit scenarios now hit by a jump-shot over the rock (`jump_shot`), `hit_in_pause` by a
    walking jump-shot (hit on tick 84 in IDLE, pause 65–83); `far_shooter`'s check is renamed
    `standing-still-at-the-far-side-the-rock-stops-her-fireballs-and-the-wolf` (no hit, never DEAD, HP 10);
    `ten_hits` peeks from 345 over 700 ticks.
  - `test_boss_rock_sight` `hit_from_hiding`: player 255, wolf 560, jump at tick 10, aimed 50 px up, cast tick 28.
  - Save and front-door tests: 498 → 775 / 727, 451 → 631, 8.30 → 12.92 / 12.12 s, 7.52 → 10.52 s; check ids
    `unpaused-fight-727-ticks-12-12-s` and `enter-the-before-scene-the-fight-727-ticks`.
- **Before the rewrites** (`logs/a10-run5/after-hiding`): boss_rules 10 failures at each rate, rock_sight 3, the save
  and front-door suites 1–13 each; every one a fight that never ended or an R8 hit that no longer landed.
- **After** (`logs/a10-run5/after-hiding-final`): every count as at the start, plus `test_rock_hiding` 11/0 ×3.
- **The audit** (`audit_hide_and_shoot`, `logs/a10-run5/after-hiding-rewrites/`; run 4's in brackets):

| Scenario | 30 fps | 60 fps | 144 fps |
|---|---|---|---|
| far side (player 60) | 21 casts, wolf HP 10, never hurt, PATROL, player HP 5 [DEAD 456] | 22 casts, same [438] | 22 casts, same [438] |
| behind the rock (265) | same as far side [409] | same [391] | same [391] |
| open floor (360, standing, clicking) | not won: wolf HP 3, player 1 [423] | wolf HP 2, player 1 [405] | wolf HP 2, player 1 [405] |

  Hiding and shooting no longer wins; standing in the open and clicking is knocked behind the rock and then stopped.
  Only coming out wins (the peek recipe: 631 and 775 ticks with HP 5 at every rate).

### Part C: the run cycle, redone from the lunge's poses (NOT committed)

**Redone, as asked during the run.** The prompt's version (a body in one piece that bobs, leans and squashes; both
wolves) was built and captured first, then replaced by the two-pose cycle. The superseded version is kept, not
applied: `git stash` entry "run5 run cycle" (the scenes), its frames in `screenshots/runcycle-run5-bob-superseded/`,
its run in `logs/a10-run5/run-cycle-uncommitted/` (the same single failure as below).

**Now, in the working tree** (generated by `walker-magic-zhefan/tools/make_run_cycle.py`, untracked, from the HEAD
scenes):
- **The poses** are the small wolf's lunge keys on its cutout rig: *gathered* = frame 25 (Rig scale 1.08 × 0.86,
  FrontPivot +10°, RearPivot 0); *stretched* = frame 37 at half its reach from rest (1.11 × 0.92, −6°, +4°; frame 37
  is 1.22 × 0.84, −12°, +8°). The lunge's Rig x travel (−4 back, +3 forward) is left out, so the body stays over its
  collision box; a 1-unit bob up at the stretched key. Ease in-out (transition −2) between them.
- **The rhythm**, gathered → stretched → gathered: great wolf chase (165 px/s) 0.40 s per stride, great wolf patrol
  (45 px/s) 0.80 s, small wolf patrol (45 px/s) 0.60 s; the lunge's own gathered → stretched is 0.20 s.
- **Small wolf** (`features/wolf/wolf.tscn`): `patrol` 0.1 s → 0.6 s, looped; shows the rig (`Sprite2D` hidden,
  `Facing` shown) and keys its position, scale and both pivots. `lunge` and `dead` unchanged.
- **Great wolf** (`features/boss/great_wolf.tscn`): new `Facing/Body/Rig` with `RearPivot/Rear`, `FrontPivot/Front`,
  cut from `wolf_lunge.png` with the small wolf's regions, pivots and offsets (Body's 2× makes them its size). Every
  clip keys `Sprite2D:visible`, `Rig:visible` and the four rig tracks (`patrol` and `chase` the stride, the other
  seven the rest pose, with the rig hidden), keeping A9's every-clip-keys-the-same-tracks rule. `patrol` 0.3 → 0.8 s,
  `chase` 0.2 → 0.4 s. `features/boss/great_wolf.gd`: one line gives the rig the duplicated flash material.
- **How it differs from run 4's rig cycle:** run 4 cut the great wolf's parts from `wolf_run.png` and keyed its own
  gather/extend values, linear, at 0.3 / 0.2 / 0.4 s; this uses the lunge's keyed poses and art, half the reach,
  eased, slower.
- **Frames** (4 per stride, at a quarter-stride apart, 4× nearest; window capture, `--mode=wolves`):
  `screenshots/runcycle_small_wolf_f0..f3.png`, `runcycle_great_wolf_patrol_f0..f3.png`,
  `runcycle_great_wolf_chase_f0..f3.png`, each with a `_strip.png`. Untracked, with the run cycle.
- **Checks** (`logs/a10-run5/run-cycle-two-pose/`, against `after-hiding-final`): every line equal except one. A
  first version failed `test_boss_structure` `every-state-has-a-clip-keying-the-same-tracks` (only patrol and chase
  keyed the rig); it passes since the other clips key the rest pose (12/0).
- **The one failing assertion** (animation structure; the test is not edited):
  - `test_clip_lunge` `visibility-patrol-dead-sprite-lunge-rig`, 18/1.
  - Old: `patrol` shows `[Sprite2D, Facing] = [true, false]`. New: `[false, true]` (the run is the rig).
  - `dead` `[true, false]` and `lunge` `[false, true]` unchanged.
- Positions, states, HP and timing: every other suite's count is unchanged, pin_behaviour 16/0 ×3, state_transitions,
  boss_rules, anim_edges, afterimage and wolf included.

### Part D: the look, by simple means

Built-in nodes, materials, particles and environment only; **no shader was written**, nothing under `shaders/`.

**Boss room** (`8ee902143`). The backdrop generator (`tools/make_cave_backdrop.py`) adds, from its own seed
(7271), so no run 4 line of `effects/cave_backdrop.tscn` changed:
- **Crystal clusters:** four, 5–7 emissive cyan prisms each, each with a cold OmniLight3D that pulses.
- **Light shafts:** three, each a SpotLight3D down a soft additive double cone (inner and fainter outer
  CylinderMesh, fading toward the floor); two at the sides, a faint one landing behind the rock, away from the
  fight's middle band.
- **Volumetric fog** (density 0.006; the first tries at 0.018 and 0.009 hazed the whole cave blue).
- **Stalactites:** 12 long prisms, nearer than run 4's ceiling rocks. **A middle layer:** 8 low boulders at the sides.
- **Foreground silhouettes:** 16 dark unshaded prisms near the camera, at the top 9 % and bottom 6 % of the screen
  only, blurred by the new **near depth of field** (with run 4's far blur: tilt-shift).
- **Dust motes** (GPUParticles3D, 140) and **rising embers** at both torches (22 each); fixed seeds.
- **Torch flicker and crystal pulse:** one AnimationPlayer, `Ambience`, clip `ambience` (4.8 s, looped, process
  clock); it keys only 3D lights' `light_energy`.
- **Grade:** colour correction (blacks stay black, mid-tones a little cold, highlights warm), contrast 1.08,
  saturation 1.12. **Vignette:** a CanvasLayer (layer 5, under the UI), clear except at the corners.

Effects (visual only; no timing or hit-stop change):
- `effects/cave_backdrop.gd`: a warm light follows each fireball through the cave (`follow_light`); impacts and the
  fall flash one (`flash`); 8 pooled OmniLight3Ds, written only by this script.
- `effects/look_fx.gd` (`LookFx`, a node in the boss room): impact sparks and an additive flash
  (`effects/impact_sparks.tscn`) on top of the unchanged A6 impact; the great wolf's fall: a burst of light and
  rising embers (`effects/fall_burst.tscn`) and a big flash; a **shake** of `Camera2D.offset` only: 3 px for 0.22 s
  when the player is hurt, 5 px for 0.45 s when the great wolf falls, falling off with the square of the time left,
  from a seeded random generator. LookFx is the only writer of that offset.
- **The shake and tests:** boss-room tests click at screen = world (the room's camera never moves). A click during a
  shake would land up to 5 px off. No observed value changed in any suite (below), so none clicks during one; that
  is a measured fact for these tests, not a guarantee.

**Level 1** (`b0ebc6eb9`): the same `cave_backdrop.tscn`, `center_x` 640 (the level's middle for the parallax) and
`brightness` 0.62 on its own copy of the environment. A7's `Background/Darken` is a CanvasModulate and does not reach
the 3D cave; at full brightness the mage's contrast fell 2.42 → 2.26, so the cave is darkened as A7 darkened its
painting. `Background/CaveBG` is hidden by the backdrop (as the boss room's flat boxes are). The A7 torch lights and
their Flicker clip are unchanged; they light only layer −10, so two new soft warm spills on that layer
(`Background/TorchGlowLeft`, `TorchGlowRight`, at the torches' positions) carry their flicker. The A7 embers and the
root `Darken` are unchanged, in front. `LookFx` as in the boss room, without a boss (the shake on the small wolf's
hit). No existing node path changed.

**Title** (`7fb24ffc5`): `game/title.gd` adds the backdrop (with no player it drifts 2.5 units each way over 40 s;
brightness 0.8), which hides the painted cave; the A7 embers scene; a warm glow on the title (a wide shadow on its
label and a faint additive halo). No menu, focus or input code changed.

**Contrast** (`tools/measure_contrast.py`, run 4's method; new option `--mask-from=` measures the after frame on the
before frame's pixel mask). Without it, a bluer cave lets more of a sprite's dark outline pass the 24-level
difference into the mask and lowers the sprite's mean (the wolf body's mask grew 3946 → 4375 px, mostly outline): a
fixed mask compares the same pixels. Gold telegraph frame, split at x 430; fireball frame; level 1 A7 frame:

| | mage | robe | wolf (body) | gold line | fireball |
|---|---|---|---|---|---|
| boss, run 4 | 2.62 | 1.86 | 3.90 | 2.58 | not measured |
| boss, before (run 5) | 2.61 | 1.87 | 3.87 | 2.58 | 9.58 |
| boss, after | 2.64 | 1.86 | 4.08 | 2.59 | **7.62** |
| level 1, before | 2.42 | 1.85 | 2.05 | – | – |
| level 1, after | 2.55 | 1.94 | 2.11 | – | – |

- **Dropped:** the fireball, 9.58 → 7.62: its own new light brightens the cave and fog behind it (behind mean
  (34, 36, 49) → (33, 49, 71)). Still the highest-contrast thing on screen. The robe in the boss room, 1.87 → 1.86,
  equal to run 4's 1.86.
- The first boss-room pass dropped the mage to 1.66 (fixed mask not yet used, a vignette reaching the play band, a
  grade lifting the blacks to blue); the vignette, grade and fog were tuned until the table above.

**Frame time** (`tests/capture_backdrop.gd --mode=time`, window, vsync off, 640 × 360; before = `run5-before` at
`a97dc9b69`):

| | mean frame | p95 | render CPU | render GPU |
|---|---|---|---|---|
| boss, before | 0.701 ms | 1.36 | 0.16 | 0.236 |
| boss, after | 0.69 | 0.904 | 0.20 | 0.355 |
| boss, no backdrop | 0.351 | 0.499 | 0.046 | 0.013 |
| level 1, before (A7 2D) | 0.40 | 0.892 | 0.059 | 0.025 |
| level 1, after | 0.669 | 0.853 | 0.228 | 0.362 |
| level 1, no backdrop | 0.299 | 0.452 | 0.061 | 0.029 |
| title, before | 0.345 | 0.72 | 0.037 | 0.009 |
| title, after | 0.643 | 0.778 | 0.206 | 0.347 |
| title, no backdrop | 0.279 | 0.419 | 0.044 | 0.012 |

One run each. GPU time rises by about 0.12 ms in the boss room and 0.34 ms where there was no 3D before; every frame
stays under 1 ms on the RTX 5060 Laptop GPU.

**Screenshots** (640 × 360 plus `@2x`): `screenshots/run5-before/` (boss_*, level1_a7*, title) and
`screenshots/run5-after/` (the same names). The `_no_player`, `_no_wolf`, `_no_rock`, `_no_fireball` frames are for
the measurements.

### Windows opened this run

Each started by me with `--fixed-fps 60` and `--quit-after` (2000 or 3000 frames; 200000 for frame time) under a
300 s `timeout`, each closed itself, exit 0; output went to the console only, not to a log file. Times are the last
write of each run's files (several runs overwrote earlier ones):
- 08:55: `--mode=wolves`, the superseded bob cycle's frames (twice).
- 08:58: `--mode=shots`, `level1`, `title` into `screenshots/run5-before/`; three `--mode=time` runs (boss, level 1,
  title).
- 09:03: `--mode=wolves`, the two-pose cycle's frames.
- Before 10:05 (start times not recorded): `--mode=shots` seven times while building and tuning the boss-room look,
  each overwriting the last. The first printed `SCRIPT ERROR: Trying to assign invalid previously freed instance`
  (my typed loop over freed fireballs in `cave_backdrop.gd`), fixed before the second. 10:05 the final files; then
  two `--mode=time --scene=boss` (with and without the backdrop).
- Up to 10:13: `--mode=level1` three times while tuning; two `--mode=time --scene=level1`.
- 10:18: `--mode=title`; two `--mode=time --scene=title`.

### Test commands and results (this run's last full run)

`bash scripts/run-all.sh logs/a10-run5/end-with-run-cycle`, from this folder (it sets APPDATA), at `7fb24ffc5` with
the run cycle uncommitted. Each line is the wrapper's exit and the log's summary line.
- **The 13 baseline suites:** unchanged (a3_assets 22, audio 13, cast 11, flow 14, player 11, sound_triggers 11,
  wolf 13, materials 32, fireball configs 54 and 32; hurt_tint 17, fireball_impact 14, fireball_trail 20 at 30, 60,
  144), all 0 failures.
- **A7 at 60:** clip_run 17/0, clip_flicker 12/0, anim_structure 11/0. **clip_lunge 18/1, exit 1** (the run cycle,
  uncommitted; 18/0 at `7fb24ffc5` in `logs/a10-run5/after-title-look`).
- **A9 and A10 at 30, 60 and 144:** pin 16/0, afterimage 6/0, state_transitions 17/0, boss_rules 36/0, boss_debug
  20/0, anim_edges 25/0, boss_pause 8/0, boss_hysteresis 7/0, boss_rock_sight 12/0, boss_cooldown 9/0,
  **rock_hiding 11/0 (new)**.
- **At 60:** boss_structure 12/0, boss_entry 12/0; save roundtrip 7/0, missing 5/0, corrupt 15/0, newer 10/0,
  unwritable 7/0, pause_time 5/0, isolation 7/0; title_menu 13/0, pause_menu 11/0, story_scenes 10/0, end_screen 7/0,
  gallery 6/0, session 9/0.
- **Audits:** audit_hide_after_hit (60) and audit_hide_and_shoot (30, 60, 144): AUDIT DONE.
- **Teach:** solution 4/0, 4/0, 3/0; starter 4/3, 4/3, 3/1 (on assertions, no SCRIPT ERROR).
- **Errors:** 0 wrapper error lines in every log. **Real `user://`:** 88 files, byte-identical before and after.
- Part D changed no count: `after-boss-look`, `after-level1-look` and `after-title-look` each equal the run before
  line for line, and every check's observed value too, except anim_structure's `scripts_scanned` 40 → 42 (the two
  new scripts, no offenders) and hurt_tint's ShaderMaterial instance id (an object address).
- `git diff --stat walker-magic-zhefan/shaders/`: empty.

### What the next task may rely on

- In the boss room the rock stops fireballs (on its face, also when cast from behind it) and nothing else of hers;
  she can stand behind it, drawn behind it at half its opacity. Hiding and shooting cannot win.
- The fights tests use: "fast" DEAD tick 631 (10.52 s), "slow" 775 (12.92 s), the front door's 727 (12.12 s).
- The backdrop is in all three scenes, visual only, `-- --no-backdrop` turns it off; no existing node path changed.
- LookFx writes only `Camera2D.offset` (and its own effect nodes); the backdrop script writes only its pooled lights,
  the camera's x, the hidden flat nodes' `visible` and its environment copy.

### Unverified

- **Not seen by a person:** the hiding, the look in all three scenes, the effects, the two-pose run cycle.
- **Not seen at all, even in a screenshot:** the impact sparks, the fall burst and flash, the shake (no capture shows
  an impact or the fall). Headless runs no GPU particles.
- The shake shifts the mouse-to-world mapping by up to 5 px while it runs; no test clicked during one.
- Contrast is my method on one frame per scene; frame time one run each, at 640 × 360, vsync off, not the export.
- Why the front-door fight ends on 727 and not 775 (same peek recipe) was not investigated.
- **Not run:** the export.

### Your play checks

1. The rock: walk behind it (it fades, you are drawn behind it); shoot from behind it (bursts on its face); peek out
   to hit the wolf.
2. The boss room's look at normal speed with the sound off: crystals, shafts, dust, embers, foreground edges, vignette;
   are the mage, the wolf, the red and gold telegraphs and the fireballs readable? The fireball's light, the impact
   sparks, the shake when hit and when the wolf falls, the fall's burst.
3. Level 1 with the 3D cave instead of the painted one: is it readable, and do the A7 torch spills, embers and grade
   still feel like A7? If not, the brief's fallback is to keep the painted background.
4. The title: the drifting cave, the embers, the title's glow.
5. The run cycle (uncommitted): the small wolf in level 1, the great wolf patrolling and chasing; frames in
   `screenshots/runcycle_*`. If you keep it: approve the one `test_clip_lunge` change (patrol `[true, false]` →
   `[false, true]`), then the run cycle, its generator and that assertion are committed separately. If not, the
   ledger records the run cycle as dropped (revision 5).

## 2026-12-12, run 6: the playtest record, the run cycle, revision 6, the export, the frame budget, the documents (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-6.txt`, plus one message during the run (below). Started from `5e140136c`,
with run 5's run cycle uncommitted in the tree.

### Start of run

- `bash scripts/run-all.sh logs/a10-run6/start`: every line equal to run 5's last full run; the only failure was
  `test_clip_lunge` 18 / 1, the one known assertion (patrol shows the sprite). The real `user://` byte-identical
  before and after. It held 96 files: 8 more than run 5's 88, all dated 10:31, before this run started at 10:47
  (Godot's own logs and shader caches; their source was not identified; no full run of this session wrote them).

### Commits (none pushed)

| Commit | What | Writer |
|---|---|---|
| `6626d938b` | `PLAYTEST-2026-12-12.md`, second session (run 5's look check) | mine, recorded by claude.ai from Zhefan's words |
| `72d0cfe97` | both wolves' run cycle from the lunge's gathered and stretched poses; generator `tools/make_run_cycle.py`; screenshots | agent |
| `9e53dad52` | `test_clip_lunge`: patrol shows the rig (old id `visibility-patrol-dead-sprite-lunge-rig`, patrol `[true, false]` → new id `visibility-dead-sprite-patrol-lunge-rig`, patrol `[false, true]`; 18 checks) | mine, approved after Zhefan's look check; committed by Claude Code at Zhefan's request |
| `da826aab7` | CHANGE-BRIEF revision 6, the prompt's text appended unchanged | mine |
| `6a37a5646` | revision 6: dash, read-the-move feedback, two cooldown bars, tips card, controls hint; `test_dash`, `test_move_feedback`, `test_tips_card`; `scripts/run-all.sh` runs them | agent |
| `49e38a7f9` | four tests rewritten for the tips card and the level-1 bar (old and new below) | mine, approved; committed by Claude Code at Zhefan's request |
| `8a47dbc89` | export preset, `.gitignore` (`build/`), `tools/pck_list.py`, export logs | agent |
| (this one) | `PERFORMANCE.md`; A10 sections of `GDD.md`, `TEST-REPORT.md`, `README.md`, `SOURCES.md`, `FRICTIONAL.md`; `LICENSE`; this section; `logs/a10-run6/` | agent; Zhefan's recorded words marked as theirs |

### The stop, and Zhefan's approval after it

After revision 6 was built, four earlier suites failed (`logs/a10-run6/after-a2/SUMMARY.txt`): `test_story_scenes`
10 / 5, `test_session` 9 / 4, `test_end_screen` 7 / 6, and `test_boss_cooldown` 9 / 1 at 30, 60 and 144
(`level-1-has-no-cue`: level 1 now has the fireball bar). Revision 6 allowed only the story and session tests' key
sequences to change, so Claude Code changed those two and stopped on the other two. Zhefan's message during the run,
verbatim: "Approved: both rewrites (test_end_screen's extra Esc for the tips card, and test_boss_cooldown's level-1
check now level-1-cue-shows-ready-exactly-when-a-click-casts). Revision 6 should have named test_end_screen and the
level-1 cue; record in HANDOFF that I approved these two after your stop." The auto-mode permission check refused the
edit to those two until then; Zhefan granted that one command.

Old → new (`49e38a7f9`, none deleted, every count unchanged):
- `test_story_scenes` (10): wait for the story scene, read the before scene → wait, tap Enter (closes the tips card),
  wait, read it.
- `test_session` (9): wait, read the before scene, two keys → wait, tap X (closes the tips card), wait, the same.
- `test_end_screen` (7): wait, one Esc, fight → wait, Esc (the tips card), wait, Esc (the before scene), fight.
- `test_boss_cooldown` (9 ×3): `level-1-has-no-cue` (`not level.has_cue`) →
  `level-1-cue-shows-ready-exactly-when-a-click-casts` (`level.has_cue` and no press where the bar's ready state and
  the cast disagree).

### Part A2: revision 6, what was built

- **Dash** (`features/player/player.gd`): Shift (`game/controls.gd`); 6 ticks at 600 px/s (60 px), no gravity during
  it, the way she moves or else faces; 120-tick cooldown; read in `_unhandled_input`, so a story scene swallows it and
  it does nothing while paused; `take_damage` returns while it lasts. Trail: `features/player/dash_afterimage.gd`.
- **Bodies:** the player's body does **not** collide with the great wolf's (her mask is the world only). Damage comes
  only from the lunge hitbox's first overlap; a dash through it costs 0 HP and she passes through.
- **Feedback** (`ui/move_feedback.gd`, `ui/hud.gd`): "INTERRUPT!" on entering STAGGER; "ARMOURED" when a hit lands
  during a gold wind-up; 45 ticks each.
- **Bars** (`ui/cast_ready_cue.gd`, `ui/dash_ready_cue.gd`): side by side 76 px above her, flame and arrow icons,
  glow 0.3 s on turning ready; the fireball bar keeps run 4's meaning; level 1 has both.
- **Tips card** (`ui/story.gd`, `game/boss_room.gd`): before the before-scene, first entry only; same keys.
- **Controls hint** (`game/main.gd`, `ui/hud.gd`): one line on level 1's first start, fades after 7 s.
- **Tests** (input only, 30/60/144): `test_dash` 14 / 0 (standing dash 60 px in 6 ticks; dashes at 4, 124, 244; a
  lunge without a dash HP 5 → 3; a dash on the first LUNGE tick 85: HP 5 → 5 and crossed; a dash on the first
  TELEGRAPH tick 40: HP 5 → 3; none with the pause menu open; Shift on the title and story scenes dashes nothing);
  `test_move_feedback` 4 / 0 (INTERRUPT! at tick 64, ARMOURED at 126, at 60); `test_tips_card` 7 / 0.
- **Mutations** (`logs/a10-run6/mutations/`): the dash not protecting, `test_dash` 14 / 1 (HP [5, 3]); no ARMOURED,
  `test_move_feedback` 4 / 2; no tips card, `test_tips_card` 7 / 4. Each restored.
- **Screenshots** (`tests/capture_feel.gd`, a window): `screenshots/feel_*.png`. The bars are 10 px and their dark
  outline is hard to see against the cave.

### Part B: the export

- Templates: in Zhefan's real template folder; the four `windows_*.exe` were copied (read only there) into
  `E:/7270/scratch-appdata/Godot/export_templates/4.7.2.stable/` so every export ran with the backstop on.
- Packs: `--export-pack "Windows Desktop" ../build/pack/game.pck` three times; listings
  `logs/a10-run6/export/pack_{1,2,3}_listing.txt`: 266 files (shipped `previews/` 17, two `showcase3d` experiment
  scenes, edit-log JSONs), 238 (still `assets/sprites/edit-log.json`), 237 (right).
- Release: `--export-release "Windows Desktop" ../build/windows/walker-magic.exe`, exit 0: `walker-magic.exe`
  109,127,680 bytes, SHA-256 `82ad37c2864f2bbfbfbf366b3d8296f71c24963a6a0dc3267c5feb05f29afeb3`; `walker-magic.pck`
  6,191,668 bytes, `8a1704035109e6ab6057a23263b20d27862e6a9e8b331611838a55a5ce721dbc`; same 237 files.
- Launch: `APPDATA=E:/7270/scratch-appdata timeout 120 ./build/windows/walker-magic.exe --quit-after 300` at 11:23:56,
  a window, exit 0 at 11:24:00, `Vulkan 1.4.351 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 5060 Laptop
  GPU`, no error lines (`launch_stdout.log`, `launch_godot.log`). Not played.
- No templates (prediction 4): with `APPDATA=E:/7270/scratch-appdata-notemplates`, `--export-release` exit 1, "Cannot
  export project with preset "Windows Desktop" due to configuration errors:" naming
  `.../export_templates/4.7.2.stable/windows_debug_x86_64.exe` and `windows_release_x86_64.exe`; `--export-pack` exit
  0, 6,191,668 bytes (`no_templates_release.log`, `no_templates_pack.log`). The prediction held.

### Part C: the frame budget (`PERFORMANCE.md`, logs `logs/a10-run6/cost/`)

- Frame time, window, 640 × 360, vsync off, one run each: boss 0.692 ms mean (no backdrop 0.345), level 1 0.674
  (0.306), title 0.648 (0.282); the backdrop's GPU time about 0.35 ms.
- `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh cost_effects.gd 60 300`: Effect A's own price +29.13 µs (A6
  +8.2), Effect B's +19.69 (A6 +25.1); effects-off scene 283.35 µs (A6 240.83).
- `for n in 1 2 3; do COST_RUN=$n APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh cost_boss.gd 60 300; done`:
  per agent 39.50 / 39.44 / 38.18 µs against the room without wolves, inside 50; about 103 against the empty scene.
  States seen: no CHASE (not investigated).

### Part D: the documents

- `GDD.md`: an A10 section appended, following Walker's `prompts/zelda-gdd.md` read with curl from GitHub at
  `a596b23b1533c090ea9a862512c2da0e95340e0e` (no local Walker checkout under `E:/7270`); the A8 text unchanged.
- `TEST-REPORT.md`, `README.md`, `SOURCES.md`: the A10 text first, the A9 text unchanged below a dated divider.
- `FRICTIONAL.md`: an A10 section appended. `LICENSE`: new.
- Pitch ledger: 4 delivered, 4 changed, 3 dropped (11 items); added: the run cycle, the dash, the feedback and bars,
  the tips card.

### Test commands and results (this run's last full run)

`bash scripts/run-all.sh logs/a10-run6/end` (each line in `logs/a10-run6/end/SUMMARY.txt` is the log's last
`checks / failures` line and its wrapper error count):

| Project | Test | Rates | Last line | Exit | Wrapper errors |
|---|---|---|---|---|---|
| walker-magic-zhefan | test_a3_assets | 60 | A3 ASSET CHECK: 22 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_audio | 60 | 13 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_cast | 60 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_flow | 60 | 14 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_player | 60 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_sound_triggers | 60 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_wolf | 60 | 13 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_materials | 60 | 32 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_fireball_impact_config | 60 | 54 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_fireball_trail_config | 60 | 32 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_clip_run | 60 | 17 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_clip_lunge | 60 | 18 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_clip_flicker | 60 | 12 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_anim_structure | 60 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_structure | 60 | 12 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_entry | 60 | 12 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_hurt_tint | 30, 60, 144 | 17 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_fireball_impact | 30, 60, 144 | 14 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_fireball_trail | 30, 60, 144 | 20 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_pin_behaviour | 30, 60, 144 | 16 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_afterimage | 30, 60, 144 | 6 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_state_transitions | 30, 60, 144 | 17 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_rules | 30, 60, 144 | 36 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_debug | 30, 60, 144 | 20 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_anim_edges | 30, 60, 144 | 25 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_pause | 30, 60, 144 | 8 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_hysteresis | 30, 60, 144 | 7 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_rock_sight | 30, 60, 144 | 12 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_boss_cooldown | 30, 60, 144 | 9 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_rock_hiding | 30, 60, 144 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_dash | 30, 60, 144 | 14 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_move_feedback | 30, 60, 144 | 4 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_tips_card | 30, 60, 144 | 7 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_roundtrip | 60 | 7 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_missing | 60 | 5 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_corrupt | 60 | 15 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_newer | 60 | 10 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_unwritable | 60 | 7 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_save_pause_time | 60 | 5 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_title_menu | 60 | 13 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_pause_menu | 60 | 11 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_story_scenes | 60 | 10 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_end_screen | 60 | 7 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_gallery | 60 | 6 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | test_session | 60 | 9 checks / 0 failures | 0 | 0 |
| walker-magic-zhefan | audit_hide_after_hit | 60 | AUDIT DONE (no assertions) | 0 | 0 |
| walker-magic-zhefan | audit_hide_and_shoot | 30, 60, 144 | AUDIT DONE (no assertions) | 0 | 0 |
| solution | ex1_sequence | 60 | EXERCISE 1: 4 checks / 0 failures | 0 | 0 |
| solution | ex2_selector | 60 | EXERCISE 2: 4 checks / 0 failures | 0 | 0 |
| solution | ex3_condition | 60 | EXERCISE 3: 3 checks / 0 failures | 0 | 0 |
| starter | ex1_sequence | 60 | EXERCISE 1: 4 checks / 3 failures | 1 | 0 |
| starter | ex2_selector | 60 | EXERCISE 2: 4 checks / 3 failures | 1 | 0 |
| starter | ex3_condition | 60 | EXERCISE 3: 3 checks / 1 failures | 1 | 0 |
| walker-magic-zhefan | test_save_isolation | 60 | 7 checks / 0 failures | 0 | 0 |

- The real `user://` (`C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic`): 96 files, byte-identical before
  and after. Every line equals `logs/a10-run6/after-rewrites/SUMMARY.txt` (at `49e38a7f9`) apart from the header times.
- The starter's exits are non-zero by design (it fails on assertions, no `SCRIPT ERROR`).
- The committed top-level logs were restored from git afterwards.
- `git diff --stat walker-magic-zhefan/shaders/`: empty.

### What the next task may rely on

- Every suite at the counts above, 0 failures; the starter fails on assertions by design.
- `build/windows/walker-magic.exe` and `.pck` with the hashes above (not in git; rebuild with the README's command).
- The A10 documents describe the game at `8a47dbc89`; the game's code last changed in `6a37a5646`.

### Unverified

- **Not played by a person:** revision 6 (the dash, both texts, the bars, the tips card, the controls hint); the
  exported game.
- **Not checked by a person:** the great wolf at the edge of its sight, and reappearing while it searches.
- Not measured: the exported game's frame time, 1080p. Not investigated: Effect A's rise, the cost load's missing
  CHASE, the 8 new files in the real `user://`.
- From Zhefan's prompt only, not from a committed record: the button click before reading conditions, the network
  drop, the launch that opened the project manager, "this is my game's feature".
- The labour-separation stage name: the course text is outside this folder; left for Zhefan.
- Not done: the films, the clean clone.

### Your checks

1. Play `build/windows/walker-magic.exe`: launch, a full session from the title to the end screen, the pause menu,
   quit; in the boss fight the tips card, the dash (through a lunge), "INTERRUPT!" and "ARMOURED".
2. The great wolf: stand at the edge of its sight; hide, then reappear while it searches.
3. Are the two bars readable at normal speed with the sound off?
4. `SOURCES.md`: fill in the labour-separation stage you reached.


## 2026-12-12 to 2026-12-13, run 7: Zhefan's exe playtest, then the two films (Claude Code, agent)

Prompt: `C:\Users\lenovo\Downloads\prompt-7.txt`, plus one message during the run (Zhefan's words on the rock, the
cooldowns and the best time; quoted in both films' `PROMPTS.md`). Started from `85b5972e2`. No game code changed.

### Start of run

- `bash scripts/run-all.sh logs/a10-run7/start` (APPDATA=E:/7270/scratch-appdata), at `85b5972e2`: 90 runs, every line equal to
  `logs/a10-run6/after-rewrites/SUMMARY.txt` (checked with `diff`): 80 test runs over 46 suites, 1,136 assertions, 0 failures; 4 audits; the 6
  exercise checks (solution 0 failures; starter fails on assertions by design, exit 1, no `SCRIPT ERROR`). The real
  `user://` (`C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic`): 96 files, byte-identical before and
  after (`logs/a10-run7/start/SUMMARY.txt`, last two lines).

### Commits (none pushed)

| Commit | What | Writer |
|---|---|---|
| `57df00642` | Part A: `PLAYTEST-2026-12-12.md` third session (Zhefan's text, unchanged) and the mid-run words; `TEST-REPORT.md`, `README.md`, `SOURCES.md` (Stage reached: Export), `GDD.md` A10.8b and the A10.9 note; `logs/a10-run7/start/` | mine, recorded by claude.ai from my words; documents updated (agent) |
| (this one) | both films' records (no media, no audio) and this section | agent |

### Files changed

- Part A (`57df00642`): `PLAYTEST-2026-12-12.md`, `TEST-REPORT.md`, `README.md`, `SOURCES.md`, `GDD.md`,
  `logs/a10-run7/start/`.
- Films (this commit): `youtube/claude-liam-walker-magic-zhefan-a10-walkthrough/` and
  `youtube/claude-liam-walker-magic-zhefan-a10-gdd/`, records only (88 files: beat sheets, scripts, shot lists,
  prompts, fact checks, coverage, `capture-src/` scripts and capture logs, `evidence/` text, `_qc/REPORT.md`); this
  section of `HANDOFF.md`. No MP4, WAV, MP3 or PNG (each reel's `.gitignore`).

### The revision both films show

**`57df00642`** (full `57df00642499b071994f2053b0b8a63c57b31ce5`). Its game folder is tree
`2cedd9e162d1a23ef0f74f16fd7e491f57d611af`, the same as at `8a47dbc89`; the game's code last changed in `6a37a5646`.
build_id `f7f69e504543aad6f51caad64c80d045bed8267965a65347f1d4ab2149167492` (sha256 of the sorted
`<sha256>  <path>` manifest of the 662 files of `git archive 57df00642 walker-magic-zhefan`). Named on screen in every
gameplay label ("rev 57df00642"), in film 1's B02 narration and setup card, and in film 2's B26 card.

### Film 1: `youtube/claude-liam-walker-magic-zhefan-a10-walkthrough/` (godot-walkthrough, walker)

- Captures: three scripted takes on an isolated copy (`E:/7270/scratch-film-a10/copy`, from `git archive`), Godot
  4.7.2 windowed with Movie Maker, `APPDATA=E:/7270/scratch-appdata`:
  `bash capture-src/capture.sh <copy> <work> session relaunch chase` →
  `TAKE session: OK | frames 4242`, `TAKE relaunch: OK | frames 843`, `TAKE chase: OK | frames 2179`
  (`capture-src/*-result.txt`). Each was rehearsed headless first with the same frame counts. The session and
  relaunch takes were recorded twice (the chase take was added after the first recording); the second recording's
  marks equal the first frame for frame and its WAVs are byte-identical (`CAPTURE.md`).
- The real save folder, hashed after all three takes: 96 files, identical to
  `logs/a10-run7/start/real-userdir-after.txt`. The scratch save ends as `{"version":1,"best_ticks":608}`.
- `./art godot-waikthrough --check <reel>`: PASS before and after the export (33 implemented, 4 planned, 34 evidence
  intervals, 3 captures at 3840×2160).
- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: exit 0; 30/30 beats; GATE V 60 frames,
  0 BLOCKER, 0 MAJOR.
- **`exports/landscape/claude-liam-walker-magic-zhefan-a10-walkthrough.mp4`**: 524.733 s, 3840×2160 H.264 30 fps,
  AAC 48 kHz stereo, 165,670,609 bytes, SHA-256
  `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5`. `ffmpeg -xerror` decode clean; B08 plays the
  game's own sound; the outro is spoken.

### Film 2: `youtube/claude-liam-walker-magic-zhefan-a10-gdd/` (godot-gdd, walker)

- 30 beats: 21 `GodotDesignBoard` beats with exact `GDD.md` excerpts (line numbers in `capture-src/excerpts.json`),
  3 gameplay beats (B08, B10, B15) reusing film 1's captures byte for byte (`evidence/`, 32 files), the Walker
  opening, the Verdict (the five capacities and commits as `FRICTIONAL.md` has them), Your Turn and the spoken outro.
  Board cards light at their phrase's first aligned word (faster-whisper 1.2.1, `capture-src/words.json`).
- `./art godot-gdd --check <reel> --gdd GDD.md`: PASS `{"sections": 18, "excerpts": 21, "evidence_files": 32}`,
  before rendering and again after the final export.
- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`, first run: **REFUSED** (exit 2) at
  GATE V, 60 frames, 42 BLOCKER, 2 MAJOR. The BLOCKERs are all bottom edge-bleed on the 21 boards. Measured on B02 at
  1080p, the lowest ink is the component's fixed `@NikBearBrown` handle (`GodotDesignBoard.tsx:61`) at row 1035,
  against the gate's limit of 1026 + 7.68. The 2 MAJORs are low contrast on B12 (0.25, 0.30), whose `zones` layout also
  ran a card off the frame. **What I did (deviation):** B12 now uses the `cards` layout (narration and cues unchanged,
  re-rendered alone); every board's rendered media was inset to 97.5% about its centre on its own background
  (`capture-src/inset_boards.py`; frame counts unchanged; the component's renders kept in
  `E:/7270/scratch-film-a10/boards-orig/`), so the handle sits at row 1022. Not used: `qc.full_bleed`. The toolkit
  was not edited; the handle's position is the toolkit owner's to fix.
- Second run: exit 0; 30/30 beats; GATE V 60 frames, 0 BLOCKER, 0 MAJOR.
- **`exports/landscape/claude-liam-walker-magic-zhefan-a10-gdd.mp4`**: 664.200 s (19,926 frames), 3840×2160 H.264
  30 fps, AAC 48 kHz stereo, 84,817,754 bytes, SHA-256
  `d3c48e7cee7e1c85c16cc461f9bf588af7c679ad12423154a5b95c45c9180c00`. `ffmpeg -xerror` decode clean; whole film mean
  −27.1 dB, max −3.4 dB; the outro is spoken (max −10.2 dB), then a 1.0 s tail at −91 dB.

### The outro: spoken (a decision Zhefan has not seen)

The installed skills say the regular outro uses a stock jingle from `svg/claude/mp3/`, which is not in this toolkit
checkout (A9's blocker). The toolkit's upstream `OUTRO-LOCK.md` (commit `ecb63431`, in the local object store, not
checked out) says the claude-liam card is spoken, never scored: Liam reads "<exact title>. At Nik Bear Brown.", then
a 1.0 s silent hold; no jingle, music or effect. Both films follow it. The card is the regular `ClaudeTitleOutro`.

### Other facts from this run

- Each Windows capture moves the OS cursor (`Input.warp_mouse`) during casts; the OS cursor is not in the frames,
  the game's own reticle is.
- The toolkit `E:/7270/brutalist.art` (`29ba0e8`) was not changed: after every Remotion run
  `runtime/remotion/_bench/consumers.json` was restored from a backup (sha256 `e0106c34…`); `git status` there shows
  only `M runtime/remotion/package-lock.json`, modified before this run.
- `git diff --stat walker-magic-zhefan/shaders/`: empty.
- Narration fixes found by checking against the tick logs, before rendering: film 1 B12 (no chase before the failed
  try: she walked into sight and range at once), B04 (both opening lines); film 2 B22 (22 casts at all three rates, 21 at 30 fps on
  the far side), B07 (the reason for the doubled interval, from the first playtest's words), B02 (six labels, with
  "dropped"), B03 (Zhefan's words in English on the card; the original in `FACTCHECK.md`).

### What the next task may rely on

- Both films' MP4s at the paths above, with those hashes (not in git; media and audio are ignored by each reel's
  `.gitignore`). Rebuild steps: each reel's `BUILD-PROMPT.md`.
- Every suite at the run-7 start counts; no game file changed in this run.

### Unverified

- **Neither film has been watched by Zhefan.** The agent's visual review (contact sheets, sampled full frames) is
  not a human check; pacing, readability at normal speed and fun are not judged.
- The captures run the project in Godot 4.7.2, not the exported `.exe`.
- The outro choice (spoken, per the upstream lock) has not been put to Zhefan.
- Film 2's board inset is a workaround for the toolkit component, not raised with the toolkit's owner.
- Not shown in film 1 (implemented): M / N mute, R after a clear, the pause menu's Restart and Quit, the small
  wolf's growl cancel.
- Not done: upload, links, the clean clone, push, ZIP, SUBMISSION (Zhefan's next steps, per the prompt).

### Your checks

1. Watch both films; say what to change.
2. Decide whether the spoken outro is right, or whether you want the silent A9 card or another sound.
3. Upload them and send the links.

## 2026-12-14, run 7 continued: the Verdict's capacity names (Claude Code, agent)

Zhefan's prompt (quoted in film 2's `PROMPTS.md`): their reviewer (Gemini, reading film 2) found wrong capacity names
in the Verdict. A read-only check confirmed four: the agent had expanded the tags itself in run 6 (`85b5972e2`); the
prompt gave only the tags. Same session as run 7, from `161d0a596`. No game file changed, so the suites were not rerun
(the run-7 start counts stand).

### Files changed

- `FRICTIONAL.md`: the five names corrected in place (Zhefan: not under the dated-revision rule); TO's line gains
  `3e549b025` (run 1) to `85b5972e2` (run 6); a dated entry, Zhefan's words as recorded, marked as a Plausibility
  Auditing moment caught outside the automated gates.
- `SOURCES.md`: the five names corrected in place, with their tags.
- Film 2 (`youtube/claude-liam-walker-magic-zhefan-a10-gdd/`): `beat_sheet.json` (B27's narration and card),
  `SCRIPT.md`, `SHOTLIST.md`, `PROMPTS.md` (the correction prompt, verbatim), `CHECKS-REPORT.md` and `_qc/REPORT.md`
  (dated sections), `evidence/frictional_five_capacities.txt`, `evidence/commits.txt` (+ the two TO commits),
  `gdd-evidence.json`, `capture-src/make_sheet2.py`, `capture-src/build_evidence2.py`, `capture-src/make_prompts.py`
  (an optional correction-prompt argument), `capture-src/words.json`.
- This section.

### Commands and results

- `git log -1 3e549b025` → "A10 paths and baseline … (agent)"; `git blame` puts HANDOFF's run-1 heading in
  `3e549b025` and its run-6 heading in `85b5972e2`.
- `generate_audio_kokoro.py <reel> --only B27` → `beat-B27.mp3 35.77s voice=am_onyx`.
- `align.py <reel> --only B27` → `B27: 112 words @ 24fps`, aligned 1, fallback 0; the other 29 beats unchanged.
- `remotion_run.py <reel> --only B27 --force` → `B27: ok`; `consumers.json` restored (sha256 `e0106c34…`); the
  toolkit's `git status`: only `M runtime/remotion/package-lock.json`.
- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape` → exit 0; GATE V 60 frames, 0 BLOCKER,
  0 MAJOR.
- `./art godot-gdd --check <reel> --gdd GDD.md` → PASS `{"sections": 18, "excerpts": 21, "evidence_files": 32}`.
- **`exports/landscape/claude-liam-walker-magic-zhefan-a10-gdd.mp4`**: 667.700 s (20,031 frames), 85,266,482 bytes,
  SHA-256 `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`; `ffmpeg -xerror` clean; the outro
  spoken. The Verdict starts at **10:05.97**. Film 1 is unchanged.
- faster-whisper (base) on the master's B27 audio heard all five tags and terms (film 2's `CHECKS-REPORT.md`).
- A grep of every text file in this folder for the four wrong names: none.

### Unverified

- B27 was not inset: it is a `ClaudeVerdictArtifact`, not one of the boards, and was never inset. The prompt asked for
  "the same 97.5% inset as the other boards"; that rests on B27 being a board. Zhefan has not been asked.
- Zhefan has not watched the corrected film.


## 2026-12-16 (run 8): film links, the B27 decision, the GDD evidence re-bound, SUBMISSION (Claude Code, agent)

From `484fc7c85`. No game file changed since run 7 and the suites were **not** rerun at the start of this run: the
fresh clone after the push reruns every suite (prompt-8, step 4), and its result comes after the submitted commit.

### Zhefan's decisions and checks (theirs, from their words in run 8's prompts)

- **B27** (film 2's Verdict card) stays as it is: no 97.5% inset, not re-rendered.
- Both films are on Google Drive, anyone with the link can view; Zhefan opened both in a private window:
  walkthrough https://drive.google.com/file/d/1AvSvpwNFQT6uH3NsqBl5T6zf4u44OL7i/view?usp=sharing,
  gdd https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing.
- Zhefan watched both final exports in full and listened to film 2's Verdict (from 10:06) at normal speed: the five
  capacity names are correct. Film 2 on Drive shows 11:07, the corrected master.
- After the GDD check failed (below): fix GDD.md's own text (A10.7, A10.8b), make it LF by a `.gitattributes` beside
  it, re-bind film 2's evidence once, no re-render; keep B16's card and record its source; **drop the two capture mp4s
  from film 2's ledger** (Zhefan's decision) and make the reel's `evidence/` LF too.
- After step 1e found `GDD.md:5`'s `pitch/A4-GDD.pdf` missing: copy the PDF from `zhefan-z/assignment-8` if it is in
  git (it is); update GDD's revision-6 status rows and D2-D4 to match A10.9's evening update; **re-bind film 2's GDD
  hash a second time** (Zhefan changed their "once" rule; no re-render); TEST-REPORT's clean-clone rows say "run after
  this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note", as A9 did.

### What was found: the GDD hash

`./art godot-gdd --check` failed with "GDD hash mismatch". The stored `3e98b31b0cc6e6b19ef65d65dd2d65efd8e1df56082a0d26de7ff8f48e975f8c`
matched no committed GDD.md in either line ending; it is a working copy with **mixed line endings** (the 132 lines from
the A9 copy `00e171313` in CRLF, the 165 lines from `85b5972e2` and `57df00642` in LF), hashed raw by
`capture-src/build_evidence2.py:102` on 2026-12-13 and 2026-12-14. `core.autocrlf` hid it from `git status`; a
normalising edit on 2026-12-16 broke the match. The 30 evidence text files had been hashed as this machine's working
copies (25 CRLF, 5 LF), and two ledger items, `capture/session.mp4` and `capture/chase.mp4`, are **untracked media**,
so a fresh clone could not have passed. Read-only fact check: all 21 excerpts exact; B16's "played with the sound on"
comes from PLAYTEST, not the GDD (SND1 says "Tested"); B17 cited A10.7 while it still said "pending"; A10.8b said 22
casts at all three rates, the logs give 21 at 30 fps and 22 at 60 and 144 (D5 already said 21-22).

### Files changed

- `GDD.md`: A10.7 (line 237) "played by Zhefan: pending" → played, citing A10.9's evening update and PLAYTEST's third
  session; A10.8b (line 275) the cast count, from the logs' `casts` field. Nothing else; still 297 lines; outside every
  excerpt. Stored as LF. Then the revision-6 status rows (M4 line 175, S5 193, S6 194, N2 206, A5 218) and D2-D4
  (289-291) updated to match A10.9's evening update, each citing `PLAYTEST-2026-12-12.md`, third session; A5 keeps
  "human decision pending" because Zhefan's record names the dash, not its trail. Lines 146, 248 and 287 are quoted
  by film 2 and stay as written.
- `pitch/A4-GDD.pdf` (new): `git cat-file blob c73e45ec02e8fc066e2d7ee691bd0a1dde8e8bb8 > pitch/A4-GDD.pdf`, the blob
  of `fall-2026/zhefan-z/assignment-8/pitch/A4-GDD.pdf` at `zhefan-z/assignment-8` (`1020be79`, also
  `origin/zhefan-z/assignment-8`); the branch was not checked out. 1,683,274 bytes, sha256
  `c7b4f5fda3d8fd4da57c1276b77c924a9e4b3e6daea6b2983ac461119a769a9f`, `git hash-object` = the same blob id. `GDD.md:5`
  stays as written.
- `.gitattributes`: `GDD.md text eol=lf`, `youtube/claude-liam-walker-magic-zhefan-a10-gdd/evidence/** text eol=lf`.
- Film 2: `gdd-evidence.json` re-bound once, in place (GDD `3e98b31b…5f8c` → `3969db36b7956670760a4e247561ad89833730aa3ac017f05cf57a9591df5340`;
  30 evidence hashes as LF; the two mp4 items removed, their values in film 1's `CAPTURE.md:68, 72`); then a second
  time, GDD hash only (`3969db36…5340` → `3d2f76494a9f9012d13fbd9bec9ecd7b1ca103f1cb5c8438acb22c8d76a1e0cb`);
  `CHECKS-REPORT.md` (every old and new value, the links, Zhefan's viewing), `FACTCHECK.md`, `GDD-COVERAGE.md`,
  `SOURCES.md` (dated notes; SOURCES' two facts fixed in place). The evidence files' content in git is unchanged.
- Film 1: `CHECKS-REPORT.md` (the link, the re-probed file, Zhefan's viewing).
- `README.md`, `SOURCES.md`, `TEST-REPORT.md` (the films, the exe playtest, the evening sentence's cast count),
  `FRICTIONAL.md` (the run table's row for runs 7 and 8); `SUBMISSION.md` (new); this section.

### Commands and results

- `sha256sum` / `ffprobe` on both local masters: walkthrough `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5`,
  165,670,609 bytes, 524.733 s (15,741 frames); gdd `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`,
  85,266,482 bytes, 667.700 s (20,031 frames). Both equal the run-7 values.
- `sha256sum build/windows/walker-magic.exe walker-magic.pck` → `82ad37c2…afeb3`, `8a170403…1dbc` (as in run 6).
- `git hash-object GDD.md` = `git hash-object --no-filters GDD.md` (`99ac61ff…`): the working copy is git's LF content.
- `./art godot-gdd --check <film 2> --gdd GDD.md` (toolkit unchanged; its `git status` only
  `M runtime/remotion/package-lock.json`) → `PASS {"sections": 18, "excerpts": 21, "evidence_files": 30}`, exit 0,
  after the first re-bind and again after the second.
- `git ls-tree -r -l zhefan-z/assignment-8 | grep -i a4-gdd` → `c73e45ec… 1683274 fall-2026/zhefan-z/assignment-8/pitch/A4-GDD.pdf`
  (the same on `origin/zhefan-z/assignment-8`).
- Step 1e's sweep of README, SOURCES, SUBMISSION, FRICTIONAL, GDD, TEST-REPORT and PERFORMANCE: 144 commit ids all
  real; every backticked path found once `pitch/A4-GDD.pdf` was copied; TEST-REPORT's 46 suite rows equal
  `logs/a10-run6/after-rewrites/SUMMARY.txt` (90 runs, 0 wrapper errors); PERFORMANCE's run-6 frame times equal
  `logs/a10-run6/cost/frame_time.log`, the 38.18-39.5 µs per wolf and 29.13 / 19.69 µs effect prices their cost logs.

### What the next task may rely on

- Film 2's ledger passes in this working tree with LF files, so a clone with either `core.autocrlf` setting should
  check out the same bytes (to be confirmed by the fresh clone, step 4).
- Both films' masters are unchanged since run 7.

### Unverified

- The push, the fresh clone (its suites, its `verify_gdd.py`, the real save folder), and the source ZIP happen after
  this commit; their results are not in it.
- `GDD.md:287` (D1, quoted by film 2) still reads "not yet played (pending)"; the dash was played, and A10.9's update
  says D1 is not answered in Zhefan's words. A5 (the dash trail) stays pending: the record does not name it.
