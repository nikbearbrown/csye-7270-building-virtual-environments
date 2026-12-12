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
