# HANDOFF — Assignment 10 handoff record

> For the next session that takes over (Claude Code, Codex or another agent). The assignment requires: at the end of every agent run, write this file, saying which files were changed, the exact test commands and their real results, what the next step can rely on, and what has not been verified; at the start of the next run, read it first, then rerun every test listed here.
>
> **Honest note:** the Assignment 10 code was not done as several non-interactive `claude -p` runs, but step by step in one interactive Claude Code session (2026-12-20 to 12-21, with me confirming each step). `claude -p` cannot run from Claude's own terminal (authentication fails in a nested session; recorded since Assignment 5). So this file is a handoff written **per work block**, not one per run. The newest block is at the top.

---

## Current state (2026-12-21, latest)

- **Engine:** Godot 4.7.2.stable.official (`ed1daf0bf`), Forward+, Windows 11, D3D12. Command-line build `Godot_v4.7.2-stable_win64_console.exe`.
- **Godot project folder:** `godot/` in this repo (it has a different name in my local working folder; `scripts/run-test.sh` accepts both).
- **Main scene:** `res://game/boot/boot.tscn` (boot screen → read the save → base + start screen).
- **Export:** done (work block 5), repackaged on the morning of 2026-12-21 (work block 6). The "Windows Desktop" preset in `godot/export_presets.cfg`; the export commands are in TEST-REPORT section 8; the exported build is in `build/` (not in git). The exported build's save is in `save\` beside the exe (`GameFlow._default_save_dir()`); running in the editor still uses `user://save/`. Export and import must **not** change APPDATA (the templates are in `%APPDATA%\Godot\export_templates\4.7.2.stable\`).
- **Source file of the player character's animations:** `xz_anim13.blend` in the main-character Blender files (not uploaded) (Codex's walk and run, approved by me on 2026-12-21; the two step-sitting clips carried over all the way from `xz_anim6.blend`). Export script `tools/blender/export_main_character.py`. Before touching a .blend, list that folder again first: Codex may be working at the same time, and the numbers can collide.

### Tests that must be rerun before starting

From the working-folder root (Git Bash):

```bash
godot_console --headless --path godot --import   # import once first (translation table, new glb, new OGG)
```

Then every game test (all at a fixed 60 fps):

```bash
for t in godot/tests/*.gd; do ./scripts/run-test.sh "$(basename "$t")" 60 300; done
```

The Assignment 9 teaching projects (run starter and solution for each):

```bash
for p in starter solution; do for t in check_e1_suspicious_to_patrol.gd check_e2_discovered.gd check_e3_run_distance.gd; do GODOT_PROJECT=teach/$p ./scripts/run-test.sh $t 60; done; done
```

