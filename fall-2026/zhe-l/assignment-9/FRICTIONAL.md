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

### 2026-12-14 — The drone: lights, model, patrol, sight, hearing

- **Date and what I was working on:** 2026-12-14 (this entry and the next three are retrospective, written on 2026-12-16 from the session records of those days). After the brief was committed I started on the drone. Claude wrote the code; what I asked for was "you write it and explain it to me": after each step it explained the change, and I answered its questions about design details. The order was the test map's lights → the model → patrol → sight → the state machine → hearing.
- **I tried / expected:** I already had the drone model (the Blender file `drone_patrol_rotors_v04.blend`) and handed it to Claude to put into the game, then add the behaviour step by step.
- **What happened:**
  - Lights: the test map got 36 ceiling lights and a wall switch (the Assignment 6 `CeilingLights` and `LightSwitch`); the greybox preview directional light is under the switch too. One press turns all 37 off.
  - Model: Claude first used a grey box as a placeholder and had not exported my model. After I asked, it wrote a script that runs Blender in the background, exports only the drone's collection and never changes the .blend, giving `patrol_drone.glb`. The nose points a different way in Blender than Godot's "forward", so the model is turned 180 degrees in the scene; the collision box was reset to the model's size, 0.981 × 0.21 × 0.87 m. The rotor spin and the red-dot blink are drivers in Blender, which the export does not carry; they are not done yet.
  - Patrol: I decided the drone turns first and then flies, and stops 3 seconds at each point, swaying left and right as if watching. Claude placed the patrol points first, for me to drag later.
  - Sight: 9 ray points on the player's body, the arm points at the elbows and the leg points at the knees (my choice). Claude asked how points outside the camera frame should count. I did not understand the question, so I gave my idea as an example: seeing the whole body, the drone recognises you at 50 m; with only the upper body showing it has to be closer; with only the head, 10 m; someone right in front of it is certainly seen. The rule became "a point counts as exposed only when it is inside the frame and not blocked", with one exposure ratio for the suspicion zone and one for the discovery zone.
  - State machine and hearing: while writing them Claude found several things the brief had not settled (whether being blocked counts as arriving, whether the drone chases after discovery, which state it uses to go and look after losing the player, when the first footstep counts), and asked me about each.
- **What I did:** Answered the design questions above (how patrol turns, how long it stops, where the ray points go, how exposure counts), and confirmed the rules Claude added while writing the state machine and hearing.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) wrote the light layout, the export script, the drone scene and brain, the ray points on the player and the footstep noise event. After each step it ran a headless check, for example how many frames each leg of one patrol loop takes, and whether a jump 7 m behind the drone puts it into Suspicious in the same frame. It recorded the added rules in the brief's revisions and in my game map.
- **What I understand now / still do not understand:**
- **Evidence and next step:** the brief revision "2026-12-14 — details settled while writing the code" (the R1, R4, R5 / R8, R6, R7 / R10 additions); `DRONE-PATROL-GLB-01` in `SOURCES.md`; `tools/blender/export_drone_patrol.py` (in my working folder, not in this repo). Next: firing.

---

### 2026-12-14 — The drone: firing, the icons above it, range outlines, the F3 debug view

- **Date and what I was working on:** 2026-12-14 (retrospective, written on 2026-12-16). The drone's firing once it has discovered the player, and what a person sees: the ? / ! above it, the range outlines, and the F3 debug view the assignment asks for.
- **I tried / expected:** I did not want every round to hit, or the player would die far too fast. My idea: draw a line from the muzzle to the body part it aims at, make a cone with that line as its height and a base radius that is a fixed share of the distance, so the circle grows with distance, and let the round land at random on that circle.
- **What happened:**
  - Claude pointed out that section 1 of the brief says "no random numbers", while choosing the body part and the point on the circle both need randomness. I decided on a seeded random number generator, and the brief now says "the state machine uses no random numbers; only where a round lands does, with a fixed seed".
  - Claude first read "movement adds error" as the player moving. I meant the shooter moving: the drone does not move while it fires, but human enemies will later shoot while walking, so the multipliers go in now (walking ×1.5, running ×2), written as one central calculation other enemies can use later.
  - The other numbers were mine too: radius = distance × 5%, spread evenly over the whole circle, the head 10% and the other parts sharing the rest; the gun turns 180 degrees per second and fires only once it is on target; three-round bursts, 0.1 s between rounds and a 1 s pause after each burst.
  - Claude had split firing into 7 small steps, one feature each. I said "do the firing in one go", and the first steps were done together.
  - Icons: I had ChatGPT make the ? and !, from prompts Claude wrote. I asked where these images belong and whether they count as concept art. I first chose a new folder; at the same time a UI folder under the art direction was created and the two icons were moved into it, and I settled on that one.
  - Range outlines: the noise circle fades within 0.5 s; the suspicion and discovery zones are wireframe cones from the camera, as long as the full-body distance of the current table cell; three cool colours.
  - F3: a green ray = seen, red = blocked, no ray for points outside the frame; English text only, top left. The two lines "distance to the player" and "the table cell" were Claude's own addition, to make the formula easy to check.
