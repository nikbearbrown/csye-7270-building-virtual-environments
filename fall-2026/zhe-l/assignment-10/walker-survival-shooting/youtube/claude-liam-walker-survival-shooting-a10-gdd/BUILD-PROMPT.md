# BUILD-PROMPT — how this film was made

Requested by the coordinator session for Zhe Liu's Assignment 10 (Film 2 of 2): the Brutalist **godot-gdd** film in **walker** mode, native 4K, Liam (Kokoro `am_onyx`), title/slug `claude-liam-walker-survival-shooting-a10-gdd`. Scope given: walk the GDD with game evidence, keeping proposed / implemented / tested / human-decision-pending apart; the pitch ledger (A8 "will exist" → what happened); the A9 drone state machine in the finished game; save rules; export state; a verdict naming the five supervisory capacities from Zhe Liu's own FRICTIONAL text, each with one cited moment; a bounded Your Turn prompt; the regular outro. No upload, publish or push; the course repo and the working project untouched; the instructor not named.

Toolkit: `<brutalist.art>` (commit 22264a33). Build order (all scripts in `scripts/`):

1. `sources/` = `git show b7b10e38:…` of the A10 docs (GDD, README, TEST-REPORT, CHANGE-BRIEF, PERFORMANCE, HANDOFF, SOURCES, FRICTIONAL, A8 PROJECT-BRIEF).
2. Isolated game copy `a10/gdd-game/` = `git archive ea8df69b` of `assignment-10/walker-survival-shooting`; imported twice with `--language en`; plus `override.cfg` (4K viewport, English locale, the FilmDriver autoload) and `film_capture/a10_gdd_capture.gd` (scripted input; inert without a `take=` argument). The game's own files are unchanged.
3. Movie Maker take `loop2` (see `CAPTURE.md`); real test runs `test_drone_audit.gd`, `test_save_files.gd`, `test_drone_brain.gd` in that copy (`evidence/tests/`).
4. `make_sheet.py` → `beat_sheet.json`, `scripts/excerpts.json`; `read_marks.py` → `scripts/marks.json`; `make_docs.py` → `docs/`.
5. `generate_audio_kokoro.py` → `finish_audio.py` (clocks, cues, game sound at 0.18) → `prepare_media.py` (media/B07–B09, B13) → `remotion_scenes.py`.
6. `make_coverage.py` → `gdd-evidence.json`, `GDD-COVERAGE.md`.
7. Gates: `./art godot-gdd --check`, `./art run --height 2160`, `bookend_check.py`, `factcheck_check.py`, `./art final --height 2160 --fps 30`.
