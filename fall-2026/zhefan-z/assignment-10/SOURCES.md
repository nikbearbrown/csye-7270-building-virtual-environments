# SOURCES — Assignment 10: The Little Flame Witch, finished

*Written 2026-12-12 by Claude Code (agent) from the committed records. The Assignment 9 SOURCES is kept unchanged
below the divider. The game's full asset provenance (every prompt, accepted and rejected output, and edit since
Assignment 2) is in `walker-magic-zhefan/SOURCES.md`, with per-folder records beside the assets.*

## Starting point

Zhefan Zhang's own game, walker-magic, from Assignment 9 at `b0bc5a2f` (copied as `00e171313`, with the A8 GDD and pitch
brief from `1020be79`). Everything new in Assignment 10 was built in this repository.

## Assets in the game

| Asset | Source | Terms | Record |
|---|---|---|---|
| Mage and wolf sprites, FX, cave tiles and background (A2) | Generated with Google Gemini (Gemini app) from Zhefan's prompts, edited | Google Terms of Service and Generative AI Additional Terms | `walker-magic-zhefan/SOURCES.md` |
| The great wolf | the A2 wolf sprites at twice the size; the A7 cutout rig (two parts cut from the A2 lunge frame) | as above | `CLAUDE.md`, clip 2 |
| Both wolves' run cycle (A10) | keyed on the A7 rig from the lunge's two poses; no new art | as above | `72d0cfe97`, `walker-magic-zhefan/tools/make_run_cycle.py` |
| Six portraits (title, story scenes, end screen) | Zhefan's generated A8 art, **generated with Gemini**, keyed and resized by a script; labelled generated in the title's credits line | Google terms, as above | `walker-magic-zhefan/assets/portraits/SOURCES.md`, `e8e091f29` |
| `rock.glb`, `crystal.glb`, `chest.glb` (A3) | built in Blender in Assignment 3 by Claude Code through the Blender MCP, after Zhefan approved its plan; Zhefan's own screenshots there include a hand edit of the crystal | Zhefan's project | `walker-magic-zhefan/docs/a3/youtube/claude-liam-walker-magic-3d-assets-gamedev/SOURCES.md` |
| Rock 01 texture (A5 rock material) | Poly Haven, Rob Tuytel | **CC0** | `walker-magic-zhefan/assets/textures/rock_01/ATTRIBUTION.md` |
| Spark and smoke textures (A6) | written by code (`tools/write_fx_textures.gd`) | no third-party content | `walker-magic-zhefan/assets/textures/fx/ATTRIBUTION.md` |
| The 3D cave backdrop, the look, the bars, the menus, the dash trail (A10) | built in Godot from primitives, the A3 `.glb` props and code | no third-party content | runs 4–6 in `HANDOFF.md` |
| Music, `MUS-LOOP` (A2) | Google Gemini app, music generation (Lyria) | Google terms | `walker-magic-zhefan/SOURCES.md`, Music |
| Five sound effects (A2) | Stable Audio Open 1.0, run locally in ComfyUI (T5-base text encoder) | Stability AI Community License; ComfyUI GPL-3.0 (tool, not shipped); T5-base Apache-2.0 | `walker-magic-zhefan/SOURCES.md`, Sound effects |
| Fonts in the game | Godot's built-in default font | Godot's licence (MIT; the default font's own licence ships with the engine) | `walker-magic-zhefan/SOURCES.md`, Code-drawn |
| Shaders in `walker-magic-zhefan/shaders/` | hand-written by Zhefan (A5–A7) | Zhefan's | `CLAUDE.md`, Ownership |

## Tools and models

- **Godot 4.7.2-stable** (official build `ed1daf0bf`), MIT; the Windows export templates for 4.7.2, installed by Zhefan
  through the editor's Export Template Manager. The exported `.exe` is Godot's release template (MIT, Godot Engine
  contributors) with this game's `.pck` beside it.
- **Claude Code** (Opus 5.5) and **Claude** (claude.ai), through Zhefan's Northeastern access; nothing paid beyond it.
- **Google Gemini** (images, and music through Lyria), **Stable Audio Open 1.0** (sound effects), as above.
- **Blender** with the Blender MCP (A3, the three props).
- **Walker** (`github.com/nikbearbrown/walker`): its GDD prompt `prompts/zelda-gdd.md` read at commit
  `a596b23b1533c090ea9a862512c2da0e95340e0e` for the A10 section of `GDD.md` (no local checkout was found under
  `E:/7270`).
- **Brutalist** (`github.com/nikbearbrown/brutalist.art`, its `godot-walkthrough` and `godot-gdd` workflows, Remotion)
  and **Kokoro** text-to-speech (run locally, voice `am_onyx`, narrator "Liam"): the A9 film and the two A10 films
  (below). For the A10 films also: **faster-whisper** 1.2.1 (film 2's word timings), ffmpeg, and Segoe UI
  (`segoeui.ttf`, `segoeuib.ttf`, installed with Windows) for the gameplay labels.
- Python 3 for `tools/pck_list.py` (the pack listing), `tools/measure_contrast.py` and `tools/make_run_cycle.py`;
  Git and Git Bash on Windows.

## The A10 films

Made by Claude Code at Zhefan's request; game source `57df00642`; watched in full by Zhefan (`HANDOFF.md`, run 8).

- **Walkthrough**, `claude-liam-walker-magic-zhefan-a10-walkthrough.mp4`, 8:44.7 (524.733 s), 165,670,609 bytes,
  SHA-256 `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5`: https://drive.google.com/file/d/1AvSvpwNFQT6uH3NsqBl5T6zf4u44OL7i/view?usp=sharing
- **GDD**, `claude-liam-walker-magic-zhefan-a10-gdd.mp4`, 11:07.7 (667.700 s), 85,266,482 bytes, SHA-256
  `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76`: https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing

## People

- **Zhefan Zhang**: the game, every decision, the playtests (`PLAYTEST-2026-12-09.md`, `PLAYTEST-2026-12-12.md`).
- **Zhefan's roommate**, who programs, worked the A9 teaching package's exercise 1 on 2026-12-09
  (`teach/TRYOUT-2026-12-09.md`); not named. No other person played the A10 game (recorded).

## Labour separation (disclosure)

- **Zhefan:** chose what to build and in what order, wrote or approved every decision in `CHANGE-BRIEF.md` and its six
  dated revisions, played the game in three sessions in A10 (`PLAYTEST-2026-12-12.md`; the third on the exported game) and approved every changed assertion after a stop.
- **claude.ai:** drafted the brief, the revisions, the prompts, the save rules (from Module 15's corrected rules), the
  test contract and the predictions from Zhefan's decisions, and wrote up the playtests from Zhefan's words.
- **Claude Code:** wrote all code, scenes and tests, ran every check, mutation, audit, cost run and export, and wrote
  `HANDOFF.md`, `PERFORMANCE.md`, `TEST-REPORT.md` and this file's A10 section from the records.
- **The stage reached:** the course's names for the stages of labour separation are in the course's assignment text,
  outside this folder, which this agent may not read (`CLAUDE.md`); the stage name is **for Zhefan to fill**. What the
  records show: the human sets goals, rules and order, judges by playing, and approves every change to an existing
  check; the agents draft and build; no change to an existing assertion went in without a recorded approval.
- **Stage reached (Zhefan, 2026-12-12 evening): Export.** The course's options, as Zhefan gave them: Game brief /
  Build / Playtest / Inspect / Revise / Export. (This replaces "for Zhefan to fill" above.)
- **The five capacities**, each with a concrete moment, are in `FRICTIONAL.md` (A10 section): Plausibility Auditing (PA,
  the A9 playtest), Problem Formulation (PF, R1–R8 before any code), Tool Orchestration (TO, the order of the runs),
  Interpretive Judgment (IJ, the rock as a hiding place) and Executive Integration (EI, the HD-2D cave held from the
  GDD to A10).

---

*Assignment 9's SOURCES follows, unchanged (divider added 2026-12-12).*

# SOURCES — Assignment 9

## Starting point
My own game, walker-magic, from Assignment 7 at `840b501`. Everything new in this assignment was built in this repository.

## Assets
- **The great wolf** reuses my Assignment 2 wolf sprites (generated with Gemini from my prompts; terms as recorded in Assignment 2's SOURCES.md), shown at twice the size.
- **The boss room and `teach/`** use greybox shapes only (boxes, a capsule, a block); no third-party asset. `teach/` is under the MIT licence (`teach/LICENSE`), so a learner can use and change it.
- **Music and sound effects** are my Assignment 2 files (Lyria in the Gemini app; Stable Audio Open 1.0 under the Stability AI Community License), unchanged.

## How commercial games use behaviour trees
The film and tutorial make no claim about how a particular shipped game's AI works, except where the film's fact-check record (`youtube/claude-liam-walker-magic-zhefan-walkthrough/FACTCHECK.md`) cites a source; anything else is labelled as my own reading.

## People
- **My roommate**, who programs, worked exercise 1 on 2026-12-09 (`teach/TRYOUT-2026-12-09.md`). Their words are quoted in Chinese with an English translation; they are not named.

## Tools
- Godot 4.7.2-stable; Git and Git Bash on Windows.
- Brutalist (course-provided toolkit, `https://github.com/nikbearbrown/brutalist.art`), its godot-walkthrough workflow, Remotion and the fonts in the toolkit's fonts folder (third-party, used as shipped with the toolkit); the film's gameplay labels use Segoe UI (`segoeui.ttf`, `segoeuib.ttf`), the system font installed with Windows, used under its Windows licence; Kokoro text-to-speech run locally, voice `am_onyx`, presented as the narrator Liam.
- Claude (claude.ai) and Claude Code (Opus 5.5) through my Northeastern access; nothing paid beyond it.

## What AI contributed, and what I did
- **Me:** the technique and the boss's design and numbers; the scenarios; both playtests and the changes after them (the chase; interrupt once, then dodge); **the tutorial's explanations, written by me in Chinese**; one tutorial sentence rewritten by me after the tryout; choosing the cost comparison; leaving the far-side gap open; finding and running the tryout; watching the film.
- **claude.ai:** the brief's text, including the learning objectives and the exercise plan (drafted from my choices; I accepted them without rewriting them in my own words); the translation of my explanations into English; the tutorial's scaffolding (commands, paths, the diagram, the quoted output, the "How to read a check's output" part and the path example); `DEBUGGING.md`, `REPORT.md`, `FRICTIONAL.md`, this file, `README.md` and `SUBMISSION.md`, from my answers and the records; every prompt.
- **Claude Code:** all code, scenes and tests; the mutations and cost runs; `teach/starter`, `teach/solution` and the exercise checks; the fact checks of every document; the fresh-clone walkthroughs and their record; the tryout package; `TEST-REPORT.md` from the logs; the captures, narration and film; every commit I asked for.
- **Edits Claude suggested to my tutorial that I adopted:** the corrections from its two fact checks (stub paths, the F5 description, the challenge, objective 3's wording, ticks), and the corrected example in my section-3 sentence.
