# CHANGE-BRIEF — Assignment 10: Final Project, from Brief to Export

> Status: version 1, settled on 2026-12-20, committed before any code for this assignment. Items marked **[to verify]** are things I test on this machine before writing the code that depends on them.
> My decision: the first thing to persist is the files on the tablet (2026-12-20). The save design I settled earlier still applies (my design notes, "Saving", 2026-11-25; Chinese, not in this repo).
> Assignment rule: the save rules are written before the code, and this brief is committed before the first prompt that asks an agent to write code.
> Translated from my Chinese original. "GDD" is my original design document (Chinese .docx, not in this repo); "my design notes" are my per-topic design notes (Chinese, not in this repo). Paths inside the game project are relative to `godot/`.

## 0. What this assignment builds (scope)
Make the core loop from GDD 1.5 playable for one full round (my decision, 2026-12-20; details in my design notes, "game loop"):
**Base** → walk into the `SouthLeft` tunnel, an interaction prompt "F: Deploy" appears → press F, a map-selection screen opens (not on the tablet) → arrive in the **raid map**, spawned at `SouthRight` → pick up materials, avoid the drone → open the door at the `SouthLeft` tunnel mouth with Locke → extract back to the base (spawned at `SouthRight`) → save → press B to build furniture from the materials (no workbench this time) → next round.
Plus the start menu the assignment asks for (GDD 10.4: the game has no in-game pause, so only a start menu) and a Windows export preset.

**What this assignment adds or changes:**
1. The backpack and box data move off the player node into the backend (my project rule 6a: the backend hands gear over at the start of a raid and settles it afterwards), so they survive a map change.
2. The deploy point ("F: Deploy"), the map-selection screen, the map change, and the spawn points on both maps.
3. Raid map: a Locke door at the `SouthLeft` tunnel mouth as the exit; materials to pick up.
4. Saving (section 3).
5. Building with B.
6. Start menu.
7. Walk animation and tablet sounds (my decision, 2026-12-20: after the loop is done, before the films are made):
   - Walk animation: add a walk clip to the xz rig in Blender, then add animation layering in Godot (upper body holds the tablet, lower body walks), so the player can walk while holding the tablet in one hand instead of sliding. The Assignment 7 tablet animations and state authority do not change; if an Assignment 7 test has to change, the reason is written here first.
   - Tablet sounds: the three sounds accepted in Assignment 2 (power on `sfx_power_on`, power off `sfx_power_off`, button press `sfx_botton_press`; the FLAC originals were uploaded in `../assignment-2/walker-survival-shooting/design/sfx_sound/`) are converted to OGG in `assets/audio/` and played on tablet power on, power off and button press. Sound is presentation only: a missing or muted sound changes nothing that happens in the game.
8. `export_presets.cfg` (done last, see section 4).

**What does not change:**
- The layers built in earlier assignments: the Assignment 3 assets, the Assignment 5 shaders and materials, the Assignment 6 dust effects and light switch, the Assignment 7 tablet animations and state authority, the rules of the Assignment 9 drone brain (A9 brief R1–R12), the tablet system and its apps.
- Every existing test still passes; before touching anything I run them all once and record the baseline. If a test has to change, the reason is written here first.

