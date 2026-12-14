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

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-12-14 | First A9 upload: CHANGE-BRIEF (before the first prompt that asks an AI to write code) and this FRICTIONAL. |
