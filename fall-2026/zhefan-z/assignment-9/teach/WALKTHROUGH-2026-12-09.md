# Fresh-clone walkthrough record, 2026-12-09

Written by Claude Code (agent). It records two runs through `TUTORIAL.md`, made as a learner would from a local clone
of this repository's `zhefan-z/assignment-9` branch at `E:/7270/walk-a9` (no network). Both runs started from commit
`e07a93c3`. The clone does not contain `TUTORIAL.md` or `DEBUGGING.md`, because those files were not yet committed, so I
read the tutorial from the working copy and ran everything in the clone.

- **Walkthrough 1:** the clone was made at 00:16. It covered sections 2–5 of the first tutorial draft.
- **Walkthrough 2:** a rerun on the same clone. It covered sections 2–5 and the challenge of the corrected tutorial.

How I ran things:
- Godot 4.7.2 headless, `--fixed-fps 60`, through `scripts/run-test.sh`.
- F5 cannot be pressed headless. For the F5 sentences I used scratch probes. Each probe loads the starter's main scene
  (`scenes/open.tscn`), drives the keys with `Input.parse_input_event` and records the boss state on every physics
  tick. The probes are not part of the repository.

## Walkthrough 1: first draft, sections 2–5

| # | What I did | Output | Tutorial change it led to |
|---|---|---|---|
| 1.1 | `git clone --branch zhefan-z/assignment-9 E:/7270/csye-7270-course E:/7270/walk-a9` | `error: unable to create file blender/crystal-palace-1851-claude/research-muse/images/commons/…: Filename too long`, repeated. 26,241 files were not checked out, 907 of them in `assignment-9/`. Fixed in the clone only: `git config core.longpaths true`, then `git restore --source=HEAD :/`, then `git reset -q`. After that, `git status` was clean. | Section 2, new step 0: `git config --global core.longpaths true` before cloning. |
| 1.2 | Imported `teach/starter` once (`--headless --import`) | Exit 0, no error lines. `.godot/` is ignored by git. | None needed. |
| 1.3 | "Press F5" on the untouched starter | `F5 main=res://scenes/open.tscn boss x 340.0 -> 340.0; [["IDLE", 0, 240]]`. The box stands still, as the tutorial says. | None needed. |
| 1.4 | Ran the checks with the tutorial's commands | Works here only because `scripts/run-test.sh:6` is `GODOT="/e/7270/godot/Godot_v4.7.2/Godot_v4.7.2-stable_win64_console.exe"`, a path on this machine. The draft did not say to change it. | Section 2, step 4: change the `GODOT=` line to your own Godot. |
| 1.5 | The three checks on the untouched starter | `EXERCISE 1: 4 checks / 3 failures`, `EXERCISE 2: 4 checks / 3 failures`, `EXERCISE 3: 3 checks / 1 failures`, each exit 1, no `SCRIPT ERROR`. Every quoted FAIL line appears word for word, but among 3, 3 and 1 FAIL lines, and each ends with an observed JSON object. The draft showed one line per check. | Sections 3–5: "On the starter, among its FAIL lines, it prints:". |
| 1.6 | Finding the files to edit | The draft named `bt_sequence.gd`, `bt_selector.gd` and `PlayerInRange` without their folders. | "You write:" lines now give `teach/starter/bt/bt_sequence.gd`, `teach/starter/bt/bt_selector.gd` and `teach/starter/boss/player_in_range.gd`. |
| 1.7 | Pasted the solution's version of each exercise, one at a time, and ran its check | `EXERCISE 1: 4 checks / 0 failures`, `EXERCISE 2: 4 checks / 0 failures`, `EXERCISE 3: 3 checks / 0 failures`, each exit 0. | None needed. |
| 1.8 | `git status` in the clone after the runs | ` M …/logs/starter_ex1_sequence_60fps.log`, and the same for ex2 and ex3. The wrapper rewrites tracked logs. | Section 2, step 5: running a check rewrites its log; that is expected. |
| 1.9 | F5 after all three pass | The draft said the box patrols, winds up when you come close and lunges. The probe showed no patrol: `IDLE@0 x1, TELEGRAPH@1 x45, LUNGE@46 x24, RECOVER@70 x40`, repeating. The player starts 140 px away and in sight. | Section 5's last paragraph: "The player starts 140 px away and in sight, so the box winds up at once …". |