A run counts as clean when every test exits with code 0 and the log has no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` (the wrapper script fails the run itself); the wrapper script also compares a content fingerprint of the player's real save folder `save/` before and after the run, and fails the run if it changed.

### Real results (morning of 2026-12-21, `after-pack/`, the whole suite run twice before repackaging, the two runs with exactly the same counts)

| Test | Exit code | Pass | Fail |
|---|---|---|---|
| a3_asset_check | 0 | 55 | 0 |
| cost_drone_brains | 0 | 6 | 0 |
| screen_glow_check | 0 | 29 | 0 |
| test_drone_audit (new) | 0 | 14 | 0 |
| test_drone_brain | 0 | 51 | 0 |
| test_file_menu | 0 | 71 | 0 |
| test_file_operations | 0 | 105 | 0 |
| test_file_service | 0 | 38 | 0 |
| test_game_loop | 0 | 125 | 0 |
| test_human_equipment | 0 | 34 | 0 |
| test_human_health | 0 | 55 | 0 |
| test_inventory_app | 0 | 86 | 0 |
| test_inventory_grid | 0 | 86 | 0 |
| test_inventory_world | 0 | 87 | 0 |
| test_keypad_lock_panel | 0 | 44 (44 counted in the log, one of which is its own summary line) | 0 |
| test_landing_dust_config | 0 | 157 | 0 |
| test_landing_dust_events | 0 | 27 | 0 |
| test_layer_boundaries | 0 | 48 | 0 |
| test_light_dust_config | 0 | 110 | 0 |
| test_light_dust_state | 0 | 41 | 0 |
| test_locke_flow | 0 | 30 | 0 |
| test_locke_in_tablet | 0 | 28 (same as above, including the summary line) | 0 |
| test_locke_math | 0 | 10 | 0 |
| test_locke_signal | 0 | 8 | 0 |
| test_mome_window | 0 | 70 | 0 |
| test_save_files | 0 | 83 | 0 |
| test_tablet_os | 0 | 30 | 0 |
| test_tablet_sounds (new) | 0 | 18 | 0 |
| test_walk_animation (new) | 0 | 31 | 0 |
| teach/starter E1 / E2 / E3 | 1 / 1 / 1 | 5 / 9 / 5 | 2 / 1 / 1 (assertion failures left in the exercises on purpose; they should fail) |
| teach/solution E1 / E2 / E3 | 0 / 0 / 0 | 7 / 10 / 6 | 0 |

| cost_effects (Assignment 6 particle cost, newly moved in) | 0 | measures only, no assertions | 0 |
| cost_drone_brains (Assignment 9), these two runs | 0 | 6 | 0 (47.7 / 44.2 µs per drone; one earlier run went over the 99th-percentile budget, see `PERFORMANCE.md` 3.1, 3.2) |

The numbers of the two cost scripts and the comparison with Assignment 6 / Assignment 9 are in `PERFORMANCE.md`. While moving in `cost_effects.gd` I found that in headless mode the player brain raised an error every frame (the interaction prompt asked for the keyboard layout), dragging the base scene to about 26 ms; fixed in `_interact_key_name()` in `player_controller.gd`; after the fix the base scene is about 0.57 ms; details in `PERFORMANCE.md` 2.3.

---

## Work block 6 (morning of 2026-12-21): materials to 0, parts crate, no hand swing while holding the tablet, new walk and run, repackaging

**Files changed / created** (all under `godot/` unless noted):
- Recipes `items/build/recipes/*.tres`: every material amount set to 0, the kinds kept; the description in `build_recipe_data.gd`.
- Parts crate: new `items/inventory/special/parts_box.tres` (10 × 100 slots); `item_catalog.gd` (`SPECIAL_DIR`, `data_path()`), `item_codec.gd`; `world/storage_box/storage_box.gd` (`take_only`, `closed` signal, `notify_closed()`, `is_empty()`); `player_inventory_source.gd` (`TAKE_ONLY`, `tablet_put_down()`, `_close_box()`, `_in_take_only_box()`); `player_controller.gd` (calls `tablet_put_down()` when the tablet is put down); `backend/gear/gear_service.gd` (save version 2, `parts_boxes`); `maps/base/base_map.gd` (`spawn_parts_box()`); `world/build/build_controller.gd` (dismantling now puts the parts into the crate); `localization/ui_text.csv` (`ITEM_PARTS_BOX_NAME`).
- No hand swing while holding the tablet: `TABLET_POSE_TRACKS` in `characters/human/humanoid/humanoid.gd` gained 6 right-arm bones.
- Player character animation: Codex took it to `xz_anim13.blend`; the whole `main_character.glb` re-exported (approved by me).
- Tests: `tests/test_game_loop.gd` (101 → 125), `tests/test_walk_animation.gd` (both hands still while holding the tablet; Codex added checks too, 31 in total).
- Records: `game-map/game-loop.md`, `inventory.md`, `player-tablet.md` (my design notes, Chinese, not in this repo); three revisions in `CHANGE-BRIEF.md`; ENV-PARTSBOX-01 in `SOURCES.md`; the GDD, TEST-REPORT sections 5 and 8.
- Export output (not in git): `build/` (the old one deleted first, then exported); everything in `export-logs/` replaced with this run's.

**Test commands:** same as above (`after-pack` used exactly the three commands above, each run twice). The export commands are in TEST-REPORT section 8.
**Can be relied on:** the two full runs match; the exported build starts from a path with Chinese characters, 0 errors, save beside the exe; 37 scenes have the same node counts in the project and in the pack.
**Not verified:** I later played a whole session of the exported build by hand, and it was the same as in the editor (2026-12-21).

---

## Work block 5 (night of 2026-12-21): start screen sitting on the steps, rail collision removed, run wired in, export

**Files changed / created** (all under `godot/` unless noted):
- `maps/subway_base/subway_base_layout.tscn`, `maps/drone_test/drone_test_layout.tscn`: deleted `Collision/Tracks/*/LeftRail`, `RightRail` (8 rail collision shapes).
- `maps/base/base_map.tscn`: `TitleSeat` moved to the steps (2, -0.77, 56.81), facing +Z; `TitleCamera` moved to (1.55, 0.45, 59.4).
- `xz_anim6.blend` (new, in the main-character Blender files, not uploaded): Codex's `xz_anim5.blend` + `sit_on_step`, `stand_up_from_step` (script in the session's temporary folder; parameters: hips 0.50 m back, the step sat on 0.17 m higher than the feet, hands placed at the measured knee positions). `xz_anim5.blend` has been restored to Codex's version.
- `tools/blender/export_main_character.py` (working-folder root): source file `xz_anim6.blend`; in the clip list the two platform-edge clips were replaced by `sit_on_step`, `stand_up_from_step`, and `run` was added. `assets/characters/main_character/main_character.glb` re-exported; the other 6 clips are byte-for-byte unchanged.
- `characters/human/humanoid/humanoid.tscn`: `Anim_sit` / `Anim_stand_up` now play the new clips; new `Anim_run` (0.6-second loop) placed at 6 m/s in the gait blend space; `[editable path="Visual/human_model/main_character"]` added at the end of the file.
- `characters/human/humanoid/humanoid.gd`: new function `_gait_time_scale()`; "platform edge" in comments changed to "steps".
- `game/start_menu/start_menu.gd`: the facing in `_orbit()` is now horizontal angle + pitch interpolation (points at the character the whole way through a 180-degree turn).
- `world/doors/test_door.tscn`: two `[editable path=...]` lines added at the end (door model, lock model).
- `export_presets.cfg` (new).
- Tests: `tests/test_game_loop.gd` (seat coordinates; building now tests "cannot place on top of a column"), `tests/test_walk_animation.gd` (the running part now tests `run`; start point and facing changed).
- Other comments: "platform edge" → "steps" in `player_controller.gd`, `boot.gd`, `game_flow.gd`.
- Records: `SOURCES.md` (ANIM-SIT-STEP-01, ANIM-STAND-UP-STEP-01, ANIM-RUN-01, the old two rows marked as no longer used, one row for the export templates), `game-map/game-loop.md` (start screen, rails, export and the "Editable Children" pitfall), `game-map/player-tablet.md`, a revision in `CHANGE-BRIEF.md`, `TEST-REPORT.md` sections 6, 8, 10, 11.
- Export output (not in git): `build/`; logs and lists: `export-logs/`.

**Can be relied on:** the exported build starts with 0 errors; 37 scenes have the same node counts in the project and in the export pack; the full test results are in the table above.
**Not verified:** the exported build has not been run on another computer. (I have played the exported build, and said the new sitting, standing up and running are "fine now".)

## Work block 4 (2026-12-21): audit, extraction-point marker, walk animation, tablet sounds

**Files changed / created** (all under `godot/` unless noted):
- `tests/test_drone_audit.gd` (new): the Assignment 10 audit, whether the drone can still see the player while the lock panel is open.
- `maps/drone_test/drone_test_layout.tscn`: a `Visual` under the extraction point (green marker on the floor + the text "Extraction point"); `UI_EXTRACTION_POINT` added to `localization/ui_text.csv`.
- `world/exit_points/extraction_point.gd`: the countdown spans the bottom edge, centred.
- `assets/characters/main_character/main_character.glb`: the whole file re-exported with `walk` added; the original 7 clips byte-for-byte unchanged. Source file `xz_anim4.blend` in the main-character Blender files (not uploaded, about 35 MB); export script `tools/blender/export_main_character.py` (working-folder root).
- `characters/human/humanoid/humanoid.tscn`: the animation tree root replaced with a blend tree `Locomotion` (`tablet` state machine + `gait` blend space + `gait_scale` + a lower-body-only `move`); `TabletSounds` node added.
- `characters/human/humanoid/humanoid.gd`: `walk_speed` 3.5 → 1.5 (my decision); the tablet state machine parameter paths gain one level, `parameters/tablet/...`; new function `_update_locomotion()`.
- `characters/human/humanoid/tablet_sounds.gd` (new), `characters/human/player/player_controller.gd` (new signal `tablet_screen_clicked`).
- `assets/audio/sfx_tablet_power_on.ogg`, `sfx_tablet_power_off.ogg`, `sfx_tablet_button.ogg` (new, cut and converted with ffmpeg from `design/sfx_sound/*.flac`).
- `tests/test_walk_animation.gd`, `tests/test_tablet_sounds.gd` (new).
- `tests/test_landing_dust_events.gd`: `MOVE_HOLD_FRAMES` 9 → 21 (the reason is in brief revision 2026-12-21, item 6; the assertion did not change).

**The next step can rely on:**
- Animation tree parameter names: `Humanoid.TABLET_PLAYBACK`, `MOVE_BLEND`, `GAIT_POSITION`, `GAIT_TIME_SCALE`. Adding a run animation = add a point at 6 m/s in `gait` (an `AnimationNodeBlendSpace1D`, horizontal axis 0–6 m/s) and change how the playback rate is worked out in `_update_locomotion()`.
- How to compare glb files: back up the old glb, compare the MD5 of the time and value data of every channel of every animation, plus node and mesh counts.

**Not verified yet:**
- The walk and the tablet sounds have only been checked with tests and numbers; on 2026-12-21 I said I had played the game and "apart from the animation I saw no problems"; when running, the feet slide (there is no run animation yet).
- The run animation was handed to Codex (the prompt was given to me in the conversation); not started yet.

## Work block 3 (2026-12-20): start screen

- Created `game/boot/`, rewrote `game/start_menu/`; added `open_title()` and `quit_game()` to `game/game_flow.gd`; added `TitleSeat` and `TitleCamera` to `maps/base/base_map.tscn`; the main scene in `project.godot` changed to boot.
- New player character animations `sit_platform_edge`, `stand_up_from_edge` (`xz_anim3.blend`).
- Section 1 of `tests/test_game_loop.gd` checks the start screen (focus, sitting, the camera turning behind the character after Start).
- Result: `after-title/`, the two full runs match, test_game_loop 92 → 101.

## Work block 2 (2026-12-20): resource loop

- Backpack, box and furniture data moved into the backend `GearService`; deploy point / map selection / map change (`GameFlow`); the raid map's exit door (Locke door) and 10-second extraction point; B to build and dismantle; saving (`SaveStore`, rules in brief section 3).
- New tests `tests/test_game_loop.gd`, `tests/test_save_files.gd`.
- Result: `after-loop/`, the two full runs match.

## Work block 1 (2026-12-20): baseline

- Before changing any code, the full suite was run twice and recorded in `baseline/`.

---

## Not done yet (in order)

1. (Done, 2026-12-21) The new movements are "fine now"; a whole session of the exported build played; declared export-ready; the exported build's zip goes into the Canvas archive.
2. The parts I write myself: "What I understand now" in each FRICTIONAL entry (the five supervisory capacities are written, 2026-12-21), and the [to fill in] / [to confirm] items in TEST-REPORT and the GDD.
3. Pause: not added (my decision, for co-op). Accessibility names on buttons (`accessibility_name`): not added; the report says so plainly (my decision).
4. Upload to the course repo: translate every file into English (the English SOURCES, the division-of-labour note and the five capacities go in too); `export_presets.cfg` has to be committed to the course repo (the working folder's `.gitignore` ignores it, so it is handled separately when uploading); the exe / pck are over 25 MB and stay out of git.
5. Two 4K films (done 2026-12-21; file names and SHA-256 in the README "Films" section; YouTube links filled in); tag `zhe-l-a10` (the plain `aN` tags belong to other students); clean-clone check (including teach/); SUBMISSION.md; ZIP.
