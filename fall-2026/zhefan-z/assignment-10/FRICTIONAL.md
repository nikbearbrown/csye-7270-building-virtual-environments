# FRICTIONAL — Assignment 9 (a behaviour tree for the great wolf)

Zhefan Zhang (zhefan-z). Written with claude.ai from my sessions of 2026-12-08 and 2026-12-09; my words are translated from Chinese where needed. claude.ai planned with me, drafted the brief's text, the documents and the prompts, and translated my tutorial explanations; Claude Code (Opus 5.5) built, tested, checked every claim and committed at my request. Commit hashes are the record of when each step happened.

## 2026-12-08 — choosing and the brief

- **My choices:** a behaviour tree, because Godot has none and the great-wolf boss is the first piece of my Assignment 8 pitch; the boss's numbers (wind-up 45 ticks, lunge 24, recover and stagger 40, 160 px with line of sight, 10 HP, a 2-HP lunge, from my Assignment 2 decisions); two scenarios (open, behind a rock); the instructor's Assignment 8 note (the warning, lunge and interruption must read at normal speed with the sound off) as a requirement.
- **What claude.ai wrote:** the brief's text, including the learning objectives and the exercise plan. I did not rewrite the objectives in my own words; the brief says so, and the commit message records it (`2d2c7424`). This falls short of "you write the objectives in your own words".
- **Committed before the first prompt:** the brief (`2d2c7424`) came right after the copy of Assignment 7 (`0f67e4f6`), before prompt-1 was sent.
- **The first session ran in auto mode**, not with manual permissions; it committed nothing until I asked.

## 2026-12-08 — the build (prompt-1, prompt-2)

- Baseline: 35 runs, all at their Assignment 7 counts (`acb4804`). CLAUDE.md draft committed unedited (`6fcfaba`), then my review (`3b9a77b`): it still named Assignment 7 and made `assignment-7/` the root, which an agent following it literally would have worked in.
- The boss room, the tree, the rule tests, the debug view and the cost runs, one commit each (`f5ecbc2`, `e86555b`, `789e39d`, `9925c24`, `fb91e36`), each after a full rerun of the 35 baseline runs.
- **Mutations:** Claude Code planted four failures the brief predicted (the Sequence forgets its running child; the Selector does not reset; line of sight ignores the rock; the tree on `_process`) and the rules test caught each.
- **The cost question:** against the empty scene the wolves cost 81 µs each, over my 50 µs budget; against the room without wolves, 30–32 µs. I chose the room-without-wolves figure as the per-wolf cost, because the empty-scene one charges the room and player to the wolves; both are in `TEST-REPORT.md`.
- **Accepted as built:** "lunge ready" means the player can be hit; one IDLE tick after recover and stagger; the rock blocks only sight.

## 2026-12-08 — my first playtest, and the chase

- **What I saw:** standing far away I could hit the boss again and again, because it only reacted inside 160 px; both wolves slide on one run frame.
- **My decision:** the boss chases when it sees me beyond range or is hit (brief revision `f305e33d`, implemented `91e99346`). I chose not to fix the run animation now: it would change the small wolf, which this assignment keeps fixed. It is a known limitation for the final project.

## 2026-12-08 — the stagger lock, found by a test

- Writing the chase test, Claude Code found that a player casting on every cooldown (21 ticks) staggers every 45-tick wind-up and wins without moving.
- **My decision:** interrupt once, then dodge: after a stagger, the next wind-up is gold and cannot be interrupted (`fb8f6ff4`, `e07a93c3`).
- **Still open:** a still player far away kills the boss during the gold wind-up, 14 ticks before its lunge. The stronger check ("the far-side caster is lunged") fails with my numbers, so it was not committed; the boss would need 12 HP. I chose to leave the numbers and record the gap rather than tune them until the test passed.
- **A mismatch I accepted:** my brief said the boss's eyes glow red; they were always pale cyan. Only the gold state's eyes were changed.

## 2026-12-08 to 2026-12-09 — teach/, the tutorial and the walkthrough

- Claude Code built `teach/solution` and `teach/starter` with three checks: solution 3 PASS; starter 3 FAIL on assertions, no script errors; each typical wrong answer prints its planned message (`acc2af21`).
- **I wrote the tutorial's explanations myself, in Chinese**, answering five questions (what a behaviour tree is; Sequence and RUNNING; Selector and priority; conditions and line of sight; why an interrupt resets). claude.ai translated them and added the scaffolding (commands, paths, diagram, quoted output).
- **The fact checks:** Claude Code checked the tutorial and the debugging guide twice before committing. Most errors were claude.ai's scaffolding (the F5 description, the challenge, the DEBUGGING figures). One was in my own sentence: a forgetful Sequence does not restart the wind-up every frame; the wind-up completes, the lunge lasts 1 frame, then it restarts.
- **The walkthrough** (`58cd087c`, `638b1b56`): following the tutorial from a clone broke first on Windows long file names elsewhere in the course repository, then on the challenge, which asked the learner to remove a reset their Selector never had. Both fixed in the tutorial (`0f14aed6`).

## 2026-12-09 — the tryout

- **My roommate** worked exercise 1 from a separate unzipped copy, on my computer, using only the tutorial, with no help from me. About 30 minutes; ran the check twice; passed (`4 checks / 0 failures`). Recorded with their words (`f77c8fe1`).
- **What they found:** my section-3 sentence and the note after it were confusing together; editing the Godot path felt risky; the `{...}` after a failure message was confusing. I rewrote the sentence and claude.ai added a path example and a "how to read a check's output" part (`4f1ef0cd`).
- **A slip of mine:** after the tryout I edited the committed starter's `bt_sequence.gd` in the repository; Claude Code noticed it would fail every check with a script error, and I restored it with `git restore`. The tryout itself used the separate copy.

## 2026-12-09 — my second playtest

With the sound off: the chase, the red interrupt with its stagger, the gold armour (I could tell it cannot be interrupted and could jump away), F3 showing ARMOURED, patrolling behind the rock, and the great wolf's defeat screen with R to fight again all worked. No change.

## 2026-12-12 — the cost, re-measured

The film (game source `35bd9807`) says the cost was not re-measured after the chase and the armour. After watching it, I had Claude Code re-measure on the final game with the same script and method (`7e22fc75`): 31.2–37.4 µs per wolf, still inside 50 µs, against 30.1–32.4 µs before. The runs vary more than their error bars, so the rise may be the machine. The load casts no fireball, so the armour's stagger and gold wind-up were not exercised. I chose not to re-render the film for this; the test report's last section supersedes the film's sentence.

## Who did what

- **Me:** the technique, the boss and every number; the scenarios; both playtests and what to change after each; the chase and armour designs; the tutorial's explanations; choosing which cost figure counts; leaving the far-side gap open; finding and running the tryout; watching the film; asking for the cost to be re-measured.
- **claude.ai:** the brief's text (including the objectives and exercise plan), the prompts, the translation of my explanations, the tutorial's scaffolding, DEBUGGING.md, REPORT.md, this file and the other documents, from my answers and the records.
- **Claude Code:** all code, scenes, tests, mutations, cost runs, the starter and solution, the fact checks, the walkthroughs, the tryout package, the captures and the film, and every commit I asked for.

## Still open

- The far-side damage gap (balancing in the final project).
- A run cycle for both wolves.
- The cost load does not exercise the stagger or the gold wind-up.
- A Sequence `reset()` written without `super()` passes every check while leaving the wind-up's timer running; not yet in the tutorial.
- My learning objectives were not rewritten in my own words.