The same session's fact check, which was not part of the walkthrough, led to these other changes:
- "frame" and "tick" are now defined as the same thing (section 1).
- Objective 3 now uses the brief's wording.
- The challenge now asks the learner to add the reset, and gives 24 ticks.
- A labelled note now follows the sentence on the forgetful Sequence.
- `DEBUGGING.md` entries #1, #4, #5 and #8 and its header were changed, and #12 was removed.

## Walkthrough 2: corrected tutorial, sections 2–5 and the challenge

Setup:
- I reset the clone's files from walkthrough 1 with `git restore` (`teach/`, `logs/`).
- `git pull` printed `Already up to date.`: the corrected tutorial is not committed, so there was no new commit. The
  clone is at `e07a93c3`.
- `core.longpaths` stays `true` in the clone, as I set it in walkthrough 1.
- I deleted `teach/starter/.godot` so that the import ran fresh.

| # | Step as written | Output | Tutorial change |
|---|---|---|---|
| 2.1 | Section 2, step 0: `git config --global core.longpaths true` | I could not repeat the clone. The clone already exists. A second full clone off drive E would copy a `.git` that `du` measures at 64 GB, and the only clone location agreed for this work is `E:/7270/walk-a9`. I ran the command itself with `GIT_CONFIG_GLOBAL` pointing to a scratch file, so the real global config was untouched: exit 0, then `git config --show-origin --get core.longpaths` gave `file:…/gitglobal-test	true`. In walkthrough 1, the same setting in the clone's own config fixed the checkout. Not verified: that setting it globally before cloning makes `git clone` succeed. Also, the clone does not "stop": it prints the `Filename too long` errors and leaves those files out. | None yet.<br>**Made (`0f14aed6`):** step 0 now says the clone "prints `Filename too long` errors and leaves those files out, including part of this assignment". A fresh clone after a global setting is still not verified end to end. |
| 2.2 | Step 1: import `teach/starter` once | Exit 0, 0 lines containing "error". | None needed. |
| 2.3 | Step 2: F5 on the starter | `F5 main=res://scenes/open.tscn boss x 340.0 -> 340.0; [["IDLE", 0, 240]]`. Holds. | None needed. |
| 2.4 | Step 4: the `GODOT=` line | Line 6 of `scripts/run-test.sh` is the `GODOT=` line, and its path exists on this machine, so I had nothing to change. The step reads clearly. I could not test it from another machine. | None needed. |
| 2.5 | Sections 3–5: each check on the untouched starter | `EXERCISE 1: 4 checks / 3 failures`, `EXERCISE 2: 4 checks / 3 failures`, `EXERCISE 3: 3 checks / 1 failures`, each exit 1. All three quoted starter lines appear word for word among the FAIL lines. No `SCRIPT ERROR`. | None needed. |
| 2.6 | Step 5: `git status` after those three runs | Printed nothing. The starter's logs were rewritten byte for byte the same, so git does not show them as modified. They show as ` M logs/starter_ex…_60fps.log` only after a run whose output changes (2.7). | None yet: "git status will show those logs as modified" is true only once a check's output changes.<br>**Made (`0f14aed6`):** step 5 now says "When your output differs from the committed log, `git status` shows that log as modified." |
| 2.7 | Pasted each solution file, one at a time, and ran its check | `EXERCISE 1: 4 checks / 0 failures`, `EXERCISE 2: 4 checks / 0 failures`, `EXERCISE 3: 3 checks / 0 failures`, each exit 0. Then `git status`: the three `logs/starter_*` logs and the three pasted files modified. | None needed. |
| 2.8 | Section 5's last paragraph, F5 after all three pass | **Winds up at once:** `IDLE@0 x1, TELEGRAPH@1 x45, LUNGE@46 x24, RECOVER@70 x40`. Holds.<br>**Walking away to the left** (A held 120 ticks): the box never patrols in 520 ticks. Each lunge carries it toward the player (boss x 340 → 160 → 40), and the player stops at the wall, x 16: `TELEGRAPH@111 x45, LUNGE@156 x24, …`.<br>**Walking right, past it** (D held 240 ticks): `PATROL@111 x328`. Holds.<br>**"Or behind the rock":** `scenes/open.tscn`, the scene F5 runs, has no rock (probe: `rock=false`). The rock is in `scenes/behind_rock.tscn`.<br>**Coming back and firing during the wind-up:** `TELEGRAPH@439 x38, STAGGER@477 x40`. Holds. | None yet: there is no rock in the F5 scene, and walking left does not shake the box off.<br>**Made (`0f14aed6`):** the paragraph now names `scenes/open.tscn` and says to walk right, past the box. It says walking left does not work, and that the rock is in `scenes/behind_rock.tscn` (F6). Checked after the change: F6 on `behind_rock.tscn` with no input gives `IDLE@0 x1, PATROL@1 x299` (boss x 340, player x 200, behind the rock): the box ignores the player. |
| 2.9 | Challenge: "the Selector you wrote in exercise 2 passes all three checks without resetting anything. Hit the boss during its wind-up … it lasts 24 ticks instead of 45." | **With the solution's Selector pasted, as this walkthrough did:** that Selector already resets, so the next wind-up already lasts 45. The ex2 check's line: `# near_hit: TELEGRAPH@0 x21, STAGGER@21 x40, IDLE@61 x1, TELEGRAPH@62 x45`. In play: `STAGGER@477 x40, …, TELEGRAPH@518 x45`.<br>**With a Selector written from section 4** (first child that does not fail, no reset): `4 / 0`, `4 / 0`, `3 / 0`, each exit 0, and `TELEGRAPH@62 x24, LUNGE@86 x24`. So 24 holds for the check's hit, which lands 21 ticks into the wind-up. In play the hit landed 38 ticks in, and the next wind-up lasted 7: `STAGGER@477 x40, …, TELEGRAPH@518 x7`. It lasts 45 minus the ticks the first wind-up had run.<br>**With the reset added** (`children[active_index].reset()` when a different child answers): `4 / 0`, `4 / 0`, `3 / 0`, `TELEGRAPH@62 x45`; in play, `TELEGRAPH@518 x45`. A Sequence that has only `_tick()` written and no `reset()` override gives the same 45. | None yet: "24 ticks" holds only for a hit 21 ticks in. A learner who pasted the solution's Selector sees 45 at once.<br>**Made (`0f14aed6`):** "Try it" now starts from "a Selector written from section 4", and says to write your own if you pasted the solution's. It says the next wind-up "is shorter than 45 ticks, by exactly the ticks the interrupted one had run (24 ticks when the hit lands 21 ticks in, as in the ex2 check)". That matches 24 = 45 − 21 and 7 = 45 − 38 above. |
| 2.10 | Reading the code behind 2.9 | Read from the code, not observed: `BTComposite.reset()` (`teach/starter/bt/bt_composite.gd:17`) resets the children but not a learner's `running_index`. After the Selector's reset, a learner's attack Sequence therefore resumes at Telegraph without asking PlayerInRange first. The solution's Sequence overrides `reset()` to clear `running_index`; the tutorial asks only for `_tick()`. | None yet.<br>**Made (`0f14aed6`):** "Try it" now adds "make sure your Sequence's `reset()` also clears the running-child index you stored in exercise 1". Checked after the change, with the reset Selector and a learner's Sequence: a `reset()` that sets `running_index = 0` and calls `super()` gives `TELEGRAPH@62 x45`. A `reset()` that sets `running_index = 0` without `super()` gives `TELEGRAPH@62 x24`, because the children, including Telegraph's timer, are no longer reset. All three checks still pass. The tutorial does not mention `super()`. |

At the end of walkthrough 2, the clone has the three solution files pasted, with the solution's Selector. `teach/starter/`
and the three `logs/starter_*` files show as modified there. Nothing in the clone was committed.
