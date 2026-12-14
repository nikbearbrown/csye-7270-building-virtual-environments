# PROMPTS — The Little Flame Witch: Why It Is Built This Way

The prompts that made this film, and the prompts shown in it. Agent-written record (Claude Code), 2026-12-12, run 7.

## The production prompt (Zhefan's prompt-7, verbatim)

This film is film 2 (godot-gdd) of Part B. The whole prompt is quoted, unchanged.

```
Read CLAUDE.md first, then CHANGE-BRIEF.md (all revisions), HANDOFF.md
(all of A10), PLAYTEST-2026-12-12.md, TEST-REPORT.md, GDD.md, README.md,
FRICTIONAL.md, SOURCES.md, PERFORMANCE.md, and the A9 film folder
(../assignment-9/youtube/ or wherever A9 kept its beat sheets, scripts
and coverage records) for how the A9 film was made. Rerun everything
with bash scripts/run-all.sh (APPDATA=E:/7270/scratch-appdata); if
anything fails, stop and report. Same rules as before: only
assignment-10/, never push, no Co-Authored-By, never edit shaders/,
teach/, earlier assignment folders, CHANGE-BRIEF.md's earlier text or
TUTORIAL.md's prose; Godot 4.7.2 API only. Never write that I did,
played, saw or decided something unless this prompt or a committed file
says so. No game code changes in this run: if a film needs one, stop
and ask.

Part A - my exe playtest, committed first.
1. Append to PLAYTEST-2026-12-12.md unchanged:

   ## Third session, 2026-12-12 evening: the exported build
   I played build/windows/walker-magic.exe (the release export from
   run 6, SHA-256 82ad37c2...afeb3) by double-clicking it, sound on.
   I did, and found working: a full session by keyboard from the title
   through level 1 and the great wolf to the end screen, pausing with
   Esc, resuming and quitting; the music, sound effects, fireball
   particles, animations, torches and embers, the hurt flash and the 3D
   cave behind the play; dying to the great wolf on purpose and
   starting again; quitting, relaunching, and seeing my best time on the
   title; the 3D Gallery's rock stopping me; the tips card; both
   cooldown bars readable; a dash through a lunge; INTERRUPT! and
   ARMOURED; with the sound off, the warnings and the lunge still
   readable. Playing against the great wolf: standing at the edge of its
   sight, it reacted as I expected; hiding behind the rock after a hit
   and coming out while it was still chasing, it reacted as I expected.
   My words: "感觉不错" (feels good).

2. Update TEST-REPORT.md, README.md and the ledger: the export is
   played by me (export-ready, with this evidence); the human check of
   the AI is done; the whole-game row lists each earlier layer and where
   I saw it. In SOURCES.md, the labour-separation "Stage reached" is
   Export (the course's options: Game brief / Build / Playtest /
   Inspect / Revise / Export). Commit: "Exe playtest and export-ready
   evidence (mine, recorded by claude.ai from my words); documents
   updated (agent)".

Part B - the two films. Read each installed Brutalist skill
(godot-walkthrough, godot-gdd) and the walker modifier and follow them
exactly, the way the A9 film was made: Walker opening/summary and
Verdict, then Your Turn, then the regular outro (with sound this time:
A9's outro was silent, a known gap); AI narration by the same voice as
A9; native 4K landscape; every gate and check the skills run; scripted
input captures, reconstructed views and held frames labelled on
screen. Captures use APPDATA=E:/7270/scratch-appdata so my real save is
never touched; say so on screen where a restart is shown. Both films
show the same game-source revision: name it (the commit) in each film
and in HANDOFF. Keep MP4s and audio out of git; commit beat sheets,
scripts, prompts and coverage records.

3. Film 1, godot-walkthrough: what the finished game does, in real
   play from launch: the title and keyboard focus; the opening scene;
   level 1's core loop with the earlier layers in context (generated art
   and sound, A3 assets in the cave backdrop, shader and material,
   particles, animation wired to actions, the run cycle); the tips card
   and the before-scene; the great wolf doing its job (sight, chase,
   red wind-up, lunge, interrupt, gold armour, the rock as a hiding
   place, the dash through a lunge, the F3 debug view briefly); a
   failure and recovery; completion, the after-scene and end screen;
   quitting and relaunching with the best time surviving; the pause
   menu; the 3D Gallery (A3 assets and the A4-style 3D collision).
4. Film 2, godot-gdd: why it is specified that way. Walk GDD.md with
   game evidence, keeping proposed, implemented, tested and human
   decision pending apart; the pitch ledger item by item (delivered,
   changed, dropped, added) with evidence or reason; the behaviour tree
   as it works in the finished game, my audit and what it found
   (prediction 1 failed, the rock fix, the prediction holding after);
   the save rules and their tests, the real save folder untouched; the
   export state (preset, pack listing, release SHA-256, my play of the
   exe). The Verdict names the five capacities, each with its moment
   and commit exactly as FRICTIONAL.md has them.
5. For each film: duration, size, SHA-256, file name, the game-source
   commit shown, gate results; any check that failed and what you did.

Then stop and report. I will watch both films, upload them, and give
you the links; the clean clone, push, ZIP and SUBMISSION come after.
```

