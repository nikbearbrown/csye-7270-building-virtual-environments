# FRICTIONAL — Teach One Game-AI Technique (Assignment 9)

My Assignment 8 log is in `../assignment-8/FRICTIONAL.md`.

## Entries

### 2026-12-11 to 2026-12-13 — Choosing the technique and designing the drone's brain

- **Date and what I was working on:** 2026-12-11 to 2026-12-13. Reading Assignment 9, choosing the technique to teach, then settling the enemy's design one item at a time.
- **I tried / expected:**
  - At first I thought my game map (my design notes, one file per topic) would count for this assignment. Claude said it does not: the assignment needs a technique that really runs in the game, with deterministic tests, a measured CPU cost, a toggleable debug view and more than one scenario, plus the starter and solution projects.
  - I chose an "enemy state-machine brain". I first asked whether that meant running a small local model as the brain; Claude quoted the assignment: a state machine is the first example, and LLMs and reinforcement learning are only "allowed".
  - The enemy is a small reconnaissance drone assembled by an AI, with three states: Patrol, Suspicious (question mark, goes to check) and Discovered (exclamation mark, fires; it only fires and does no damage).
- **What happened:**
  - On "how much of the body must be seen", Claude recommended an awareness value that rises over time. I corrected it: in Metal Gear Solid it is a threshold; with enough camouflage you are never seen however long you stay, nothing fills up. It became a threshold, and camouflage changes the distance.
  - I asked how it works in reality. Claude looked up the Johnson criteria (recognizing "an enemy" takes several times the detail of noticing "something"). From that I set: discovery distance = 1/5 of the suspicion distance, a partly hidden body multiplies both distances by the square root of the exposed fraction, and the standing suspicion distance is 50 m.
  - I thought ChatGPT had put the drone model into the game; Claude checked, and the game has no drone, only the .blend files under design.
  - I brought in a research summary on Metal Gear Solid's stealth (parameters the community extracted from the game files, and player tests). From it I set two view zones (suspicion 80° × 60°, discovery 48° × 36°), a blind spot directly below, a stand / walk / run × lights on / off distance table, and hearing for footsteps and landings only (10 m). Claude called "the distances at which the drone detects the player" the "drone's camouflage"; when I asked, it clarified that camouflage belongs to the player.
  - I want the range circles (sound and view) always shown, for testing, understanding and the film; the debug view the assignment asks for is toggled separately on F3.
- **What I did:** Decided all of the design above; wrote the learning objectives myself as three paragraphs; set the rule for losing the player to "only when the player is completely out of sight", because the drone already knows where you are.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) read the assignment, my design document and my game map, looked up stealth-game sources and the Johnson criteria, asked me about every detail that was not decided, and wrote my decisions into my game map. Recommending an accumulating awareness value and the "drone's camouflage" wording were its mistakes; I pointed out both.
- **What I understand now / still do not understand:**
- **Evidence and next step:** the design notes are in my game map (Chinese, not uploaded). Next: write CHANGE-BRIEF.

---

### 2026-12-13 to 2026-12-14 — Writing CHANGE-BRIEF, first upload

- **Date and what I was working on:** 2026-12-13 to 2026-12-14. Writing CHANGE-BRIEF as step 1 of the assignment; it has to be committed before the first prompt that asks an AI to write code.
- **I tried / expected:** Claude drafted it in the structure the assignment asks for, and I reviewed it item by item through multiple-choice questions.
- **What happened:**
  - Drafting exposed rules that were not clear yet: when the drone counts the player as lost, what happens when it sees the player again while Suspicious, what counts as one footstep, and how fast the drone turns. Claude asked me about each.
  - The test map is a copy of the subway map and has no lights, so the lights-on / lights-off scenes could not work. I decided on one switch for every light in the scene, reusing the Assignment 6 switch and ceiling lights, built after the brief is committed.
  - For the starter and solution, Claude said the player model's licence says "not to be used outside this project", so it could not go into the exercise projects. I pointed out that teach/ is inside this project; the exercise projects carry the real player, its real controls and the whole tablet system, because this is meant to become a game.
- **What I did:** Reviewed and confirmed every item in the brief: the budget loosened to 0.2 ms per drone per frame, E3 checks the state in a given scene, and four predicted learner challenges chosen from the candidates.
- **What Claude or another person contributed:** Claude drafted the brief's structure, the wording of the measurable rules, the evidence split, the predicted implementation failures and the short answers, and translated the brief into English.
- **What I understand now / still do not understand:**
- **Evidence and next step:** `walker-survival-shooting/CHANGE-BRIEF.md` (this upload). Next: build the lights in the test map, then start on the drone.

---

### 2026-12-16 — The drone's gunshot

- **Date and what I was working on:** 2026-12-15 to 2026-12-16. Making the gunshot for the drone's firing with Stable Audio 3 Small SFX in my local ComfyUI.
- **I tried / expected:** Generate one single shot only and play it once per shot in the game; the three-round rhythm comes from the code. I chose a real-bullet sound, not an electromagnetic or sci-fi one. The first prompt asked for "small calibre, short, dry", and I expected one crisp shot.
- **What happened:**
  - The first version (A32, `00162`–`00167`) sounded like shooting little candy pellets: too light and thin.
  - I asked for the sound of a 9mm pistol round. The second version (A33) changed the prompt to a 9mm pistol with a loud, punchy, deep hit; `00168` was much better, and I took it.
  - While logging it, Claude found that the negative prompts it had written did nothing: we always use CFG 1.0, and at that setting ComfyUI does not use the negative prompt. My asset log had recorded this already (found during the terminal-sound rounds); the second version improved only because the positive prompt changed.
