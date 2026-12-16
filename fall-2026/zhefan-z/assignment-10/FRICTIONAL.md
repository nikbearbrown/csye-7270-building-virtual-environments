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

---

# FRICTIONAL — Assignment 10 (finishing The Little Flame Witch)

*Added 2026-12-12 by Claude Code (agent) at Zhefan's request, from `HANDOFF.md`, the dated revisions of
`CHANGE-BRIEF.md`, the commit log and the `PLAYTEST-*.md` records. Where an entry rests only on Zhefan's own words in
their run-6 prompt (not in a committed file before it), it says so. The A9 section above is kept as written.*

**Who did what, in one line:** claude.ai drafted the brief, its revisions and every prompt from Zhefan's decisions,
and wrote up their playtests from their words; Claude Code (Opus 5.5) built, tested, measured and committed at their
request; Zhefan decided, played and approved.

## The runs, in order

| Run | What | Commits |
|---|---|---|
| — | The brief, committed before the first prompt (their decisions; claude.ai drafted the text) | `3e434ba75` |
| 1 | Paths, baseline (43 runs, 6 teach checks at A9 counts), CLAUDE.md draft, inspection | `3e549b025`, `57f6a0e8c`; their review `e3a5edc40`; revision 1 `2023fc6a7` |
| 2 | Read-only state, chase-stop hysteresis, pause test, the audit; persistence | `0959c0344`, `e868a4379` |
| 3 | The rock fix (two stops), the portraits, the front door | revisions 2 and 3 `326b8c5eb`, `cf593463b`; `fc0919d74`, `e89ff9546`, `e8e091f29`, `27038b5c8`, `ac3c54496` |
| 4 | Their playtest, the boss-room interval, the gallery line, the 3D cave and the rock | `e70b6a762`, `83c66cfaf`, `8cfb1847a`, `cb9e651ab`, `45e4b4352`, `99576a30e` |
| 5 | The rock as a hiding place, the run cycle redone, the look in all three scenes | `4938d3b79`, `bfa1a413e`, `a97dc9b69`, `d61abd7af`, `8ee902143`, `b0ebc6eb9`, `7fb24ffc5` |
| 6 | Their second playtest, the run cycle and its assertion, revision 6, the export, these documents | `6626d938b`, `72d0cfe97`, `9e53dad52`, `da826aab7`, `6a37a5646`, `49e38a7f9`, `8a47dbc89` |
| 7, 8 | The exe playtest record, the two films, the capacity names corrected (7); film links, SUBMISSION, push, the clean clone (8) | `57df00642`, `161d0a596`, `484fc7c85`; run 8's commit is the submitted one, named in the Canvas note |

## The frictions

- **The stops where an A9 assertion would change.** Claude Code stopped three times rather than change an A9 check:
  - in run 3, when the sight fix alone still let the wolf attack and an R8 assertion would change; Zhefan decided the
    rock stops the wolf's body (revision 3);
  - again in run 3 on the walk-in lunge distance; they approved exactly six rewritten assertions (`e89ff9546`);
  - in run 6, on `test_end_screen` (one more Esc for the tips card) and the level-1 fireball cue in
    `test_boss_cooldown`, which revision 6 did not name. Their words: "Revision 6 should have named test_end_screen and
    the level-1 cue"; they approved both after the stop (`49e38a7f9`). The auto-mode permission check had refused those
    two edits until they approved them.
- **The prediction that did not hold.** Their prediction 1 (the wolf would stand by them behind the rock without
  attacking) was wrong on the A9 code: the wolf walked into the rock and, its eye inside the rock box, saw through it
  (revision 2). After the fix the predicted behaviour holds. Their prediction 6 was wrong too: the A7 pin records no
  animation (revision 1).
- **The portraits found on the A8 branch.** The story scenes needed their generated portraits; Claude Code found them
  read-only on `zhefan-z/assignment-8` (`1020be792`), RGB on a flat green background, and made keyed copies
  (`e8e091f29`).
- **What their first A10 playtest found that every test passed** (`e70b6a762`): their A3 3D assets were not in the levels,
  the gallery's purpose was unclear, the rock looked like a door, and holding attack won.
- **The run cycle, twice.** The first one looked to them like the body's halves twitching (revision 5); the second, from
  the lunge's poses, they found "不错" (good) in their second session (`6626d938b`).
- **From their run-6 prompt only** (no earlier committed record): they clicked a button before reading its conditions, and
  the conditions were sent after; a network drop during a session; and a launch of their that opened Godot's project
  manager instead of the game.
- **Claude Code's own slips this assignment:** in run 6 it ran a full rerun while still editing game files, so one
  test saw a half-written script (rerun on a clean tree); its first export pack shipped 17 preview scenes, two
  experiment scenes and edit logs (fixed in the preset before the release export); a fight that ends on tick 727 in
  one test and 775 in another from the same recipe was left uninvestigated (HANDOFF run 5).

## The five capacities, each one moment