- **What I did:** Gave the cone idea for the error, decided all the numbers and drawing choices above, made the two icons with ChatGPT, and decided where they live.
- **What Claude or another person contributed:** Claude wrote the gun's turning, the bursts, the central spread calculation, the muzzle flash and tracer, the icon display, the range outlines and the F3 debug view, and wrote the icon prompts for ChatGPT. ChatGPT made the icons. Claude checked F3 on screenshots: at 20 m in front, all 9 rays green; half the body behind a column, 3 green and 6 red, suspicion distance 28.9 m.
- **What I understand now / still do not understand:**
- **Evidence and next step:** the R9, R11 and R12 additions in the brief's revisions; the two ? / ! icon rows in `SOURCES.md`; the game's copies are in `godot/assets/ui/` (the source images stay in my working folder). The gunshot was not made yet. Next: headless tests and CPU cost.

---

### 2026-12-14 to 2026-12-15 — Drone tests and CPU cost

- **Date and what I was working on:** the evening of 2026-12-14 to 2026-12-15 (retrospective, written on 2026-12-16). Headless tests from the evidence table in brief section 4.3, and the CPU cost of 10 drones from section 4.4.
- **I tried / expected:** brief 4.3 already says which headless test checks each rule, and 4.4 sets the budget (≤ 0.2 ms per drone per frame, ≤ 2 ms for 10). This step wrote the tests and measured the cost to match.
- **What happened:**
  - `test_drone_brain.gd` has 51 assertions, all passing: the edges of the view angles, the 6 cells of the distance table, the state changing in the same frame the player is seen, cover behind a column, hearing, the 3-second and 10-second timers, the firing rhythm, and identical landing points in two runs with the same seed. It was also run once with the master audio bus muted, with exactly the same result, which shows that sound does not decide game state.
  - Claude added an assertion "the brain runs once per frame", and it failed the first time: when the test starts, the drone's `_ready()` only runs on the first frame, and Godot switches the brain's physics processing back on at that moment, so it ran twice a frame. It now waits one frame before switching it off.
  - A few single calls took more than 0.2 ms (up to 467 µs). Claude said the operating system occasionally interrupting the program causes this, and proposed asserting only on the mean and on the 99th percentile of the per-frame total, logging the maximum without asserting on it. I agreed.
  - The two test files first had comments only on the key lines. I asked for a comment on every line; no code changed, and the rerun gave the same results.
- **What I did:** Confirmed the assertion method ("keep the assertions this way"), and asked for line-by-line comments.
- **What Claude or another person contributed:** Claude wrote `test_drone_brain.gd` and `cost_drone_brains.gd`, found why the brain ran twice a frame, and added the comments.
- **What I understand now / still do not understand:**
- **Evidence and next step:** `godot/tests/test_drone_brain.gd`, `godot/tests/cost_drone_brains.gd` and their logs in `walker-survival-shooting/logs/`; the brief revision "4.4 addition". On 2026-12-16 the measuring method changed again to follow the assignment's "Price it" (an empty-scene baseline first, three fresh processes), see the brief revision "2026-12-16 — measuring the cost the way the assignment asks". Next: the starter and the solution.

---

### 2026-12-15 — The exercise projects and a playable test map