- **What I did:** Chose the real-bullet sound, listened to both rounds, rejected the first, asked for 9mm, chose `00168` (confirmed on 2026-12-16 when Claude asked which of the batch's two files I meant).
- **What Claude or another person contributed:** Claude wrote both prompts, read the seed and settings out of the FLAC files into my asset log, measured the loudness every 50 ms, and cut the game's OGG to 0.8 s (a fade at the end, removing a small blip at the very end of the file).
- **What I understand now / still do not understand:**
- **Evidence and next step:** the game file `walker-survival-shooting/godot/assets/audio/sfx_drone_gunshot.ogg` (in the start point below); my asset log (SOURCES.md) and the original FLAC are in my working folder and not uploaded yet. On 2026-12-16 it was wired into the game: the drone plays it once per shot. When it was wired in, the 99th percentile in `cost_drone_brains` went over the budget (about 2.4 ms > 2 ms); Claude found that starting the sound was counted inside the brain's frame and moved it to after the physics step, back to about 0.6 ms; `test_drone_brain` 51 PASS, `test_layer_boundaries` 29 PASS.

---

### 2026-12-16 — Step 1: the English start point and the agent's CLAUDE.md

- **Date and what I was working on:** 2026-12-16. Step 1 of the assignment: a separate agent session revises the Assignment 7 CLAUDE.md for Assignment 9 from `prompt-1.txt`, and the agent's draft and my review are committed separately. So that the agent has files to read, I first put the game, `teach/`, `scripts/` and `logs/` into this repository as an English start point.
- **I tried / expected:** The assignment's order is Step 1 first, then the agent writes code. We did it the other way round: the drone, its tests and the exercise projects were built first, from 2026-12-14 to 2026-12-16, and Step 1 came afterwards. I expected the agent to read only the files in this repository and write a CLAUDE.md of at most 120 lines with a file and line for every fact.
- **What happened:**
  - For the English start point I first chose "translate everything", but most of what had to be translated was the tablet OS, the file system, the memo app and Locke, which have nothing to do with the drone. I changed it to translating only the related parts; the rest is uploaded unchanged with its Chinese comments, and the logs of the tests that print Chinese are not uploaded. The starter's exercise instructions are comments, so I could not strip the comments as in Assignment 8. On the English copy every test passes with the same counts as before.
  - I opened the agent session in my working folder, before this repository had the start point. The agent noticed the folders did not match and stopped to ask where to write. After the start point was committed I answered "It is there now, look again" and pasted the same prompt again. From then on it read and wrote only in this repository, changed only CLAUDE.md (97 lines) and committed nothing.
  - Review: most files and lines were right, and the Godot names it listed all exist in 4.7.2 (checked with ClassDB). One error: the line numbers for `drone_sight_data.gd`. It read several files in one `cat -n`, so the numbering ran on from the previous file.
  - It pointed out that the code does things the brief did not say (the 3 s stop at each patrol point, the seeded random firing spread). The reason: the brief's 15 revision entries were only in my working copy and had never been uploaded. They were translated during the review and committed on their own.
  - In the review Claude said "No navigation (NavigationAgent3D)" was added by the agent and is not in the brief. That was Claude's mistake: the brief says "Patrol uses straight-line flight, not `NavigationAgent3D`" (line 118, section 8), and the agent's line reference is correct. (Found on 2026-12-16 while sorting the records of those days; corrected here.)
- **What I did:** Decided to translate only the related parts and upload the rest with its Chinese; pasted prompt-1 into the agent session and answered its question; confirmed the 4.4 cost-method revision, the gunshot file `00168`, the ? / ! icons as they are, and the drone model's details as they are; kept "No navigation"; agreed to commit the draft, the brief revisions and the review separately.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) in my main session drafted prompt-1 (the two Ownership sentences "the blanks stay blanks" and "solution code is never copied into the starter" were its additions, which I kept), built the English start point (translated by it and the subagents it started, checked by a script that only comments and Chinese strings changed and the line counts did not), reran every test on the English copy, wrote the English excerpt of the agent session, reviewed the agent's draft and translated the brief revisions. A separate agent session (Claude Opus 5.5) wrote the CLAUDE.md draft.
- **What I understand now / still do not understand:**
- **Evidence and next step:** the commits start point 4c23c9e8 → agent draft eb8b41a7 (`walker-survival-shooting/CLAUDE.md`, `prompt-1.txt`, `session-1-excerpt.md`) → brief revisions d5c4cb37 → review 8e4fd3bd (local hashes; rebasing before the push may change them). The raw agent session record stays on my machine (it holds my Chinese instructions and personal details). Next: the tutorial (written by me), the tryout, DEBUGGING, REPORT, TEST-REPORT, the film.

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-12-14 | First A9 upload: CHANGE-BRIEF (before the first prompt that asks an AI to write code) and this FRICTIONAL. |
| 2026-12-16 | A9 start point (English game project, starter / solution, run-test.sh, logs) and Step 1: the agent's CLAUDE.md unedited, the brief revisions, my review, and this FRICTIONAL. |
| 2026-12-16 | FRICTIONAL correction: the brief does say "No navigation"; my Step 1 review was wrong about it. |