## The mid-run addition (Zhefan's message during run 7)

Zhefan's words, verbatim (English as given, then the Chinese original):

> "If you hide behind the rock and wait for the cooldowns, the best time gets longer. To get a good time you have to
> combine the skills (dash, interrupt, reading the armour), not just hide."
>
> "如果躲在石头后面反复刷技能cd，best击败就会变长，所以想要优秀成绩必须要灵活使用技能组合，不能直接躲着"

The message asked for these words in `PLAYTEST-2026-12-12.md`, in `GDD.md` and in the GDD film, where the rock and the
save rules meet, as Zhefan's observation from play with the audit evidence, and said: "Do not change the game for it."
(The rest of the message is summarised here, not quoted.) Done in commit `57df00642` (PLAYTEST, GDD A10.8b) and in the
GDD film's B22.

## Prompts shown on screen

Both are Walker composer cards drawn by the toolkit's `ClaudeComposerAsk`. The opening card is an **illustrative
reconstruction**, labelled so on screen and in the narration, not a transcript of a real session: the real input was
Zhefan's change brief, its revisions and `GDD.md`. The Your Turn card is a prompt offered to the viewer.

### B00 (ASK): greeting "Jambo, Liam"

```
Please use Walker to convert my game design document about The Little Flame Witch, an HD-2D cave action game where a young witch aims fireballs through a cold cave to reach the great wolf that guards it, into a playable Godot project, and tell me which of its promises the build keeps.
```

Output lines on the card: "GDD: version 2.0 (2026-11-21) and its A10 update."; "Pitch ledger: 4 delivered, 4 changed, 3 dropped; 4 added."; "Every section mapped; proposed kept apart from tested."

Role: Walker B00 - ClaudeComposerAsk, an illustrative reconstruction (labelled), not a transcript; the real inputs were GDD.md (version 2.0 and its A10 update) and CHANGE-BRIEF.md. Output lines are counts from the committed records.

### B28 (HANDOFF): greeting "Your turn."

```
Please use Walker to revise one design hypothesis in my GDD: G3, "tension at the great wolf's entrance", is implemented but no person has judged it. Rewrite it as one claim a playtest could reject, name what a tester must see or say, and write that play check. Don't change the game.
```

Output lines on the card: "One hypothesis: G3."; "A claim a playtest could reject."; "The check, before any change."

Role: Your Turn - a bounded prompt to revise one design hypothesis and specify its test; Liam signs off before the outro.

## The Verdict correction (Zhefan's prompt, 2026-12-14, verbatim)

Before it, Zhefan asked for a read-only check of a reviewer's finding (Gemini, reading film 2): that the Verdict
expanded the capacity tags wrongly. Claude Code confirmed four wrong names, changing nothing (summarised here, not
quoted). Then:

```
Fix it. The five terms, exactly: PA Plausibility Auditing, PF Problem
Formulation, TO Tool Orchestration, IJ Interpretive Judgment (American
spelling), EI Executive Integration.
1. FRICTIONAL.md and SOURCES.md: correct the names in place (these are
   not under CHANGE-BRIEF's dated-revision rule), and add a dated entry
   to FRICTIONAL.md: "2026-12-14: I checked film 2 with Gemini, which
   found wrong capacity names in the Verdict; Claude Code confirmed four
   (the agent had expanded the abbreviations itself in run 6, commit
   85b5972e2; my prompt gave only the abbreviations); fixed in the
   documents and film 2." Mark it as a Plausibility Auditing moment
   caught outside the automated gates.
2. Film 2: fix the names in make_sheet2.py, the beat sheet, SCRIPT.md,
   the B27 card lines and the evidence copy. In the Verdict, show each
   tag beside its name (PA, PF, TO, IJ, EI) and say it ("P A,
   Plausibility Auditing: ..."). Give TO commits too: the first and
   last A10 HANDOFF runs, for example 3e549b025 (run 1) and 85b5972e2
   (run 6), verified with git log.
3. Revoice only B27 with the same voice, realign its words, re-render
   only B27 with the same 97.5% inset as the other boards, run the
   final with every gate, and check words.json for all five exact
   terms. Report the new duration, size, SHA-256 and the Verdict's
   start time.
4. grep every file again for the wrong names; none may remain.
5. Commit (agent, the dated entry mine as recorded); do not push.
```