- **Date and what I was working on:** 2026-12-15 (retrospective, written on 2026-12-16). The two exercise projects the assignment asks for, `teach/starter` and `teach/solution`, the three checks, and then making the test map playable for me.
- **I tried / expected:** I wanted a map where the player spawns in the tunnel, the drone patrols, and once it discovers the player it opens fire, so I could try it myself. I also thought the exercise projects already used this new map.
- **What happened:**
  - Exercise projects: I decided they go in `teach/`, as complete copies of the game project with nothing removed; E1 blanks out everything after arriving at the suspicious position, and E2 blanks out the condition for "discovered". All three checks pass on the solution (7, 10, 6 PASS) and fail on the starter on assertions, not script errors. Claude added cases the brief did not list (in E1, a second noise during the look-around restarts the 3 seconds; in E2, three cases that must stay Suspicious) and chose 40 m as the E3 answer; I confirmed them.
  - I asked when "rushing in and firing" would be playable. Claude pointed out the brief says the drone holds its position when it discovers the player. I kept it that way.
  - The "player" in the test map was a scale statue with its scripts, collision and animation switched off, which is why the camera looked right before but nothing moved. With a plain `player.tscn` instance in its place the map is playable. I moved the player's and the drone's spawn positions where I wanted them.
  - Patrol points: on 12-14 Claude had put them in the z < 5 half. I had widened one column long before to wall off that half of the station, which is not used. Claude had not read the test map's own description and took "no columns" to mean "empty and usable". After I pointed it out I dragged 4 patrol points myself.
  - The brain's two links (the patrol route and the ceiling lights) disappeared every time I saved: `Brain` is a node inside the drone's scene, and the editor saves changes to an instance's inner nodes only with "Editable Children" on. I switched it on and linked them again.
  - Pathfinding: I asked how the drone knows whether something is in the way when it goes to a suspicious position, and whether it should go around. It does not find a path: it flies straight, and when something is within 1 m ahead it stops and treats that as arriving (as the brief says). Claude explained waypoint graphs, navigation meshes, grids and A*, and I asked whether the route graph in Barotrauma's ship editor is the same idea. I decided not to add detours for now.
  - Height: the drone flies at a fixed world height of y = 2, so it does not fall into the track bed. In a test a 1.8 m block was flown over, but a 1.95 m one got it stuck: the bottom of its collision box is at 1.87 m, and the blocking ray is cast only from the body's centre. Claude suggested fixing it with `test_move()`; I said not now. The narrowest gap, between a column and the wall, is 1.5 m; in a test the drone passed, so the collision box stays as it is.
  - The exercise projects still had the old test map, copied that morning; I had the new map copied in.
  - I read the README's "E3 cannot pass until E2 is done" as saying our own work was unfinished. It meant learners must work E1 → E2 → E3 in order, and the sentence was rewritten.
- **What I did:** Decided where the exercise projects go, what they contain and what is blanked out; kept the drone in place on discovery; moved the player and the drone, dragged 4 patrol points; switched on "Editable Children" and relinked the brain; decided not to add detours and not to fix the 1.95 m case yet; asked for the new map in the exercise projects.
- **What Claude or another person contributed:** Claude copied and edited the two exercise projects, wrote the three checks and the README, replaced the scale statue with a playable player, found why the links were lost and confirmed it by re-saving the scene headless, and tested obstacle heights and the narrowest gap. The misplaced patrol points were Claude's mistake, which I pointed out.
- **What I understand now / still do not understand:**
- **Evidence and next step:** `walker-survival-shooting/teach/starter/`, `walker-survival-shooting/teach/solution/`, `walker-survival-shooting/teach/README.md`; the two "Section 5 addition" entries and "R10 (3) confirmed again" in the brief's revisions; the known issue (stuck under 1.87–2.0 m obstacles) is in my game map (Chinese notes, not uploaded). Next: the gunshot.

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
- **Evidence and next step:** the commits start point 4c23c9e8 → agent draft eb8b41a7 (`walker-survival-shooting/CLAUDE.md`, `prompt-1.txt`, `session-1-excerpt.md`) → brief revisions d5c4cb37 → review 8e4fd3bd (no rebase was needed at the push, so these hashes are final). The raw agent session record stays on my machine (it holds my Chinese instructions and personal details). Next: the tutorial (written by me), the tryout, DEBUGGING, REPORT, TEST-REPORT, the film.

### 2026-12-16 — Tutorial, tryout, reports and the explainer film