- **Plausibility Auditing (PA): their A9 playtest.** Every test passed, but playing they found the great wolf's warning range
  too small (they could hit it from far away) and both wolves sliding on one frame (`PLAYTEST-2026-12-09.md`). Their
  response: the chase in A9 (`f305e33d1`, `91e99346e`) and the run cycle in A10 (`72d0cfe97`, `9e53dad52`).
- **Problem Formulation (PF): the great wolf's rules R1–R8 and the tree's priorities,** written in their A9 brief before
  Claude Code wrote any code (`2d2c74246`, 2026-12-08). In A10 the same habit: the save rules were written before any
  save code (`3e434ba75` section 3, before `e868a4379`).
- **Tool Orchestration (TO): the order of A10's runs** (inspect and baseline; AI audit and persistence; front door;
  difficulty and backdrop; the look; export and documents; films; clean clone), each run starting from `HANDOFF.md` and
  rerunning every suite; planned with claude.ai, approved and sequenced by them, with stops where they decided (the table
  above; each run's "Start of run" in `HANDOFF.md`; the first HANDOFF run `3e549b025`, run 1, to `85b5972e2`, run 6).
- **Interpretive Judgment (IJ): the rock as a hiding place.** Tests could say the wolf stops at the rock; only they could
  decide a safe spot should be defence only: the witch hides behind it, the wolf cannot follow, fireballs cannot leave
  it (revision 5 `4938d3b79`; `bfa1a413e` with `test_rock_hiding`).
- **Executive Integration (EI): the HD-2D cave as their game's identity,** from their GDD ("an HD-2D cave action game",
  `GDD.md` line 9; the A8 pitch `pitch-a8/PROJECT-BRIEF.md`) to A10: they insisted the 3D cave be added ("this is my
  game's feature", their words in their run-6 prompt), their A3 assets reach the levels through it, in both rooms and the
  title (`99576a30e`, `8ee902143`, `b0ebc6eb9`, `7fb24ffc5`), with "look lavish by simple means" as the bar
  (revision 5). The A4 origin they name is outside this folder and was not checked here.

## Changed pitch items (referenced from the ledger)

- **The HD-2D cave.** Planned: 2D sprites standing in a 3D cave. Built: the 3D cave behind 2D gameplay, the fallback
  the A8 risk section named, so no test, node path or tick changed (brief section 4b; their decision). In the gallery the
  mage walks among the A3 props.
- **The look.** Built: depth of field, fog, light shafts, fire lights, crystals, embers, the fireball's light, impact
  sparks, a short camera shake, the fall's burst (run 5). Dropped: hit-stop and the boss title card (section 6).
  The camera shake, predicted dropped, was built in run 5 as part of revision 5's "lavish by simple means".
- **Story scenes.** Three, not four: the campfire scene went with the campfire. The tips card (revision 6) is new.

## Who did what (A10)

- **Zhefan's own decisions:** every brief decision (the export target and templates, what is saved, the 3D gallery, the
  pitch items to finish, the HD-2D cave as a backdrop, the story scenes, no tag); the rock stopping the wolf; the rock
  as a hiding place; the doubled boss-room interval; the run cycle's second try and its approval; revision 6's dash,
  feedback, bars and tips card; every assertion change approved; both A10 playtests and the look checks; installing
  the export templates.
- **Suggested by claude.ai, approved by them:** the brief's and the revisions' text, the save rules (from Module 15's
  corrected rules), the test contract and the predictions drafted from their decisions; every prompt; the written-up
  playtests.
- **Proposed by Claude Code, approved by them:** the four readings of the save rules (version below 1 is corrupt, `5.0`
  is a whole number, a tie is not a new best, paused ticks do not count) and the hysteresis test's `invulnerable`
  fixture (revision 2); the reading that the 160 px boundary cannot flicker while the 60 px one can (revision 1).
- **Claude Code's work:** all code, scenes and tests; the audits, mutations and cost runs; the portrait keying; the
  capture screenshots; the export preset, pack listings, release export and launch; `HANDOFF.md`, `PERFORMANCE.md`,
  `TEST-REPORT.md` and these documents from the records; every commit they asked for.
- **Not theirs:** the lunge-passes-the-rock variant was measured by Claude Code and not taken by them (it failed the
  seeded-pause check at 144 fps, unexplained).

## 2026-12-14 — the capacity names, caught outside the gates

*Zhefan's entry, recorded by Claude Code at their request:*

2026-12-14: I checked film 2 with Gemini, which found wrong capacity names in the Verdict; Claude Code confirmed four
(the agent had expanded the abbreviations itself in run 6, commit 85b5972e2; my prompt gave only the abbreviations);
fixed in the documents and film 2.

**A Plausibility Auditing (PA) moment, caught outside the automated gates.** Every gate on film 2 had passed (the
evidence check, GATE V, the decode and loudness checks); none of them reads what a word means. Four of the five names
had been wrong since run 6 in this file, in `SOURCES.md` and in film 2's narration and card; the agent's own
expansions stood where Plausibility Auditing, Tool Orchestration, Interpretive Judgment (American spelling) and
Executive Integration belong. Problem Formulation was right.
