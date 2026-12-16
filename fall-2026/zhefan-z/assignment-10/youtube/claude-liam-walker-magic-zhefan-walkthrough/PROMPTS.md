# PROMPTS — A Behaviour Tree for the Great Wolf

The prompts that made this film, and the prompts shown in it. Agent-written record (Claude Code), 2026-12-09.

## The production prompt (Zhefan's, prompt-9 Part B, verbatim)

```
Part B - the film. Read E:/7270/brutalist.art's README and the
godot-walkthrough skill with the walker modifier; use the show-tell
skill for Explain if the checkout has it (it did not in A8; draw simple
pictures then). Free local pipeline only. One landscape 4K film, at most
15 minutes (aim for 8-10), from the game source at the current commit:
 - Walker opening/summary.
 - Explain (short): what a behaviour tree is and why games use it, with
   the three results; no claim about a commercial game's AI unless you
   cite a talk or postmortem, otherwise say it is my reading. Then the
   learner and the four objectives.
 - Show (longest): real captured play, labelled "scripted input" with
   the revision: the boss in both scenarios with the debug view on (the
   leaf text, the circle, the ray turning red behind the rock), the red
   wind-up and a stagger, the gold armoured wind-up and a jump away, the
   chase after a far hit. Then the key lines of the implementation
   (Sequence._tick, Selector._tick, PlayerInRange.in_range, the armour
   flag), each followed by the behaviour it produces.
 - Try: exercise 1 from the starter: the check failing with its message
   (real output), the fix, the check passing (real output); then the
   challenge (add the reset) a viewer can try from the repository.
 - Close: what the checks prove and what they do not; the tryout (my
   roommate, exercise 1 passed in about 30 minutes, no help, the three
   changes); one next step (the run cycle and the far-side balance in the
   final project); human and AI contributions; the revision shown.
 - Verdict -> Your Turn -> regular outro.
 Label scripted input, held frames and anything reconstructed. Run the
 checker and the final export's render-integrity gate; fix and re-render
 until both pass. Keep media out of git; commit the beat sheet, script,
 prompts, coverage and capture records as "Film (agent, Brutalist
 godot-walkthrough)". Report the file name, path, length, size and
 SHA-256, the game-source revision shown, and stop.
```

The checkout has no show-tell skill (`E:/7270/brutalist.art/skills/make/` has none), so Explain uses simple
pictures drawn with the toolkit's existing Remotion components (the tree as a list, three result cards).

Two approvals Zhefan gave in this session, both quoted from the answers: "Start them yourself (Recommended)" (the
agent starts the windowed Movie Maker runs) and "Yes, move the cursor (Recommended)" (`Input.warp_mouse` during the
casting takes).

## B00 — the opening ask (ClaudeComposerAsk): an illustrative reconstruction

Shown and labelled on screen as "Illustrative reconstruction, not a transcript". No such Walker session happened.
The game came from `CHANGE-BRIEF.md`, which claude.ai drafted from Zhefan's choices.

```
Please use Walker to convert my game design document about The Little Flame Witch, a young witch who fights a great
wolf boss, into a playable Godot project: give the wolf a behaviour tree it can be staggered out of, an armoured
wind-up you must jump away from, and a debug view of its decisions.
```

Result lines (measured, not invented): "Built: the great-wolf boss room, Godot 4.7.2." / "Brain: a behaviour tree
written from scratch in GDScript." / "Rules R1-R8: 36 checks pass at 30, 60 and 144 fps." (`TEST-REPORT.md:59`).

## B34 — Your Turn (paste-ready, for a viewer with the repository)

```
I wrote my own Selector for exercise 2 in teach/starter. Don't fix it. Walk me through the challenge in TUTORIAL.md
section 6: hit the boss during its wind-up, count the next wind-up in ticks, then let me add the reset myself and
check my one-sentence explanation.
```

**The experiment:** count the second wind-up. If it is shorter than 45 ticks, you have seen the bug objective 4 is
about. Then add the reset yourself and explain it in one sentence. The prompt keeps the learner doing the work: it
asks Claude not to fix the Selector.
