# SOURCES.md — Assignment 9

The A7 version of this file is at tag `a7`. This file replaces it; the A7
records that still apply to files in this folder are kept below under
"Carried from Assignment 7".

## Starting point

Downfall, the game chosen in Assignment 2 (no change of game since), copied
from the game repository (GodotGame) at `dd66ee56` into this folder
(`83c160f8`). The A7 animation work had already been merged back into the
game repository (`456ba631`), so it is part of the copy; A7's course files
(tests, scripts, docs) were copied from the `a7` folder. The test wrapper is
the A9 course version, adapted (`b542c12f`).

## The technique

The enemy AI taught in A9 (state machine, perception, aggro and leash, guard
posts) is the game's own code, written for Downfall before this assignment
(`entities/enemy.gd`, `entities/guard_post.gd`). Pathfinding in the game is
Godot's built-in `NavigationAgent3D`. The aggro meter is modelled on how the
user reads League of Legends jungle camps' reset behaviour ("LoL camp style",
`entities/enemy.gd:7`); that is the user's own reading of that game, not a
sourced claim about its implementation.

## Translation and edits adopted from Claude

- **Translation.** The learner, the learning objectives and the exercise plan
  in CHANGE-BRIEF.md were written by the user in Chinese (2026-12-12;
  original verbatim in `prompts/a9_user_sections_zh.md`) and translated into
  English by the agent. The user's English failure messages are verbatim.
- **Edits to the user's exercise plan adopted from Claude's suggestions**
  (user, 2026-12-12: "按建议改", translated: "change it as suggested"), each
  marked "Adopted from Claude's suggestion" in CHANGE-BRIEF.md:
  1. Exercise 2: a second map with walls added at (2,1), (4,3), (5,4), because
     on the first map a heuristic-only search also finds 10 steps
     (`prompts/a9_astar_map_check.py`).
  2. "Independent checks": each check's scenario starts the enemy in its own
     exercise's state; "aggro exhausted → RETURNING" is Exercise 3's alone.
  3. Exercise 1: the home marker placed 18 m or more away for the
     outside-the-leash case; axis-aligned distances.
  4. Exercise 3: the different-rates case run at 30 and 60 fps.
- **Guard-post rule.** The user decided that a returning guard is not woken
  by its post (translated: "do not wake them"), so the code is the rule and
  the comment in `entities/guard_post.gd` is the error.

## Assistance and contributions (A9, so far)

- **Agent (Claude Code, Claude Opus 5.5):** the audit of the existing AI; the
  A9 starting point and `.gitignore`; the wrapper adaptation;
  CHANGE-BRIEF.md except the user's sections (the technique, rules R1–R8,
  boundaries, debug view, evidence split, scenarios, budget, predicted learner
  challenges, predicted failures, answers); the translation; the four
  suggested edits; this file.
- **The user:** chose the technique; wrote the learner, the four learning
  objectives and the four exercise designs with their failure messages;
  decided the guard-post rule; accepted the four suggested edits.
- No collaborators. No paid media generation.

## Carried from Assignment 7

### Sprite art used by the A7 clips

Both clips use the game's own Sol art; the full record is
`animations/ATTRIBUTION.md`.

- **Model:** gpt sol 6.1 (as the user stated it). Fan art of Arknights
  characters. **Terms of use, date checked and prompt log:** not supplied by
  the user, who asked to record the model name only.
- **Originals as delivered (committed):**
  `art/portraits/batch_P1_v3/source_paintings/portrait_closure_chibi.png`,
  `art/field/batch_F1C_v1/source_paintings/squad_field_lineup.png`,
  `godot_assets/lappland_combat_source.png`.
- The course rule for generated sprites (a free or local model, no
  copyrighted character) and the user's choice are stated in
  ATTRIBUTION.md; the agent records them without judging.
- None of this art goes into `teach/`: the teaching projects use greybox
  shapes only.

### Other carried assets

The A5 cargo textures (Poly Haven "Rusty Metal Sheet", CC0, credited at tag
`a5`) stay only because `test_materials` loads them.

## A9 completion · 2026-12-12

- Source of behaviour: existing game code in entities/enemy.gd and entities/guard_post.gd. No claims about a commercial game's internals. Student scope and prior translations are recorded in CHANGE-BRIEF.md and prompts/. The teaching handout copies the project brief, with agent-generated navigation, diagram, commands and extension. Earlier discussion also included AI suggestions for exercises. Human-authored tutorial prose still needs verification.
- Codex work: 816831e5 (read-only visualization), 4044d4f1 (cost), e8b8ecce (comment only), a2f459e0 and 543bb3c3 (labs and captures). Geometry in the labs uses Godot primitives. No main-game assets are bundled in teach/.
- Course Brutalist godot-waikthrough walker, Remotion scene components, Kokoro am_onyx, installed Bear Brown jingle. The film folder records the opening reconstruction, clip hashes, script, actual inputs and production limitations. No learner trial or invented feedback.