## 1. Element: the drone in the raid map
- **Same technique:** the Assignment 9 finite-state-machine brain (Patrol → Suspicious → Discovered); "seen or not" is still computed as distance → angle → rays, with no rule changes.
- **Where it works:** the raid map. `maps/drone_test/drone_test_layout.tscn` is already a copy of the subway map with the drone, the ceiling lights and the switch, and the player already spawns from the `SouthRight` tunnel. **It is used directly as the raid map** (my decision, 2026-12-20): the file is not renamed or moved, so `tests/test_drone_brain.gd`, which loads it, does not change. After the exit door and the materials are added, the Assignment 9 tests are rerun and must give the same results as before.
- **What changes once other systems are around it:**
  1. Exit door: while closed, its collision box is on the world layer and blocks rays; once open, it does not.
  2. Pick-ups and boxes: boxes are solid, block rays, and the player can hide behind them; whether loose items on the floor block rays has to be checked.
  3. Map change: every entry into the raid map is a new scene, and the drone starts in Patrol.
  4. The player doing something else: opening the backpack on the tablet (holding the tablet in both hands means no walking, so it counts as "standing"), opening a box, using Locke, looking at the lock panel (the camera cuts to the lock and the player's body is hidden locally). None of these was touched by the Assignment 9 tests.
  5. Bullet damage: **not connected this time** (my decision, 2026-12-20: I have not designed the medical system at all). When the drone discovers the player it still fires (muzzle flash, tracer, gunshot), but it does no damage, as in Assignment 9. So there is no death this time and no death rule is needed. The "failure and recovery" the film must show is Locke's "unlock failed → unlock again" (my decision, 2026-12-20): unlocking at the exit door, walk out of range halfway → "Unlock failed" → back to searching after 3 seconds → walk back and unlock it, the door opens, extract to the base.
- **The audit the assignment asks for** (a case neither the Assignment 9 tests nor the agent's tests cover): "while the player is looking at the lock panel, can the drone still see them?" (Claude's suggestion; my decision, 2026-12-20: the audit checks this. The exposed fraction p in a door frame or behind a box is not part of it.) Looking at the lock panel calls `Humanoid.set_hidden_locally(true)`, which hides the player's body on this machine, while the nine ray points hang on bones. "Hidden locally" should be presentation only and must not make the player invisible to enemies, but Assignment 9 had no locks and never tested it. The audit follows the Module 14 pattern: put the player inside the drone's discovery zone, open the lock panel, measure p and the state.

## 2. Test contract
Tests **read only** these observable things:
- Drone: the read-only `get_state()`, plus the positions of the drone and the player. The player is either a fixed fixture or driven by a scripted intent per frame, with positions printed (as in the Module 14 guard test).
- Backpack and boxes: only through the backend's query functions (which return copies), never the backend's variables.
- Save: the contents of the files on disk, plus the backend's query functions.
- Map change: the current scene's `scene_file_path`, and whether the player is near the spawn point.
- Building: the list of placed furniture and the material counts left in the backpack, both from the backend; the result a placement request returns when it does not fit.
- Menu: the control holding focus (`get_viewport().gui_get_focus_owner()`) and which scene is showing.

Tests **never read**: internal variables starting with an underscore, internal timers, or frame-luck values such as "the frame on which the first path arrives". Tests never touch the player's real `user://` save (3.7) and never use `OS.execute()`.
**Time mode:** tests that count frames run with `./scripts/run-test.sh <test> 60` (`--fixed-fps 60`); there are no sound or network tests this time, so no `realtime`. Every test runs at least twice and must give the same result.

## 3. Save rules (settled before the code)

### 3.1 What is saved and what is not
> **One save file per kind** (my decision, 2026-12-20): the tablet's files, the backpack, the base's boxes and the built furniture each get their own JSON file. The rules in 3.2–3.8 **apply to each file on its own**: each has its own version, each reads its version first, is validated on its own, and is written to a temp file and renamed; a broken file affects only itself and the others load normally. What the backpack, box and furniture files hold is added to this section after the backpack moves into the backend (section 0, step 1). The tablet's files come first below.
>
> Separate files bring a new problem: they are written at the same moment (3.3), so a power cut halfway could leave one new and one old. For example, right after moving an item from the backpack to a box, the backpack is saved and the box is not, and the item is gone; the other way round, there is one extra. The rule (Claude's suggestion, my decision, 2026-12-20): one save writes every `.tmp` first, and only when all of them succeeded are they renamed one by one (if one failed, none is renamed, and all stay at the previous save), so only the short "halfway through the renames" window can go wrong; every file also carries the same "save number", and if the numbers do not match on load, the game warns once and loads normally.

**Saved:** the data in the backend FileService (`computer_system/backend/files/file_service.gd`) that changes and cannot be recomputed.
- Every entry (drive, folder, file, trash): `uid`, `parent_uid`, `kind`, `name`, `def_id`, `content` (text the player wrote), `ink` (red-pen layer), `trash_from`, `trash_from_path`
- The next id `_next_uid`
- Each tablet's list of mounted drives `_mounted_drives`
- Each tablet's desktop, software and new_file folder ids (`_desktop_uids`, `_software_uids`, `_new_file_uids`)
- The id of the base computer's drive `_computer_drive_uid`
- Drive types `_drive_types`, each drive's trash `_trash_uids`
- Protected system folders `_system_folders` and built-in software `_system_files`
- The test tablet's id `_test_tablet_uid` (temporary; later replaced by the player's own tablet)

**Not saved** (the three middle items decided by me, 2026-12-20):
- The definition cache `_definitions`: reloaded from the `.tres` files.
- The "where is each software" table `_software_places`: it is computed from the entries, so after loading we call `_record_all_software_places()` once to rebuild it.
- Clipboards `_clipboards`: on Windows and Linux the clipboard is empty after a shutdown too.
- The tablet system's UI: which windows are open, where they are, and text in the Thought Pad memo that was **not saved**. Unsaved text is gone after a restart, like shutting Windows down without saving.
- Things in the game world (lights, doors, locks, where the player stands): not in this file. The backpack, boxes and furniture are in their own files.

### 3.2 Path and format
- **Paths:** `user://save/tablet_files.json`; the others are `backpack.json`, `base_boxes.json` and `base_furniture.json` in the same `save/` folder (my decision, 2026-12-20). On Windows that is `%APPDATA%\Godot\app_userdata\project_survival_shooting\save\tablet_files.json`; the folder name comes from `config/name` in `project.godot`, so renaming the project moves the saves.
- **Format:** JSON (decided 2026-11-25). The first field is the version, `"version": 1`, followed by the items in 3.1.
- **Numbers:** Godot's JSON parser reads every number as a float. All ids are converted back to integers after loading; an id that is not a whole number (e.g. 3.5) counts as corrupt.
- **The red-pen layer goes inside the same JSON** (my decision, 2026-12-20): each file's red-pen layer is still PNG bytes, encoded as Base64 text in that entry's `ink` field; an empty string means nothing was drawn.
  - Why: the assignment requires "write a temp file, then rename it over". The earlier plan of one PNG per file would mean several files that cannot be swapped in one step, so a power cut or a failed write could leave the JSON and the PNGs out of step. With everything in one JSON, the tablet save is one file and one rename swaps it.
  - Cost: the file is about a third larger, and the images cannot be seen in a text editor.

### 3.3 When to read and when to write
- **The backend does not know the save path by itself.** `FileService._ready()` still builds the preset starting content, so tests and F6 debug scenes are unaffected.
- **The game's front door hands it the path:** when "Start" is pressed in the start menu, before the game scene loads, the menu calls a backend function (working name `use_save_file(path)`). The backend reads the save then: on success the whole preset content is replaced; on failure, see 3.5. It is swapped during the menu because the tablet system and the player do not exist yet, so the first thing they ask for are the ids from the save.
- **A run that was never handed a path (every test, every debug scene) neither reads nor writes.** This is the assignment's "the save path is injectable, and test mode saves nothing unless the test sets a path".
- **When to write** (my decision, 2026-12-20): all save files are written together at three moments only:
  1. when leaving the base for the raid map (after the map-selection screen is confirmed, before the scene changes);
  2. when extracting successfully from the raid map back to the base;
  3. every 10 minutes while in the base (autosave). 10 minutes is a feel value, so it is an adjustable `@export` (my project rule 1a), and tests can shorten it.
- What follows from that (written by Claude from the three moments, reviewed by me):
  - **Nothing is saved inside the raid map.** Tablet files changed and items picked up there are saved only on a successful extraction to the base. A crash or forced quit in the raid map puts the next session back at the moment of leaving.
  - Closing the game normally in the base loses nothing (next item); only a crash or forced quit loses up to the last 10 minutes.
  - "Save" in the Thought Pad only stores into the backend's memory; it reaches the disk at the next save moment.
- **When the game is closed** (my decision, 2026-12-20): GDD 10.4 says there is no in-game pause menu, so the player can only close the window. Closing the window in the base saves first, then closes (Godot notifies us before the window closes); closing it in the raid map does not save, the same as a crash, back to the moment of leaving.
- The command to save is sent to the backend by the host layer (the scene-change code and the timer in the base); the backend writes as in 3.4–3.6 and never decides by itself when to save. A failed write is handled as in 3.5 and changes nothing that happens in the game. The save and load code lives in the backend (system layer), out of reach of the app layer.

### 3.4 Read order (each step must pass before the next)
1. The file does not exist → handled as "no save".
2. The file cannot be read as text → corrupt.
3. It does not parse as JSON, or the top level is not a dictionary → corrupt.
4. **Read `version` first, before looking at any other field.** Missing or not an integer → corrupt; greater than the current version → newer version; smaller → migrate one version at a time (there is only version 1 now, so nothing to migrate yet).
5. **Validate the whole file.** Everything is built in temporary variables first; the backend's live data is not touched:
   - Every field in 3.1 is present with the right type.
   - Every entry: `uid` is an integer ≥ 1 and unique; `kind` is one of drive, folder, file, trash; `parent_uid` is 0 (drives only) or another entry's id; `name` and `content` are strings; `def_id` is a string (non-empty only for files); `ink` decodes (empty = nothing drawn); `trash_from` is an integer; `trash_from_path` is an array of strings.
   - Following `parent_uid` upwards never loops and always ends at a drive.
   - `next_uid` is greater than every id, so new ids never collide with old ones.
   - Every id named in the mounted-drive lists, desktop / software / new_file, the computer drive, drive types, trashes, system folders and built-in software, and the test tablet exists and has the matching kind (e.g. a desktop must be a folder; a drive type is only tablet / computer / removable).
6. Only when everything passes are the temporary variables swapped into the backend in one step, and the "where is each software" table rebuilt.
- **Missing definition** (a `def_id` in the save no longer exists in the game, e.g. a file type removed later): not corrupt (Claude's suggestion, my decision, 2026-12-20). The file is loaded as normal with one warning in the Output panel; it is treated as "no definition", as today, and cannot be opened.

### 3.5 What happens on errors
Whatever goes wrong, the game only warns and never blocks; it stays playable.

| Case | How it is recognised | What the backend does | What the player sees | Does this session still write? |
|---|---|---|---|---|
| No save | The file does not exist | Uses the preset content (a first play looks like this) | Nothing | Yes: the file is created at the first save moment |
| Corrupt | One of steps 2–5 in 3.4 fails | The backend is untouched and keeps the preset content; the bad file is renamed to `<name>.json.corrupt` (e.g. `tablet_files.json.corrupt`) and kept, not deleted; an existing `.corrupt` is replaced by the new one | Warning: the save could not be read, a new start was used, the broken save is kept at … | Yes: a new save; the bad file has been renamed and kept |
| Newer version | `version` is greater than the game's | Not read; the backend is untouched | Warning: this save was made by a newer version of the game; nothing will be saved this session | **No, for the whole session.** Whatever else changes, a newer save is never overwritten |
| Older version | `version` is smaller than the game's | Migrate one version at a time, then step 5 of 3.4; there are no older versions yet | — | Yes |
| Cannot write | The temp file cannot be opened, the write fails, or the rename fails | The backend's data in memory is unchanged; the game carries on | Warning: not saved. Shown on the first failure only, not repeated | Tried again at the next save moment |

- **Where warnings appear** (my decision, 2026-12-20): the backend emits a signal (e.g. `save_problem(reason)`), and the host layer shows a line in a corner of the game screen; `push_warning()` also writes it to the Output panel. It is on the game screen rather than the tablet because the backpack and box saves do not belong to the tablet, and the player must see it without raising the tablet. Warnings only display; they decide nothing.

### 3.6 Write steps (temp file first, then rename over)
1. Make sure the `user://save/` folder exists; create it if not.
2. Copy the data from 3.1 into a dictionary with `version` first, and turn it into JSON text.
3. Write it to `tablet_files.json.tmp`, close the file, and check there was no error.
4. Rename `.tmp` over `tablet_files.json`.
   - **[to verify]** whether Godot 4.7.2 on Windows can rename over an existing file. If it cannot, the old file has to be deleted first and then the rename done; a power cut in between would leave "only the .tmp", and a rule for reading that case would be needed.
5. In a session that found a "newer version", all of the above is skipped for the whole session.

### 3.7 Tests never touch the player's save
- **The main rule is in the code:** the one in 3.3, a backend with no path neither reads nor writes. The existing tests (e.g. the 105 file operations in `test_file_operations.gd`) never hand over a path, so **once saving exists, the existing tests save nothing anywhere** (one of the predictions the assignment asks for).
- **Save tests use their own temp folder:** `walker_save_tests/<test name>/` under `OS.get_temp_dir()`, deleted afterwards (my decision, 2026-12-20).
- **Backstop:** `scripts/run-test.sh` points `APPDATA` at `../scratch-appdata` for every test run. The assignment changes `HOME` on macOS, but on Windows `user://` lives under `%APPDATA%`, so changing `HOME` would do nothing.
  - **[to verify]** a small script that only prints `OS.get_user_data_dir()`, run once with and once without the changed `APPDATA`, to see whether the path changes; both outputs go into TEST-REPORT.
  - Side effect: Godot's editor settings and export templates also live under `%APPDATA%\Godot`, so import (`--import`) and export (`--export-pack`, `--export-release`) must **not** run with the changed `APPDATA`, or the templates are not found. Only tests get it.
- **Check that the real save folder did not change:** `run-test.sh` records the file list, sizes and modification times of the real folder `%APPDATA%\Godot\app_userdata\project_survival_shooting\save\` before and after the tests, and fails if anything changed (my decision, 2026-12-20). Only `save/` is checked, because every Godot run writes to `logs/` and `shader_cache/` at the same level.
  - Current state (checked 2026-12-20): the real folder holds only `logs/`, `objectdb_snapshots/` and `shader_cache/`; there is no `save/` yet.

### 3.8 Save tests (working name `tests/test_save_files.gd`, 60-frame mode)
1. **Round trip:** create a folder and a memo, write text, draw with the red pen, delete one to the trash, mount a drive → save → load into a fresh backend → every entry and every table matches (text, red-pen bytes, restore paths, mount lists), and new ids continue upwards without colliding with old ones.
2. **No save:** preset content, no warning; the file appears after one save command.
3. **Corrupt** (one file per kind): not JSON, half-written, `version` is a string, an entry's parent does not exist, parents loop, duplicate ids, undecodable red-pen layer → the backend is exactly as before the load, there is a warning, and the bad file has been renamed and kept.
4. **Newer version:** `version` 2 → not read; after several save commands the file has not changed by a single byte; there is a warning.
5. **Version read first:** a file with `version` 2 whose other fields are also broken → must be recognised as "newer version" (not renamed, not overwritten), not as "corrupt". This proves the version was read first. The Module 15 agent checked other fields first and overwrote a newer save.
6. **Cannot write:** make the path's parent an ordinary file (cannot be opened on any system) → the request still succeeds, the data in memory is right, there is a warning, the game does not block.
7. **Temp file:** after a write there is no `.tmp` left; an existing save has been replaced by the new one.
8. **No path, no IO:** several file operations without a path → nothing appears in the temp folder.
9. **Real save folder unchanged:** checked by `run-test.sh` (3.7).
10. **Save moments:** one save on leaving and one on extracting to the base; data changed in the raid map without extracting → the files did not change; the base autosave interval set to a few seconds → one save when it is due, none before.
11. **Files written together:** one save writes every file, each carrying the same "save number"; when one file's `.tmp` cannot be written, none is renamed (all stay at the previous save and still match each other), there is a warning, and the next save moment tries again.
- **HUMAN CHECK (done by me):** in the base, write a memo, save it, draw with the red pen → leave for the raid map (a save moment) → extract back to the base → close the game → reopen → the memo is still there, with its red pen.

### 3.9 Not in this assignment
- In co-op, host and client each keep a save, and the player is asked which to keep when they differ (decided 2026-11-25, later).
- Multiple save slots, automatic backups, cloud saves.

## 4. Export target and renderer
- **Target:** Windows desktop (the "Windows desktop build" from my Assignment 8 pitch).
- **Renderer:** Forward+, unchanged (the project has been Forward+ from the start; this machine runs D3D12). Windows desktop supports Forward+, so the renderer does not change, and none of the features the assignment lists (decals, compute shaders, particle trails, particle SDF collision) can break because of a renderer change. The Assignment 5 and 6 visual checks do not need redoing; every test is still rerun.
- **Preset:** one "Windows Desktop" preset that excludes `tests/`; `.godot/export_credentials.cfg` is never committed.
  - Note: `debug/` cannot be excluded as a whole, because `maps/test_all/base.tscn` uses `res://debug/vsync/vsync_toggle.gd` (V toggles vsync). What to exclude is decided after reading the `--export-pack` file list.
- **Export templates:** not installed when checked on 2026-12-20 (`%APPDATA%\Godot\export_templates` was empty). The 4.7.2 templates are about 1.3 GB; they are official Godot engine files, not assets, so they are not in the asset log; when used, they get one line in the tools / licences part of SOURCES (MIT).
- **When** (my decision, 2026-12-20): export comes last, after the resource loop, saving, building and the start menu are done (section 0, item 8). The templates are installed now (my decision, 2026-12-20; downloaded from Godot through the editor's "Manage Export Templates"), but the export itself still comes last. Whether I claim source-ready or export-ready depends on whether the export succeeds then and whether I have played the exported build myself.

## 5. Pitch ledger (what Assignment 8 said "will exist")
The list from the last section of `../assignment-8/pitch/PROJECT-BRIEF.md`, with the current state (each item confirmed by me on 2026-12-20).

| Assignment 8 said "will exist" | State | Evidence |
|---|---|---|
| Thought Pad memo: keyboard into the tablet, typing, right-click copy and paste, new, manual save, ask to save on close; red pen (draw, erase, undo) | Delivered, but undo became "clear" | My design notes (memo, steps 0–18); the Thought Pad has no undo button, it has "clear" instead (2026-12-09) |
| File operations: rename, delete, properties, read-only check | Delivered | My design notes (file operations) |
| A faction-testimony memo (read-only story document) and one task that gives only the final goal | Postponed | My decision, 2026-12-20: the story and the factions (GDD 2.2) are not written yet, so there is no testimony to put in; the player also has no weapons or similar systems yet, so there is little a task could ask. This time the resource loop comes first, because it proves the core gameplay best; tasks and testimonies are added on top of it later. The "final goal only, the player works out the way" style of task (as in games like S.T.A.L.K.E.R.) stays in the plan for later |
| One world-changing piece of software or process: a USB stick into the base computer, or the unlock minigame | Changed: the unlock minigame (Locke) was chosen; it opens the raid map's exit door | My design notes (Locke, game loop) |
| Walking with the tablet raised (needs animation layering and a walk animation) | Partly delivered: the player can walk holding the tablet in one hand (that is how Locke is used to find a lock), but there is no walk animation yet, so the character slides; with both hands on the tablet the player cannot walk | Confirmed by me on 2026-12-20; my design notes (Locke; player tablet) |
| A Windows desktop build, and a test report a stranger can rerun | Test report: yes; build: depends on the export at the end (section 4) | This assignment's TEST-REPORT and the clean-clone check |

## 6. Predictions
- **The gap the Assignment 9 tests miss, checked by the audit:** while looking at the lock panel the player is hidden locally; can the drone still see them (section 1)? Prediction: yes, and p is the same as without the lock panel. Reason: `set_hidden_locally()` only hides the visual node `_visual` (`characters/human/humanoid/humanoid.gd` line 253), and rays only see collision shapes, not visibility. Risk to verify: the nine ray points hang on bones inside the visual; if the bone pose stops updating while the visual is hidden, the points stay where they were when the lock panel opened.
- **Where the existing tests save once saving exists:** nowhere. They never hand over a save path (3.7).
- **Files a clean-clone import creates but that are not committed:** the whole `.godot/` folder (import cache, uid cache, shader cache) and the `*.translation` files generated from the translation CSV (already in `.gitignore`; in the Assignment 9 clean clone the first import printed errors about them and the second was clean). The `.uid` and `.import` files are committed; after the import `git status --short` should be empty.
- **Without templates:** `--export-release` fails, reporting that the export templates are missing (expected under `%APPDATA%\Godot\export_templates\4.7.2.stable\`); whether the exit code is non-zero is **[to verify]**. `--export-pack` does not need templates and still writes the pack, whose file list we inspect.

### Predicted failures (at least 3) and how each is checked
1. **The backpack is lost after a map change** (the data still lives on the player node) → test: put an item in the backpack, change to the raid map and back, the item is still there in the backend's query.
2. **Old tests write into the player's real save** (the Module 15 agent did this) → `run-test.sh` compares the real `save/` folder before and after; once saving exists, every old test is rerun.
3. **Other fields checked before the version, so a newer save is overwritten** (Module 15) → test 5 in 3.8.
4. **The exit door or floor items make the drone see through things or go blind:** the open door still blocks rays, or an item's `Area3D` counts as cover → a raid-map test measures p with the door open, closed, and standing next to floor items (this is not the audit; the audit only checks the lock panel, see section 1).
5. **Building can place furniture inside a wall or overlapping other furniture** → test: request a placement where furniture already stands and inside a wall; the result is "does not fit" and no materials are spent.
6. **The start menu has no focus at launch, so the keyboard cannot use it** → test: on the first frame after the scene starts, focus is on the "Start" button; then a scripted key press goes through Start.
7. **The export pack contains the tests** → read the `--export-pack` file list; it must not contain `tests/`.
8. **Renaming over the old save fails on Windows** → step 4 of 3.6, verified before the code is written.

## Revision history
(Changes after this commit go here; version 1 above is not rewritten.)
