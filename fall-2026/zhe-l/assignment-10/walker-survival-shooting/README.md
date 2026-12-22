# walker-survival-shooting — Assignment 10 (final project: from brief to export)

A slice of a third-person 3D extraction shooter: the main character lives in a subway-station base and carries a military tablet. They set out through the base's tunnel mouth into another subway map, avoid a patrol drone, pick up materials for building furniture, open the extraction door with "Locke", the unlocking software on the tablet, stay in the extraction point for 10 seconds to return to the base, and then build furniture from the materials. The tablet is a computer: it has a desktop, files, the thought pad (memo), the backpack and Locke.

## Starting point and who made it

- Since Assignment 2 it has always been the same game in the same repo folder, with each assignment adding a layer on top (Assignment 3's furniture, Assignment 5's shaders and materials, Assignment 6's landing dust and light switch, Assignment 7's tablet animations, Assignment 9's patrol drone). It did not start from the course's walker-jumpman or other samples.
- Design, all decisions, playtesting: me (Zhe Liu). Code, tests, Blender animation, first drafts of the documents: Claude Code (Claude Opus 5.5), every step confirmed by me. The main-character model was made by a friend following my character design, used with permission. Every other asset, model, tool and licence is in `SOURCES.md`.
- People who playtested and gave feedback: only me.

- **Language of this upload:** translated into English from my Chinese originals. The parts this assignment is about (the resource loop, saving, the start screen, building, the parts crate, the drone, the player and the world objects, their tests, the export preset) are translated. The parts unrelated to it **keep their original Chinese**, as in Assignment 9 (my decision): the tablet OS and its apps (file system, This PC, thought pad, backpack app, Locke) with their tests and debug scenes, the subway-base layout scene, the vsync toggle, the hand-written shader, and the `zh_CN` columns of the translation tables. `tests/test_game_loop.gd` keeps three Chinese strings because it compares the game's `zh_CN` text on screen. My design notes (`game-map/`) are Chinese and not in this repo.

## Engine and renderer

- Godot **4.7.2.stable** (official build, `ed1daf0bf`), GDScript, Jolt Physics.
- Renderer **Forward+** (from the start, never changed), D3D12 on Windows.
- Developed and tested on Windows 11.

## How to run

1. Install Godot 4.7.2 (the standard build, not .NET).
2. After cloning, import once from the repo root (creates the `.godot/` cache and the translation files):
   ```bash
   godot --headless --path godot --import
   ```
3. Open `godot/project.godot` in the editor and press F5; or on the command line `godot --path godot`.
4. The main scene is the boot screen `res://game/boot/boot.tscn`: it reads the save, goes to the base, and puts the start screen over it.

### Exporting the Windows build

Needs the official Godot 4.7.2 export templates (download them in the editor under "Editor → Manage Export Templates"). The preset is in `godot/export_presets.cfg` ("Windows Desktop", excludes `tests/`):
```bash
godot --headless --path godot --export-release "Windows Desktop" <output folder>/walker-survival-shooting.exe
godot --headless --path godot --export-pack "Windows Desktop" <output folder>/walker-survival-shooting.pck   # resource pack only, to see what is inside
```
This gives `walker-survival-shooting.exe` and a `.pck` of the same name; put them together and double-click the exe to play. The size and SHA-256 of the copy I exported are in section 8 of `TEST-REPORT.md`.

Saves are written in the game's own folder: for the exported build, the `save\` folder next to `walker-survival-shooting.exe`; wherever the whole game folder is moved and whatever it is renamed to, the saves go with it; to start over, delete this folder. When running in the Godot editor, saves are still in `user://save/` (on Windows `%APPDATA%\Godot\app_userdata\project_survival_shooting\save\`). The save rules are in section 3 of `CHANGE-BRIEF.md`.

## Controls

| Key | What it does |
|---|---|
| W A S D | Walk |
| Shift (hold) | Run (6 m/s; you cannot run while holding the tablet in one hand) |
| Space | Jump |
| Mouse | Turn the view |
| Right mouse button (hold) | Aim (first person) |
| Tab short press | Put away ↔ hold the tablet in one hand (you can walk with it in one hand; a clickable tablet appears at the bottom right) |
| Tab long press | Hold the tablet in both hands (first person, tablet raised in front of the eyes, the keyboard types into the tablet) |
| Left mouse button | Click the tablet screen |
| F | Interact: lights on/off, look at a lock panel, open/close doors, pick things up, open boxes, set out at the base's tunnel mouth |
| Numpad 0–9 | Enter a code while looking at a lock panel |
| R | Rotate by 90° while dragging something in the backpack |
| B | Build / dismantle furniture in the base |
| F3 | Drone debug view (sight rays, state) |
| Esc | Close the lock panel or the deploy selection screen |
| Arrow keys + Enter | Start screen, deploy selection screen (usable with the keyboard alone; focus is already on the first button when they open) |

Extraction: in the raid map, unlock the door lock of the `SouthLeft` tunnel with Locke, walk to the green-marked "Extraction point" on the floor behind the door, and stay for 10 seconds to return to the base automatically.

## How to run the tests

All tests are run through `scripts/run-test.sh` (from the repo root, with Git Bash or another bash). It fixes the frame rate, saves logs to `logs/`, counts a timeout as failure, and also counts `SCRIPT ERROR` / `SHADER ERROR` / `Failed loading resource` in the log as failure; it also points `APPDATA` at a scratch folder in the system temp folder (in my local working folder it is a folder beside the working folder) and checks that the player's real save folder did not change before and after.

**Logs in this upload (`logs/`):** one run of every test on this English repository copy (2026-12-21, Godot 4.7.2, Windows 11), with the summary in `logs/summary.tsv`; every count is the same as in my local runs on the Chinese working copy. Logs of tests that print Chinese are not uploaded: the tablet-system tests that keep their Chinese (`test_file_*`, `test_inventory_*`, `test_layer_boundaries`, `test_locke_*`, `test_mome_window`, `test_tablet_os`) and `test_save_files` (it passes, 83 PASS, but the tablet file service it exercises prints its warnings in Chinese); their counts are in `logs/summary.tsv`. `test_keypad_lock_panel` was rerun with `--language en` so the game text it prints is English (44 PASS, same as without it). `import-logs/` holds two imports of each project, also with `--language en`. The local run folders (`baseline/`, `after-*/`, `performance/`) are in my working folder; only their `summary.tsv` files and the logs that print no Chinese are uploaded. `cost_effects.gd` prints no PASS lines (it only measures); its numbers are in `PERFORMANCE.md`.

**Time mode:** every test below uses `60` (a fixed 60 frames per second, delta = 1/60 s each frame). No test needs `realtime` (the sound test only counts the signals for "which sound started playing", and does not wait for sounds to finish).

```bash
./scripts/run-test.sh a3_asset_check.gd 60
./scripts/run-test.sh screen_glow_check.gd 60
./scripts/run-test.sh test_drone_brain.gd 60
./scripts/run-test.sh test_drone_audit.gd 60
./scripts/run-test.sh cost_drone_brains.gd 60 300
./scripts/run-test.sh cost_effects.gd 60 300
./scripts/run-test.sh test_game_loop.gd 60 300
./scripts/run-test.sh test_save_files.gd 60
./scripts/run-test.sh test_walk_animation.gd 60
./scripts/run-test.sh test_tablet_sounds.gd 60
./scripts/run-test.sh test_landing_dust_config.gd 60
./scripts/run-test.sh test_landing_dust_events.gd 60
./scripts/run-test.sh test_light_dust_config.gd 60
./scripts/run-test.sh test_light_dust_state.gd 60
./scripts/run-test.sh test_human_equipment.gd 60
./scripts/run-test.sh test_human_health.gd 60
./scripts/run-test.sh test_inventory_app.gd 60
./scripts/run-test.sh test_inventory_grid.gd 60
./scripts/run-test.sh test_inventory_world.gd 60
./scripts/run-test.sh test_keypad_lock_panel.gd 60
./scripts/run-test.sh test_locke_flow.gd 60
./scripts/run-test.sh test_locke_in_tablet.gd 60
./scripts/run-test.sh test_locke_math.gd 60
./scripts/run-test.sh test_locke_signal.gd 60
./scripts/run-test.sh test_file_menu.gd 60
./scripts/run-test.sh test_file_operations.gd 60
./scripts/run-test.sh test_file_service.gd 60
./scripts/run-test.sh test_mome_window.gd 60
./scripts/run-test.sh test_tablet_os.gd 60
./scripts/run-test.sh test_layer_boundaries.gd 60
```

Assignment 9's teaching project (starter should fail on assertions, solution should all pass):

```bash
for p in starter solution; do
  for t in check_e1_suspicious_to_patrol.gd check_e2_discovered.gd check_e3_run_distance.gd; do
    GODOT_PROJECT=teach/$p ./scripts/run-test.sh $t 60
  done
done
```

The real results of every test are in `TEST-REPORT.md` and `HANDOFF.md`.

## Declared status

**export-ready** (decided by me on 2026-12-21). Evidence: `--export-release` and `--export-pack` both succeeded (exit code 0); 482 files in the pack, no `tests/`; the node counts of 37 scenes are the same in the project and in the exported pack; the exported build starts with 0 errors; I played a full run of the exported build by hand, the same as in the editor; the SHA-256 of the exe and pck are in section 8 of `TEST-REPORT.md`. The zip of the exported build is in the Canvas submission archive. Still missing: the fresh-clone check (done after tagging).

## Are the layers still there

| Layer | Where it is in the game |
|---|---|
| Assignment 2: generated art and sound | The Assignment 2 character design (the main-character model was made from it) and the tablet's three sound effects for power on, power off and button press (wired into the game on 2026-12-21); generated later: the tablet icons, the pixel avatar, the drone's ? / ! icons and the drone gunshot |
| Assignment 3: Blender assets | Chair, computer desk, crates (in the base, buildable with B) |
| GDD and 3D interaction | `GDD.md`; F interaction, doors, locks, picking up, collision checks for building |
| Assignment 5: shaders and materials | The crates' wear shader, the tablet screen's glow |
| Assignment 6: particles | Landing dust after a jump, light dust in the air when the lights are on: only in the test room `maps/test_all/base.tscn`, which the start menu does not reach; the base and the raid map do not have them (GDD F-130, F-131; this row used to read as if they were in the game, found while filming Film 1 on 2026-12-21 and corrected) |
| Assignment 7: animation tied to player actions | Tablet raise, lower, one hand, both hands; on the start screen, sitting on the steps and standing straight up; walking, running (2026-12-21, the run was made by Codex) |
| Assignment 9: game AI | The patrol drone's state machine (patrol → suspicious → discovered), really chasing the main character in the raid map |

No layer was removed or replaced.

## Pitch ledger (what Assignment 8 said "will be there")

Delivered 3 (thought pad, file operations, Windows build and test report; I played the exported build by hand), changed 2 (Locke replaced the USB drive; raising the tablet while walking partly done), dropped 1 (faction testimony and quest, postponed). The evidence for each item is in section 10 of `TEST-REPORT.md`.

## Known limitations

See section 11 of `TEST-REPORT.md`. The main ones: bullets do not reduce health, there is no death; the building recipes use placeholder numbers; there is no pause menu (decided in the GDD); not tried with a screen reader.

## Licence

My own parts are under the MIT licence (`LICENSE`). Exceptions: the main-character model and its animations keep all rights reserved and may only be used to run this project; the Metal041C textures are CC0; the Noto Sans CJK font is SIL OFL 1.1. Assets made with AI tools are also MIT; when sharing them, say they were made with AI. Details in `LICENSE` and `SOURCES.md`.

## Films

Both films were made by Claude Code with the Brutalist pipeline (godot-waikthrough and godot-gdd, walker mode) in an isolated copy of game source `ea8df69b`, with the documents at `b7b10e38`. All gameplay is scripted-input Movie Maker capture, labelled on screen "SCRIPTED INPUT · ea8df69b". Narrator Liam (local Kokoro `am_onyx`). Each film's beat sheet, prompts, narration, capture driver and logs, coverage, fact check and gate reports are in `youtube/<film name>/` (local paths replaced by placeholders such as `<film-work>`; the save-test log that Film 2 shows is left out because it prints Chinese warnings).

- Film 1 (godot-walkthrough, what the game does): https://youtu.be/goM0IWB_8t8, `claude-liam-walker-survival-shooting-a10-walkthrough.mp4`, 3840 × 2160, 30 fps, 7:23, SHA-256 `58966d3bcfe2ca374c30713ae41f97b5d4857bd5c00ce1b2ce8969ce6adbf4bb`. Start screen, deploy, the drone (Patrol → Suspicious → Discovered → hiding behind a column → back to Patrol), a Locke unlock that fails (walked out of range) and is done again, extraction, building, saves surviving a restart, dismantling, the thought pad.
- Film 2 (godot-gdd, why things were decided this way, the five supervision capacities): https://youtu.be/6yeZSrRyJvU, `claude-liam-walker-survival-shooting-a10-gdd.mp4`, 3840 × 2160, 30 fps, 11:10, SHA-256 `aaa14e6d39ed8a4d5254dac82b2cb86b46ac3331928e01008ca5bab8c781e181`. All 21 GDD sections, status labels, save rules, export, the pitch ledger, the five capacities.

## Files

`GDD.md`, `CHANGE-BRIEF.md`, `HANDOFF.md`, `TEST-REPORT.md`, `PERFORMANCE.md`, `FRICTIONAL.md`, `SOURCES.md`, `LICENSE`, `CLAUDE.md`; the Godot project is in `godot/`, Assignment 9's teaching project is in `teach/`.
