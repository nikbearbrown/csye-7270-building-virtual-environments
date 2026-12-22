# SOURCES — what this film is built from

## Read before writing (course repo, `fall-2026/zhe-l/assignment-10/`, docs as of b7b10e38; read only)
- `walker-survival-shooting/README.md` (Controls, "Are the layers still there", Known limitations, Pitch ledger), `CHANGE-BRIEF.md` (resource loop, save rules, export plan), `../FRICTIONAL.md` (A10 entries 2026-12-20 and 2026-12-21).
- Game source at ea8df69b (isolated copy `a10/walk-game/godot/`): `game/game_flow.gd` (save moments, `autosave_seconds = 600`), `world/exit_points/extraction_point.gd` (`extract_seconds = 10`), `world/locks/keypad_lock.gd`, `computer_system/apps/locke/` (texts in `locke_text.csv`), `world/build/`, `world/storage_box/`, `characters/human/humanoid/humanoid.gd` (`sprint_speed = 6.0`), `characters/mechanical/patrol_drone/` (A9 brain, sight, debug view), `maps/test_all/base.tscn` (the only scene holding `LandingDust` and `LightDust`).
- The author's answers recorded in the coordinating session on 2026-12-21: Film 1 shows the Locke out-of-range failure and its recovery; autosave is every ten minutes; there is no pause menu by design (co-op); no damage yet by design; only the author has played the game; "write it as it is, add nothing".

## External sources
None. The film cites no outside work and fetched no URL.

## Real runs and recordings made for the film (2026-12-21)
See `CAPTURE.md`: five Movie Maker takes from an isolated copy of ea8df69b (four separate engine runs sharing one save folder, plus the test room), with their input logs.

## Toolkit
Brutalist toolkit at `<brutalist.art>` (not edited by this film): skills godot-waikthrough (walker mode) and riff; OUTRO-LOCK.md; docs/PIPELINE-SAFETY.md; `runtime/scripts/generate_audio_kokoro.py`, `remotion_scenes.py`, `bookend_check.py`; `runtime/qc/factcheck_check.py`.
