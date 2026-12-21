# TEST-REPORT — Assignment 10 (first draft)

- **Revision:** game source = course-repo commit `ea8df69b` (the English repository copy of my working folder on 2026-12-21; the films are made from it); the documents are in the commit after it. [to fill in: tag `zhe-l-a10`]
- **Engine:** Godot 4.7.2.stable.official (`ed1daf0bf`)
- **Renderer:** Forward+ (never changed; brief section 4)
- **OS:** Windows 11 Home China 10.0.26300, D3D12
- **Date:** 2026-12-21

Every test is run with `./scripts/run-test.sh <test>.gd 60 [timeout]` (60 = a fixed 60 frames per second, every frame's delta is 1/60 s). The wrapper points `APPDATA` at `../scratch-appdata`, and compares a content fingerprint of the player's real save folder `save/` before and after the run (brief 3.7).

---

## 1. Fresh clone

[to fill in: done after tagging. Clone the tag into an empty folder → the `--import` log → `git status --short` → the output of every test → `timeout 120 godot --headless --path godot --quit-after 120` → `godot --version`.]

Prediction (brief section 6): the import creates the whole `.godot/` folder and the `*.translation` files generated from the translation table; none of these are committed. `.uid` and `.import` files must be committed, so after the import `git status --short` should be empty. In the Assignment 9 fresh clone, the first import reported `.translation` errors and the second was clean; this time I check whether that is still the same.

## 2. Teaching project (Assignment 9's teach/)

Run in my working folder (2026-12-21, two runs, identical; `after-walk-sound/`):

| Check | starter (should fail on assertions) | solution (should all pass) |
|---|---|---|
| `check_e1_suspicious_to_patrol.gd` | exit code 1, 5 pass 2 fail | exit code 0, 7 pass |
| `check_e2_discovered.gd` | exit code 1, 9 pass 1 fail | exit code 0, 10 pass |
| `check_e3_run_distance.gd` | exit code 1, 5 pass 1 fail | exit code 0, 6 pass |

The same numbers as the fresh clone of the Assignment 9 tag `zhe-l-a9`. [to fill in: run again in the a10 fresh clone.]

## 3. Renderer

Always Forward+, never changed, so the Assignment 5 and 6 visual checks do not need to be redone (brief section 4). The whole test suite was rerun anyway (section 5).

## 4. Game AI (Assignment 9's patrol-drone state machine, now in the raid map)

- **In the real game:** the raid map `maps/drone_test/drone_test_layout.tscn` (the Assignment 9 test map, which the brief decided to use directly as the raid map). The main character enters this map after setting out from the base; the drone patrols the platform. Around it there are now saves, the backpack, the extraction door, and materials to pick up.
- **Its tests, run repeatedly, fixed 60 fps:** `test_drone_brain.gd` 51 checks, 51 pass 0 fail in both runs of the whole suite; `cost_drone_brains.gd` 6 checks: after fixing the headless error it was run 7 more times; 6 runs passed fully, 1 run (inside the second run of the whole suite) had a 99th percentile of 2111 µs for the 10-drone total, over the 2000 µs budget; 3 separate reruns all passed (`PERFORMANCE.md` 3.1). Test contract: read only `get_state()`, the positions of the drone and the main character, and the result of the central calculation `DroneSight`; never the brain's internal variables (brief section 2).
- **Our own audit:** `tests/test_drone_audit.gd`, 14 checks, passed in both runs. Output excerpt:

```
== Audit: can the drone still see me while I look at the lock panel ==
  Panel closed: drone camera (-5.0, 0.276073, 59.19856), main character (-5.0, -1.499002, 65.62837), distance 6.53 m, suspicious zone exposed 1.000, discovered zone exposed 1.000, level 2
  Panel open: drone camera (-5.0, 0.276073, 59.19856), main character (-5.0, -1.499002, 65.62837), distance 6.53 m, suspicious zone exposed 1.000, discovered zone exposed 1.000, level 2
  PASS  With the panel open, the real brain entered "discovered"
== Audit: do the sight points still follow the animation while hidden ==
  Head above the feet: standing 1.376 m, sitting after being hidden 0.635 m
== Also: extraction door closed and open ==
  Door closed: ... suspicious zone exposed 0.000, discovered zone exposed 0.000, level 0
  Door open: ... suspicious zone exposed 1.000, discovered zone exposed 1.000, level 2
```

  (The test prints these lines in Chinese; the excerpt above is translated.)

  Conclusion: the prediction in brief section 6 was right: hiding the local main character only affects the picture, not what enemies see; while hidden, the skeleton keeps updating as usual.
- **HUMAN CHECK: playing against it** I played against it (2026-12-21: standing at the edge of its view, hiding behind a pillar, coming out while it was suspicious), and I said: "Played it, normal." The drone's shots do not reduce health; that is the current design (see my words in section 6).

## 5. Saves

- **Test:** `tests/test_save_files.gd` 83 checks, passed in both runs. Sections: one round trip; no save; damaged (not JSON, only half written, `version` is text, parent does not exist, parent loop, duplicate IDs, red-pen layer cannot be decoded); version update and "read the version first" (`version` is 2 and other fields are also broken → treated as a version update, not renamed, not overwritten); cannot write (one level up in the path is an ordinary file); temp file renamed into place; no path given → no read and no write; several files written together (if one of them cannot be written, none is replaced); IDs that do not match, definitions not found.
- **When saves happen:** `tests/test_game_loop.gd` (one save on setting out, one save on extracting back to the base, no save if something changed in the raid map without extraction, base autosave at its interval).
- **Parts crate (2026-12-21):** `test_game_loop.gd` checks the save of the parts crate that appears after a piece of furniture is taken apart, that it is still in place after loading, and that the parts inside are still there; once it is emptied and the tablet is put down, it is removed from both the map and the save. Equipment save version 1 → 2; `test_save_files.gd` still passes all 83 checks (version 1 saves load as usual).
- **Tests do not touch the player's real save (Windows):** verified that the `APPDATA` override works (brief 2026-12-20 revision, item 4: `OS.get_user_data_dir()` changes from the Windows user `AppData/Roaming/...` folder to a scratch folder on my machine); `run-test.sh` compares the md5 of every file in the real `save/` folder before and after each test, and nothing changed in either run of the whole suite.
- **HUMAN CHECK: close, reopen, confirm** I tried it (2026-12-21): write a memo, draw with the red pen → set out → extract back → close the game → reopen: "Tried it, everything is still there."

## 6. The whole game

- **A full run I played myself:** 2026-12-21, I said: "I have already played the game; apart from the animation, I have not seen any problems so far." I added (2026-12-21): "I tried every piece of furniture, I mean, as things are now, I tried every single piece of furniture, ah, tried every one, and what I saw was basically all normal. The drone is normal too, except right now the drone's shots don't take away health, uh, because there's no way around it, that's how I've designed it for now. To be honest I haven't really figured out what the medical system should look like, so, so this thing gets put aside for now, I mean damage gets put aside for now. We've mainly put our effort into collecting supplies, solving puzzles, and the key thing is interacting with the computer. And the biggest feature is, if you play this game, compared with other extraction games, its biggest feature is still about the tablet. So a lot of what I'm doing now is directly related to the tablet, to put the focus on showing my tablet gameplay, and there's no way around that."
- **Problems found in the earlier run and how they were fixed (one round of see → fix → check again):**
  1. When I played, I could not extract (2026-12-21). Claude used a script to make the main character really walk into the extraction zone: with the door open, the countdown starts 0.2 s after walking in, and after 10 s you are back in the base, so the logic works; the cause was that the extraction point had no marker and the countdown was not centred. Fix: a green marker and the words "Extraction point" on the ground, and the countdown centred at the bottom of the screen. Check again: `test_game_loop` all 101 checks pass; screenshots show the marker and "Extracting... 8 seconds left".
  2. The start screen's camera turn passed through the main character's body (2026-12-20, seen in a screenshot). Changed to an arc around the main character (`_orbit()` in `start_menu.gd`), confirmed again with screenshots.
  3. A walk speed of 3.5 m/s did not match the footstep sound I decided on, "one step every 0.5 s" (each step would have to be 1.75 m). I decided to change it to 1.5 m/s; the test measured the planted foot moving back at 1.51 m/s, no sliding.
  4. I looked at the start screen (2026-12-21): the sitting pose on the platform edge looked bad, and getting up was "very, very, very ugly"; the rails were too low and blocked the way, so you could only jump over them. Fix: sit instead on the steps leading from the central platform down to the right-hand track, and stand straight up without moving the feet (new animations `sit_on_step`, `stand_up_from_step`); all 8 rail collisions deleted. Check again: opened a window and took screenshots of the start screen and of the camera turn at 0.35 / 0.7 / 1.5 s, and found the camera did not point at the main character halfway through the turn (turning 180 degrees from straight in front to straight behind; the path of the old quaternion-based turn was erratic); changed to turning the horizontal angle and the position around the main character together, and confirmed with new screenshots that it points at the main character the whole way (halfway through, the lower body is hidden by the platform edge); `test_game_loop` 101 checks and `test_walk_animation` all pass. I looked at the new sitting and getting up (`xz_anim13`): "It's fine now."
  5. Running (the `run` made by Codex) was connected to the game; before, running was the walk played 4 times faster, and the feet slid. Check again: in `test_walk_animation`, at 6 m/s only `run` is left, played at 1x speed, and over one cycle the right foot swings 1.009 m front to back. I looked at the running (`xz_anim13`): "It's fine now."

## 7. Menu (start screen)

- **Keyboard:** as soon as the start screen appears, focus is on "Start game" (section 1 of `test_game_loop.gd` reads `gui_get_focus_owner()`); after the script presses "Start game", the main character stands up, the camera turns to behind them, and they can walk. The arrow keys move between "Start game" and "Quit", Enter presses.
- **Pause:** there is no pause menu in the game — my GDD 10.4 decided there is no pause (brief 3.3). So of the assignment's "start, play, pause, quit with the keyboard", the "pause" item does not exist and is not added (the assignment asks for "a start menu or a pause menu"; we built the start menu). My reason (2026-12-21): "I don't know where it says pause, okay? Think about it, most online multiplayer games don't have pause in the first place, and this game of mine has been designed with multiplayer in mind from the start, so pause is something it will never have. After all, if it's multiplayer, how would you change different people's time, right?"
- **Quit:** the start screen's "Quit" button (saves first when in the base); during play the only way is to close the window (closing in the base saves first; closing in the raid map does not save).
- **Screen reader / accessible names:** the buttons have no separate `accessibility_name`; they use the text on the button; not tried with a screen reader. I decided (2026-12-21): write it as it is, do not add one.

## 8. Export

- **Target and preset:** Windows desktop, x86_64, renderer Forward+ (not changed). `godot/export_presets.cfg`: one preset "Windows Desktop", exports all resources, excludes `tests/*`, pck not embedded (two files, exe + pck), exe icon not changed (`application/modify_resources=false`, rcedit not needed). There is no `.godot/export_credentials.cfg` (this preset has no signing and no password, so it is not created).
- **Export templates:** the official Godot 4.7.2 templates, installed on 2026-12-20 with the editor's "Manage Export Templates" in `%APPDATA%\Godot\export_templates\4.7.2.stable\` (MIT, recorded in the tools table of SOURCES).
- **`--export-pack`:**
  ```
  Godot_v4.7.2-stable_win64_console.exe --headless --path godot --export-pack "Windows Desktop" ../build/walker-survival-shooting.pck
  ```
  Exit code 0 (log `export-logs/export_pack.log`). File list `export-logs/pack_listing.tsv` (written by reading the pck directory ourselves; first line: pack format 4, Godot 4.7.2, 482 files).
  - What should not be in it: `tests/` 0 files (predicted failure 7 in section 6 did not happen); no `.blend`, no `.md` from `game-map/` (my design notes, Chinese, not in this repo).
  - Included but not affecting the game: 27 files under `debug/` (the separate debug scenes and stand-in entry points of several apps, `vsync_toggle.gd`). Not excluded, because the all-tests map `maps/test_all/base.tscn` uses the vsync toggle; the game flow (boot screen → base → raid map) never opens them.
  - Everything that must be there is there: `project.binary`, the boot screen, the base and the raid map, the main-character model (the imported scene of `main_character.glb` and its 5 textures), translations (`ui_text.en.translation`, `ui_text.zh_CN.translation`), the tablet system and its apps, sound effects.
- **`--export-release`:**
  ```
  Godot_v4.7.2-stable_win64_console.exe --headless --path godot --export-release "Windows Desktop" ../build/windows/walker-survival-shooting.exe
  ```
  Exit code 0 (log `export-logs/export_release.log`). Produces `walker-survival-shooting.exe` (109,268,480 bytes) and `walker-survival-shooting.pck` (39,162,420 bytes).
- **A problem found and fixed during export:** the first exported build reported two "node not found" errors when run (the tablet `TabletDevice`, the first-person head `FirstPersonHead`). Digging in: the `humanoid` scene in the exported pack had only 8 nodes left; the 59 nodes attached inside the model instance (the tablet, the first-person head, 9 sight points, 15 hit zones) were all dropped; the lock on the exit door `test_door` was the same. The cause: these instances did not have "Editable Children" turned on (`[editable path=...]`). In the editor and in the tests everything worked, so the automated tests could not catch it. After adding those three lines and exporting again, **the node counts of 37 scenes instantiated in the project and in the exported pack are exactly the same** (`export-logs/scene_node_counts_project.tsv` and `..._pack.tsv` are identical line by line). Had this not been found, in the exported build the drone could not see the main character, the door would have no lock, and extraction would be impossible.
- **Running the exported build:** with APPDATA pointed at a temporary folder (not touching my real save), recorded 90 frames with Movie Maker:
  ```
  walker-survival-shooting.exe --write-movie <temp folder>/f.png --fixed-fps 30 --quit-after 90
  ```
  Exit code 0; the log `export-logs/run_exported.log` has 0 ERROR / SCRIPT ERROR lines; the recorded picture is the start screen: the main character sitting on the steps, "Start game", "Quit". Claude did not really play the exported build with the keyboard (driving the exported build automatically can only record the picture, not press keys).
  - **HUMAN CHECK:** I said (2026-12-21) "I've already played the version that wasn't exported" — what I played by hand was the working version run in the editor, not the exported exe. Later (the same day, after re-packing) I said "Played it": I played the exported exe by hand. I played a full run from the start screen, the same as in the editor, and saw no problems.
  - **Saves kept in the game folder (2026-12-21, decided by me):** copied the exported folder into a folder with a Chinese name in the scratch area, put a broken `backpack.json` in `save\`, and ran it with `APPDATA` pointed at a temporary folder: the broken file was renamed to `.corrupt` next to the exe (`export-logs/run_save_location_1.log`). Then moved the whole folder one level deeper, renamed it, put a broken `tablet_files.json` in it and ran again: it was likewise renamed in the new location (`run_save_location_2_moved.log`). In both runs the temporary `APPDATA` had no `save` folder, only Godot's own `logs/`, `shader_cache/`, `vulkan/`. This only proves that reading and renaming happen next to the exe; normal save writing (closing the window, autosave) was not run separately in the exported build; the writing code uses the same folder as the reading, and was tested by `test_save_files.gd` (83) in a folder at an arbitrary absolute path.
- **Re-packing (2026-12-21 morning, I said "pack it"):** first deleted the old `build/`, ran the whole suite twice (`after-pack/summary.tsv`, both runs identical; `test_game_loop` 125, `test_walk_animation` 31, the rest the same as at the earlier export), then import, `--export-pack`, `--export-release` (all exit code 0, 0 ERROR lines in both logs). 482 files in the pack (plus the item definition of the parts crate), 0 in `tests/`; the node counts of the 37 scenes in the project and in the pack are still identical line by line. The exported build run under a Chinese-named path for 90 frames: exit code 0, 0 errors, the recording shows the start screen; the broken `backpack.json` was renamed next to the exe; after moving to another folder and renaming it, the broken `tablet_files.json` was renamed in the new location too (`run_exported.log` / `run_save_location_1.log`, `run_save_location_2_moved.log` are all from this time). The exe is byte-for-byte the same as last time (same template).
- **Export of this repository copy (2026-12-21, before upload):** everything above was done on my working copy, whose comments are in Chinese. The files in this folder were then translated (comments, test messages, scene descriptions, and the English item names in `items/inventory/item_text.csv`, whose English column still held Chinese names), so the export was redone from this English copy with the same commands plus `--language en` (so the editor prints English): `--export-pack` and `--export-release` both exit code 0, 0 ERROR lines (`export-logs/export_pack.log`, `export_release.log`); 482 files, 0 in `tests/` (`export-logs/pack_listing.tsv`); the 37 scene node counts are identical in the project and the pack (`scene_node_counts_*.tsv`); the exported build run in an ASCII path with a temporary APPDATA for 300 frames: exit code 0, 0 errors (`export-logs/run_exported.log`). The logs of the working-copy runs (Chinese-named path, save next to the exe) print Chinese and are not uploaded. **The Canvas package is this English-copy export** (SHA-256 below); the working-copy build I played differs from it only in comments and the English item names.
- **SHA-256 of the English-copy export** (`export-logs/sha256.txt`, the package given to the instructor):
  - `walker-survival-shooting.exe`: `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562` (the same template, byte-for-byte the same as the working-copy exe)
  - `walker-survival-shooting.pck` (39,185,732 bytes): `c56e9a76f23b0f2c95b0324c1a5992219d6458f1f8183d9d7147762ddd6701ab`
  - `walker-survival-shooting-windows.zip` (64,697,183 bytes): `d67399c4f10be64f9a60043aed02449fad8f49f789d356136065ede7f0f5e0ea`
- **SHA-256 of the working-copy export** (the build I played by hand; for the record):
  - `walker-survival-shooting.exe`: `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`
  - `walker-survival-shooting.pck` (the export-release and export-pack copies are the same; re-exported on the morning of 2026-12-21 after adding the parts crate, setting materials to 0, the tablet-holding hand not swinging, and the new walk/run animations): `1c48c73d80f258c50c818ab94f547b35bc10ef8d090766cf4f6727c31fc0e2b3`
  - `walker-survival-shooting-windows.zip` (exe + pck packed together, inside a `walker-survival-shooting/` folder, 64,691,868 bytes): `af278b6c3b09082da142098076cd5099a172f13b9270852f372aae907c9a3097`
- **Can it be declared export-ready:** the export commands succeeded, the pack was checked, the exported build starts without errors; I also played a full run of the exported build by hand (the HUMAN CHECK above). I decided (2026-12-21): **export-ready**.
- The exe and pck are both larger than 25 MB and do not go into git; the course repo only holds the preset, the file list, the logs and the SHA-256. I decided (2026-12-21): the zip of the exported build goes into the Canvas submission archive for the instructor; no GitHub Release.

## 9. Frame budget

See `PERFORMANCE.md` (the Assignment 6 particle cost script and the Assignment 9 AI cost script on the final build, compared with the numbers from then).

## 10. Pitch ledger (what A8 said "will be there")

| What A8 said "will be there" | Result | Evidence |
|---|---|---|
| Thought pad memo: keyboard into the tablet, typing, right-click copy and paste, new, manual save, ask to save on close; red pen (draw, erase, undo) | **Delivered**, "undo" **changed** to "clear screen" | `test_mome_window.gd` 70 checks; the thought pad has no undo button, replaced by clear screen (2026-12-09). My reason (2026-12-21): "No particular reason, I just originally wanted, simply wanted to find something to, to make sure the player can wipe out a large area in one go, uh, the drawing made with the red pen, the drawing made with the red pen, okay? Undo also only removes one stroke, right? What if that stroke is really long, undo, undo still only removes one stroke, while clear screen just clears a big area straight away, so for me it's really the same thing, it's just that I think clear screen is easier to build. Anything more isn't necessary, clear screen is easier to build, that's the most direct reason. I think clear screen is easy to build, I think clear screen, right? Just deleting or wiping everything clean is a bit easier than making it undo. But essentially it's because the eraser is limited after all, the area the eraser can cover at once is limited, and players often keep, ah, taking the eraser and rubbing hard, rubbing hard, rubbing hard, and in the end they might still accidentally leave some red pen marks. So my idea was simply to find something that can, that can wipe it all clean in one go. Undo is one way, clear screen is another way. It doesn't matter to me, it's just that clear screen is easier to build, so I built clear screen." |
| File operations: rename, delete, properties, read-only check | **Delivered** | `test_file_operations.gd` 105 checks, `test_file_menu.gd` 71 checks |
| A faction testimony memo (read-only story document) and a quest that "only gives the final goal" | **Dropped (postponed)** | I decided on 2026-12-20: the story and factions (GDD 2.2) are not written yet, and the main character does not have weapons or similar systems yet; first prove the core gameplay with the resource loop |
| One piece of software or process that changes the world: a USB drive plugged into the base computer, or an unlocking minigame | **Changed**: chose the unlocking minigame (Locke), used to open the raid map's extraction door | `test_locke_flow.gd` 30, `test_locke_in_tablet.gd` 28, section 4 of `test_game_loop.gd` (opening the door, extraction) |
| Raising the tablet while walking (needs animation layering and a walk animation) | **Changed (partly)**: you can walk while holding the tablet in one hand; on 2026-12-21 there is a walk animation and lower-body layering; you cannot walk while holding it with both hands | `test_walk_animation.gd` 14 checks; on 2026-12-21 the run animation (the `run` made by Codex) was connected too |
| Windows desktop build, a test report a stranger can rerun | Test report **delivered**; build **delivered** (export succeeded, the exported build starts, I played a full run by hand, section 8) | This report; sections 1, 8 |

## 11. Known limitations

- Between walking and running (the moment of speeding up or slowing down) the two animations are blended at their original speeds, and the feet slide a little.
- Halfway through the start screen's camera turn, the main character's lower body is hidden by the edge of the central platform.
- The rails have no collision, so the main character's feet pass through the rails when walking over them (I said that does not matter).
- Bullets do not reduce health, so there is no death; the film's "failure and recovery" shows a failed Locke unlock and then unlocking again.
- The material counts in the building recipes are placeholders, waiting for the item spreadsheet.
- No pause menu (GDD 10.4); not tried with a screen reader.
- The drone has no pathfinding (decided in the Assignment 9 brief), and is only in one raid map.
- The base has a passage left open to the subway's second floor; the second floor is not built yet, so the main character can walk out of the greybox there and fall into the void. I said it is designed that way and to leave it for now (2026-12-21).
- The automated tests only show that they can be rerun and that the rules hold in the cases tested; they do not show whether it is fun, nor that the exported build runs on other computers (it has only been started on this computer).

### 2026-12-21 — Gait revision retest

- Godot 4.7.2: all 30 scripts under the game project's tests exited with code 0. Compared with after-title/run1, the PASS/FAIL line counts of the 26 earlier game tests are the same; the six results of the teaching starter and solution also match the baseline, and starter still fails by design. The existing Windows release build belongs to the earlier version.
- test_walk_animation.gd: 23 PASS, 0 FAIL. Added checks of the straightened-knee angle of both knees over the full walk and run cycles. On the real map, checked the pelvis height when walking, both arms swinging when the tablet is put away, the one-hand grip point, the idle right arm, the weight going to zero when airborne, and recovery on landing. The right foot's front-to-back travel is 0.614 m walking and 0.876 m running. Results in logs/project-survival-shooting_test_walk_animation_60fps.log.
- Blender 5.2.2 LTS: before and after the full re-export, 74 nodes, 4 meshes and 9 animations. The five tablet clips, the step sitting pose and getting up, 207 channels each, have byte-identical times and values. Mesh vertex attributes, indices and the 5 embedded images are byte-identical. The walk and run poses and the controller checks are in xz_anim8.md in my main-character model folder (not in this repo).

### 2026-12-21 — Full-body run pose retest (xz_anim9)

- Godot 4.7.2: all 30 test scripts of the game project exited successfully. test_walk_animation.gd is 24 PASS, 0 FAIL. The new assertion tests that, while the character runs on the real map, the final skeleton's hips and chest turn in opposite directions in the same frame relative to their own starting poses, both reaching 8.0°. The right foot's front-to-back travel is still 0.876 m. Leaving the air, both knees, holding the tablet in one hand and recovery on landing all pass.
- Blender 5.2.2: checked the directions of the hips, knees, ankles and upper body every quarter frame. The run's maximum knee angle is 150.8°; the full horizontal rotation range of the pelvis, rib cage and head is 11.9°, 13.1° and 4.1°. At whole frames, the sole height of the supporting foot and the front-to-back displacement of the contact point are off by less than 0.02 mm.
- Full old-vs-new GLB comparison: the other 8 clips including the walk, 1,656 channels in total, have byte-identical times and values. 74 nodes, 4 meshes; geometry attributes, indices and the five embedded images are the same. The visual preview is a Workbench loop at original speed from the front, side and front three-quarter views in the same phase, 18 frames totalling 600 ms, plus a front/side contact sheet of frames 0–18. My visual confirmation is pending.

### 2026-12-21 — Opposite-arm swing timing (xz_anim10)

- On the same map, the two new step-timing checks were applied to the old xz_anim9 and the new xz_anim10. They require that when a step reaches its largest front-to-back distance, the opposite hand has reached 80% of this cycle's largest forward-swing difference. The old version failed in both directions; the new version's walk/run test is 26 PASS, 0 FAIL. All 30 test scripts of the current game project exited successfully.
- Sampled in Blender every quarter frame. When the feet are more than 18 cm apart front to back, the old version had 18 samples where the hand and foot on the same side were both forward; the new version has 0. In the new version, at frame 5 the right foot and left hand are forward, at frame 14 the left foot and right hand are forward; in both steps the opposite hand leads by about 28 cm.
- The other 8 animations, 207 channels each, have byte-identical times and values; the source file and the per-frame verification notes are in xz_anim10.md in my main-character model folder (not in this repo). The character's visual result is waiting for my confirmation.

### 2026-12-21 — Shoulder, elbow and palm retest (xz_anim11)

Added one check each for the backward swing of both arms and the palm direction, for walk and run. The old version failed all four; the new test_walk_animation.gd is 31 PASS, 0 FAIL. Of the 30 test wrapper runs this round, 29 exited 0; test_tablet_sounds.gd's assertions are 18 PASS, 0 FAIL, but its wrapper exited 1. This technical result only shows that the pose parameters meet the targets; I have not accepted the visual result, adjustment stops this round, and candidate real-person references and tutorials are in xz_anim11.md.

### 2026-12-21 — xz_anim12 walk/run reference review

In the first gait test round, two palm-direction assertions failed. Codex fixed both wrists, then fully re-exported, compared, imported and rendered again. Finally all 30 test scripts of the game project exited 0, gait 31 PASS, 0 FAIL, tablet sounds 18 PASS, 0 FAIL. Of the 26 earlier game tests in after-title, 25 have the same pass counts; test_game_loop went from 101 to 125, because the current script includes checks for crafting materials and the parts crate and others; this round did not change that script. Some Godot tests still report unreleased resources on exit. Largest single-frame horizontal error of the Workbench mesh in the grounded phase: about 0.00000055 m walking, about 0.0000092 m running. Source file versions and sources are in xz_anim12.md.

### 2026-12-21 — xz_anim13 full-body gait retest

First gait round: 30 PASS, 1 FAIL; the walking pelvis dropped below the threshold relative to the standing pose. Raised the lowest load-bearing point by about 1 cm and fully re-exported. Measured in Godot 4.7.2 at walk 1.5 m/s and run 6 m/s: gait 31 PASS, 0 FAIL, all 30 scripts under the game's tests exited 0. Against the 26 game baselines in after-title/run1, 25 have the same pass counts; test_game_loop is still 125 PASS (101 historically, 125 in the previous version). Tablet sounds 18 PASS; on exit it still reports 4 ObjectDB instances and 2 resources not released. The SHA-256 of the .import file next to the GLB is the same before and after import. Frame-by-frame front/side Workbench contact sheets, an oblique view, and original-speed and slow loops are in the stride13 folder outside the project.

2026-12-21 addendum on my acceptance: I replied "It's fine now", accepting the xz_anim13 walk/run preview, and asked for the conversation and requirement records to be saved. This entry is a visual acceptance record; the technical test results are those measured in the paragraph above.