- **Date and what I was working on:** 2026-12-16. Finishing the teaching part: the final tutorial and the tryout record, DEBUGGING, the licence for teach/, TEST-REPORT, REPORT and the top-level README, then the explainer film and the tag.
- **I tried / expected:** I had written the tutorial draft, the tryout record and the final tutorial in my working folder. I expected Claude to put the remaining documents together from the existing records, and the film to be made in a separate session with the Brutalist godot-waikthrough workflow, with me only reviewing the result.
- **What happened:**
  - Claude first said TUTORIAL-TRIAL did not count as a tryout by a real person, because the record has none of that person's own words. I said it was a real person: a Markdown file cannot hold speech, so relying on my write-up is normal, and handing a friend's name to the class may not be appropriate either. The reports now say "a real person (anonymous)" and keep two things apart: five errors were planted on purpose (they only show the checks catch them), and one lights-on / lights-off observation was really seen.
  - While putting TEST-REPORT together, Claude found that the tutorial had no "challenge beyond the exercises", which the assignment asks for. I wrote that section myself (with the lights off, running gives 25 m for both distances, so why is there still a question mark?) as section 6; the old sources section became section 7.
  - While the film session was recording gameplay, the Godot window looked frozen. Movie Maker records offline: it renders each frame and writes a 4K PNG before going to the next, about 2–3 frames a second, and the frame number kept going up.
  - Two more problems from the film session's records: the first headless import of the isolated copy crashed (exit code 139) and the second import was fine; Movie Maker first wrote only 2048 × 1152, and gave native 4K only after an `override.cfg` (base 3840 × 2160) was added to the copy. The game itself was not changed.
- **What I did:** chose MIT for teach/ (except the player model and third-party assets); wrote the challenge section; played it myself with F3 toggled and with the lights on and off several times, and found no problems; pasted the film prompt into a separate session; uploaded the film to YouTube (https://youtu.be/RZ9CFrza6XE).
- **What Claude or another person contributed:** the main Claude Code session (Claude Opus 5.5) put together DEBUGGING (12 failures that really happened), LICENSE, TEST-REPORT, REPORT and README from the records, translated and uploaded them, wrote the film prompt, and checked the challenge's answers against the code and the distance table. A separate Claude Code session (Claude Opus 5.5) made the film with the Brutalist godot-waikthrough workflow: three takes recorded with scripted input from an isolated copy of `4c23c9e8` (lights on, lights off, footstep), narrated by Liam (Kokoro `am_onyx`), labelled "SCRIPTED INPUT · 4c23c9e8" in the film.
- **What I understand now / still do not understand:**
- **Evidence and next step:** course-repo commits dc449fc0 (tutorial, DEBUGGING, LICENSE) and 9b932c78 (TEST-REPORT, REPORT, README, the challenge section). Film `claude-liam-walker-survival-shooting-a9-drone-fsm.mp4`, 3840 × 2160, 30 fps, 10 min 24 s, SHA-256 `f95a5b86…aa046906`; the film session's checks report: every gate passes, fact check 64 rows with 0 uncovered, loudness −24.51 LUFS. Next: tag `zhe-l-a9`, fresh-clone check, walk through the tutorial in the fresh clone, SUBMISSION.md and the ZIP.

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-12-14 | First A9 upload: CHANGE-BRIEF (before the first prompt that asks an AI to write code) and this FRICTIONAL. |
| 2026-12-16 | A9 start point (English game project, starter / solution, run-test.sh, logs) and Step 1: the agent's CLAUDE.md unedited, the brief revisions, my review, and this FRICTIONAL. |
| 2026-12-16 | FRICTIONAL correction: the brief does say "No navigation"; my Step 1 review was wrong about it. |
| 2026-12-16 | Four retrospective entries for 12-14 to 12-15 (the drone; firing and what is drawn; tests and CPU; the exercise projects and the playable test map), and SOURCES.md for Assignment 9. |
| 2026-12-16 | teach/: TUTORIAL.md (final), TUTORIAL-DRAFT.md (first draft), TUTORIAL-TRIAL.md (the verification record that drove the revision), DEBUGGING.md (12 failures that really happened), and an MIT LICENSE (the player model and third-party assets as exceptions), all translated from my Chinese originals. |
| 2026-12-16 | TEST-REPORT, teach/REPORT and the top-level README, translated from my Chinese originals; TUTORIAL.md gets section 6, "Challenge beyond the exercises" (the old section 6 becomes section 7); the exercise README links the tutorial. |
| 2026-12-16 | README film section (link, file name, SHA-256, revision shown) and the film entry in this FRICTIONAL; then the tag `zhe-l-a9`. |
