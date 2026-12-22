# FRICTIONAL — Final Project: From Brief to Export (Assignment 10)

My Assignment 9 log is in `../assignment-9/FRICTIONAL.md`.

## Entries

### 2026-12-20 — Reading the assignment, settling the resource loop, writing CHANGE-BRIEF, first upload

- **Date and what I was working on:** 2026-12-20. Reading the Assignment 10 brief, working out what is still missing before submission, then deciding what this assignment builds and writing CHANGE-BRIEF (which has to be committed before the first prompt that asks an agent to write code).
- **I tried / expected:**
  - I expected to start straight on saving. Claude listed the gaps: the Assignment 9 drone still lives only in its test map, not in a real game scene; there is no save, start menu, export preset, GDD.md, audit, HANDOFF or PERFORMANCE, and no films.
  - I asked why the drone has to be in the real game. Claude quoted the assignment: this time the Assignment 9 technique has to work in real play, plus an audit of our own.
  - I decided to save the tablet's files first, and then proposed a resource loop: the base is the subway map; you deploy through a tunnel mouth to a second subway map with materials and the drone; you unlock the door of the other tunnel with Locke to extract back to the base; the backpack and boxes are saved; and B builds computer desks and boxes from materials such as iron sheet.
- **What happened:**
  - Claude first listed all four tunnel mouths at both ends of the map, but we only use the half with the columns, where there are only two usable arches (`SouthLeft` and `SouthRight`, side by side at the track end). I asked it to take screenshots so I could check we meant the same thing.
  - Decided: the raid map is entered at `SouthRight` and left through `SouthLeft`; the base always spawns the player at `SouthRight` and deploys from `SouthLeft`; walking into `SouthLeft` shows the same kind of interaction prompt as today, "F: Deploy", and F opens a map-selection screen (not on the tablet); the raid map is the Assignment 9 `drone_test_layout.tscn` as it is; building has no workbench for now.
  - Bullets do no damage this time, because I have not designed the medical system at all, so there is no death. The film's "failure and recovery" will be a Locke unlock that fails and is done again.
  - Saving: the red-pen layer goes into the JSON as Base64 (so "write a temp file, then rename" works); the tablet's files, the backpack, the boxes and the furniture each get their own file; saves happen only on leaving the base, on extracting back to it, every 10 minutes in the base and when the window is closed in the base, never inside the raid map; problems are shown on the game screen.
  - The audit checks whether the drone can still see the player while the lock panel is open. Export comes last; the templates are installed now.
  - The Assignment 8 pitch list: the faction testimony and the task are postponed, because there is no story yet and the player has no weapons or similar systems, so the resource loop comes first to prove the core gameplay; walking with the tablet raised is only partly there, with no walk animation yet. I asked why the tablet sounds I made in Assignment 2 were not in the game: they were only ever in `design/`, never converted to OGG or wired in. The walk animation and the tablet sounds are scheduled after the loop, before the films.
- **What I did:** Made every decision above, and confirmed each open point in the brief through multiple-choice questions.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) read the assignment, my GDD, my item spreadsheet and my design notes, checked the code, the save folder on this machine and the export templates, took the screenshots of the arches, drafted the brief's structure and the save rules (read order, error table, tests, predictions), wrote my decisions into the brief and my design notes, and translated the brief into English. Listing all four tunnel mouths was its mistake; I pointed it out.
- **What I understand now / still do not understand:** Write it down clearly before starting: put the rules in the brief first, then have the AI write code, and there is less rework later.
- **Evidence and next step:** `walker-survival-shooting/CHANGE-BRIEF.md` (this upload). Next: run the existing tests once to record the baseline, then move the backpack and box data into the backend.

### 2026-12-20 (afternoon to evening) — Baseline, resource loop, saving, start screen

> Compiled by Claude from this session's records (written on 2026-12-21), for me to review and confirm.

- **Date and what I was working on:** 2026-12-20. First run the whole test suite to record the baseline, then build the resource loop, saving, building and the start screen in one go (I said "just finish the whole code part in one go").
- **I tried / expected:**
  - I asked Claude to write the code and explain it step by step. Along the way I decided: extraction = walk in behind the door and stay 10 seconds to extract automatically; building materials are taken from what the player carries and from all boxes in the base; furniture can be dismantled and gives back all its materials; recipe amounts are placeholders for now, and I will fill in the spreadsheet later.
  - I also added a start screen: the player character sits on the platform edge with the legs hanging down; after "Start" the camera turns behind the character in about 1 second and the character stands up. Claude makes the sit-down and stand-up animations in Blender.
- **What happened:**
  - The whole suite was run twice and not a single number of the old tests changed; the resource-loop test went from 92 checks to 101 after the start screen was added, and the save test has 83.
  - In the first version of the start screen the camera moved in a straight line, and the screenshot showed it passing through the character's body; it was changed to circle around the character. At first the character was on the left of the frame and too far away, so the camera position was adjusted.
  - The extraction countdown reported a "string format error"; the cause was that the translation table had not been re-imported; re-importing fixed it.
- **What I did:** Made each design decision above; looked at the screenshots. I also actually played the game, and I looked at the start screen Claude made for a long time, and watched over and over how it moves from the start screen into the view where the player can play normally. Otherwise I would never have noticed how strange the sitting pose on the start screen and the animation from the start screen into the play view were, and I would not have made those changes, right?
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) wrote the code and tests, made the sit-down and stand-up animations in Blender (headless script + Workbench render checks), re-exported the whole player glb and compared the old clips byte by byte, and took screenshots of the game.
- **What I understand now / still do not understand:** What I checked and understood is written above under "What I did": I have to go into the game myself and look again and again before I notice that the sitting pose and the stand-up transition are strange.
- **Evidence and next step:** `after-loop/`, `after-title/` (logs of the two full-suite runs); brief revision of 2026-12-20, items 1–8. Next: play it through myself once.

### 2026-12-21 — Cannot extract, audit, walk animation, tablet sounds

> Compiled by Claude from this session's records (written on 2026-12-21), for me to review and confirm.

- **Date and what I was working on:** 2026-12-21. I played through once and found I could not extract; then I had Claude do three things: the audit, the walk animation and the tablet sounds; the run animation was handed to Codex.
- **I tried / expected:**
  - Extraction: all tests passed, but when I played I could not extract. I asked for the extraction point to be marked and the countdown put at the bottom of the screen.
  - Walking: Claude found that the walk speed of 3.5 m/s did not match my "one step every 0.5 s" (each step would have to be 1.75 m). I chose to lower it to about 1.5 m/s with an alert walk. For the run animation I first wanted the prompt to give Codex.
- **What happened:**
  - Claude used a script to make the player really walk into the extraction area; the countdown and the extraction worked, so the problem was that you could not see where the extraction point was, and the countdown was not centred. A green marker on the floor and the text "Extraction point" were added.
  - Audit, 14 checks: while looking at the lock panel the drone still sees the player, as the brief predicted.
  - Walking: at first the test reported that the foot swung only 0.474 m; the cause was that the test measured only half a cycle (the game runs at 60 frames per second, and 30 frames are only half a second), not the animation; measured over a whole cycle it is 0.74 m, which matches Blender's 0.73 m.
  - The full suite found two problems: the player reference in the base used in the editor to compare sizes has no body script, and the tablet sound node raised an error when connecting to its signal (fixed); check 5 of the Assignment 6 landing dust test failed because walking is slower: the second landing was only 0.225 m from the first (it needs more than 0.3 m), so the number of frames D is held in the test was raised in proportion to the speed from 9 to 21; the assertion did not change, and the reason is written in the brief.
- **What I did:** Played through once and found the extraction problem; decided the walk speed and the walking style; decided to hand the run to Codex. The biggest problem was that the player has no idea at all whether they have reached the extraction point, and no idea whether that place lets them extract. Besides that there was sound, remember? Didn't I also bring up the sound problem? Because I found that when I swung the tablet around, it never made any sound at all. And there was also the problem with the Locke unlock system. With the Locke unlock software, I found that it would be best to show every cycle. That way, say in my first cycle the first value I get is the number nine; then I go straight to the first value of the second cycle and look at it too. If that is also nine, it proves what I observed is right, right? For players this also makes it easy to check. Of course, if you don't need to check, you can just look at that one, but it is hard for players to know whether they are right or wrong. Even though we chose difficulty C, in some ways difficulty C still makes it very hard for players to tell whether what they chose is right or wrong.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) investigated the extraction problem, wrote the audit, made the walk animation in Blender and re-exported the whole model (the original 7 clips byte-for-byte unchanged), changed the animation tree, converted the three tablet sounds to OGG and wired them into the game, wrote three new tests, and ran the full suite twice.
- **What I understand now / still do not understand:** The first point is to finish the brief before starting work, which means having a plan written first. That plan keeps my next steps from drifting. I know very clearly, and the AI also knows very clearly, what we should do next; in particular you can have the AI make a plan list, and then it knows how to write the code. Having a plan is extremely important, and it also helps us fix the scope, so we don't waste time on lots of unimportant things. The other point is that playtesting as a player is also very important. It really is very important. Many gameplay inconveniences and actual bugs, and some problems with visual guidance, cannot be found at all unless you play. Because the AI only looks at the code. The AI only looks at the code, so if you as the player don't look, lots of problems you never expected will appear. I actually ran into quite a few. For example, the extraction point could not be used to extract at all. So I added some more eye-catching markers to the extraction point. And while building my unlock puzzle system, I found that the first version the AI made only showed one of the cycles. But in fact showing two cycles helps the player much better to check whether the division they made is correct. The AI did not make a design where every division can be observed; it did not do that, and I was the one who found it. Also, things like visuals and sound effects can almost only be checked by a human. For example, the AI has no awareness at all of what its animation actually looks like, and only after a human corrects it does it find that its animation has big problems. Because to save tokens it sometimes does not check its work by taking pictures. It tends to check the code directly. If the code runs, it does not care much more about it.
- **Evidence and next step:** `after-walk-sound/`; `tests/test_drone_audit.gd`, `test_walk_animation.gd`, `test_tablet_sounds.gd`; brief revision of 2026-12-21. Next: documents, export, films.

---

## Five Supervisory Capacities

> The assignment asks, for each one, for a specific moment in this game from Assignment 2 until now, labelled with a tag or commit, in more detail than in the film. The five below are written by me (2026-12-21).

### PA — Plausibility Auditing (something that looked fine and only turned out wrong when played)
On 2026-12-21, after the first version of the run animation was wired into the game, the walk animation tests all passed (knee angles, speed and gait weights were all right). When I watched it in the game myself, I found four problems the tests could not catch: from the side, the legs bend backwards in frames 6–8 and 15–17; the legs keep swinging after jumping into the air; the hand and leg on the same side move together (the left arm swings forward together with the left leg); and while walking with the tablet, the free hand still swings. When I played the whole thing through, I could clearly feel that this movement was completely wrong, very unlike a human; the changes were mainly to bring it closer to how a human body moves. It is not that it looked like a robot; the movement was not like a living creature at all. In short, the movement was simply wrong. I had GPT generate it directly, but after it was generated I could see that it was completely wrong, so I kept asking it to fix it, and I don't know why GPT produced a walk where the same-side arm and leg move together. In the end I had no other choice and used Astra 6.3. What it generated really was better, far better than Astra 6.2.

### PF — Problem Formulation (defining the task before the agent saw it)
On 2026-12-20, before any save code was written, I first set the save rules in CHANGE-BRIEF: where the save goes, read the version number first, a broken file is renamed to .corrupt and the defaults are used, a version newer than the game is not read, write a temp file first and then rename. This brief was uploaded first (course repo d8e86e95), and only then did I have Claude write code. This save system is mainly there to keep a sense of danger: the player cannot reload a save after dying, or do anything like that. Only in safe parts like the base. My game has very clearly separated safe areas and danger areas. The safe area includes the player's base. There, a save every ten minutes keeps your progress. But when the player goes into a danger area, my choice is to give the player no saves at all. On one hand, I think this saves a great deal of resources. After all, real-time saving is very, very hard to do. With saves at fixed moments, first of all the resources used drop a lot. And what has to be saved becomes very clear: you don't need to save every map, you only need to save your base and some data on the player. There is no need to save all sorts of odd things, such as where enemies stand in a raid, what has been spawned, and things that are randomly generated each time a map is opened, like door passwords. None of these are saved. Our save simply doesn't touch them. This saves a great deal of resources and effort. It also puts no load at all on the player's computer.

### TO — Tool Orchestration (the order of the tasks, and what context each run gets)
I think that even without AI, planning and keeping records are a very important part of game development. When you are coming up with a game, your thinking spreads out in every direction. If there is only one big goal, it is easy to keep thinking of new designs and even forget details already worked out, so that the scope of the project keeps growing.
With AI this problem becomes even more obvious. Because a lot of the work is done by the AI, as the developer I can easily forget what I have actually done. If I ask the AI to do too many tasks at once, when something goes wrong it is hard for me to tell which change caused it.
So in Assignment 10 I first recorded the results of the existing tests, then completed the resource loop, the save system, the building system and the start screen, and finally exported the game. Each stage has a clear goal, which also makes it easier for me to check whether a new feature has affected what was already finished.
In choosing tools, I split the work mainly from my own experience with Claude and Codex. Claude is better suited to programming, while in my project Codex handles some of the code, the models, the animations and work that has to be done together with other tools. Depending on the task, I give them the existing design documents, the project code, the assets and a prompt for the current task.
While making the character animations, Claude once overwrote the `xz_anim5.blend` file Codex had saved. Although the file was finally restored from a backup, this made me pay more attention to two things when using several AIs:

* Record the development process, so that when another AI takes over a task it can clearly see how far the project has got and what changes were made before.
* Set working rules: use clear prompts to limit the AI's scope of work, so it does not freely change other systems just to finish the current task.

AI tends to choose what it thinks is the simplest and most direct solution, but that solution does not necessarily fit the design of my whole project. So I think that when developing a game with AI, the developer still needs to keep track of the overall progress of the project and manage the AI's work through plans, records and rules.
Evidence · Assignment 10, commit `d8e86e95`, the Blender animation records of 2026-12-21.

### IJ — Interpretive Judgment (a meaning I gave that no check could have found)
On the night of 2026-12-21: the start screen originally had the player character sitting on the platform edge with the legs hanging down. When the animation was made, I thought it looked very ugly. I tried doing a similar movement myself and found that doing such a movement well is very, very hard. An animation of this movement would probably need motion capture. So instead of struggling to make a convincing animation on the platform edge, I chose to move the player straight to the steps, which are easier to animate. That way, when the player stands up straight from the steps, the movement looks a bit more natural. Another thing: I deliberately changed the physics collision of the track model. The steel rail of the track is actually very low, but at the same time it really does block as a solid, so the player cannot move forward. This is not really a bug, because when a model is in the way of the player's model it really does get stuck. I think this is something no check can detect, and the player can indeed jump to get over the thing that blocks them. But that is obviously unreasonable: nobody has to jump over a rail whenever they meet one. In reality our stride can step straight over it. So I simply deleted the rail's physics collision, and after that the player can walk right over it, which looks more natural.

### EI — Executive Integration (how I pulled the semester's layers toward one game)
From Assignment 2 on, I decided to integrate the whole semester's assignments into one game. During my two years of graduate study I want to finish a fairly complete game project if I can. I think that for future job hunting, a project that has been developed and refined over a long time is more competitive than several separate small assignments. Also, creating new projects again and again adds a lot of repeated work.
This way of developing has a problem, though. The order of development set by the course does not necessarily match each game's own development needs. Different games have different core designs: some focus on art, some on gameplay, and some on technical presentation. My game focuses more on gameplay, so visual techniques such as shaders have a relatively low priority, but to complete the course assignments I also had to adjust my development pace for a while.
While integrating these assignments, I have always kept the tablet system as one of the game's core designs. I really like hardcore and realistic simulation games, so I want the player, apart from shooting and actions that must be done in the physical scene, to handle backpack management, scouting, puzzle solving and similar actions through an in-game tablet.
I want the player to really feel that they are operating a computer and managing their actions through it. This is where I hope my game can become distinctive.
In Assignment 10 I connected the earlier work through the resource loop. The player sets out from the subway base, avoids drones and collects materials in the raid map, unlocks the extraction door with the tablet, and finally returns to the base to build furniture.
I finished the resource loop first and postponed the story, factions and task system because I think a game first has to prove its core gameplay.
As I understand it, a game can be split into two parts:

* The core gameplay decides what the game is and how it differs from other games.
* Incremental content enriches the gameplay and extends the game's life through more equipment, enemies, tasks and story.

The game loop is the most important step in validating the core gameplay. If the player cannot even complete one full game loop, adding more story, equipment and tasks cannot prove whether the game's core gameplay works.
So I want to first validate whether combining the tablet system with extraction shooting gives the game a unique and fun gameplay. Once the whole loop runs properly, I will add the story, factions, tasks and more equipment step by step. I think this is a more sensible order for developing a game.
Evidence · Assignment 2, commit `f0f1f37`; Assignment 8, tag `zhe-l-a8`; Assignment 10, the resource loop and the CHANGE-BRIEF development records.

---

### 2026-12-21 — Source action for the player character's in-place run

- Date and what I was working on: 2026-12-21, the Blender source action for the player character's run.
- I tried: I decided 6 m/s, one step every 0.3 s and an alert running pose.
- I expected: the supporting foot stays planted, and the running pose loops seamlessly from end to start.
- What happened: the channel values at the start and end of the source action match; after compensating for the game speed, the forward-back drift of the toes during support at whole frames is under 0.01 mm.
- What I did: I confirmed the running pose and the rule that with the tablet held in one hand the player can only walk.
- What Claude or another person contributed: Codex made the action in a copy of the Blender file and checked the sole height, the toe movement and the existing action curves.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `run` in `xz_anim5.blend`; next, look at the running pose from the front and side in Workbench.

### 2026-12-21 (night) — Start screen moved to sitting on the steps, rail collision removed, run wired into the game, Windows build exported

- Date and what I was working on: night of 2026-12-21. After looking at the start screen, I had Claude move the player character from sitting on the platform edge to sitting on the steps that lead from the platform down to the track, and stand up straight from there; remove the collision of all rails; wire the run Codex had made into the game; then export and package, and write the documents that could be written.
- I tried: I said the platform-edge sitting pose and the stand-up were "very, very, very ugly" and wanted it on the steps; the rails blocked the way and the player had to jump over them, so all their collision was removed.
- I expected: on launch you see the character sitting on the steps, standing straight up after Start; walking across the rails without being blocked; no foot sliding while running; the exported build the same as in the editor.
- What happened:
  - Claude made `sit_on_step` and `stand_up_from_step` in Blender (both feet still the whole time), saved them in a new file `xz_anim6.blend`, and re-exported the player .glb; the other 6 clips were compared and are unchanged.
  - The first time Claude saved the step actions it used the name `xz_anim5.blend`, overwriting the file of the same name Codex had just saved, which contained `run`; it was recovered from Blender's `.blend1` backup (byte-for-byte the same as Codex's saved copy), and Claude's actions were saved as `xz_anim6.blend` instead. Codex's earlier `.blend1` was lost because of this.
  - The 8 rail collision shapes in the two subway maps were deleted; the old "cannot place on a rail" check in `test_game_loop.gd` became "cannot place on a column".
  - When the start-screen camera turned 180° around the character it drifted away halfway and showed the side of the steps; the cause was the quaternion interpolation taking another path; after interpolating the horizontal angle and the pitch separately it points at the character the whole way. Halfway through the turn part of the character's lower body is still hidden by the platform edge.
  - The run was wired into the gait blend (walk 1.5, run 6 m/s); the first run of `test_walk_animation.gd` ran into the wall at the end of the tunnel; after changing the start point, 14 checks pass.
  - The first exported build reported "TabletDevice/FirstPersonHead not found" on launch: the nodes had been added inside an instanced scene, and the scene file did not record "Editable Children"; the editor and the tests worked, but the export dropped them. After adding it, the node counts of 37 scenes are the same in the project and in the export pack, and the exported build starts with 0 errors.
  - After the export the full suite was run twice; the two runs match and every exit code is 0 (the teach starter fails by design).
- What I did: looked at the new sitting on the steps, standing up and running (`xz_anim13`): it was fine; later I played a whole session of the exported build myself, and it was the same as in the editor.
- What Claude or another person contributed: Claude (Claude Code + Claude Opus 5.5) made the step sitting pose and stand-up, removed the rail collision, changed the start-screen camera, wired in the run, exported, and changed the tests and documents; Codex made the `run` action.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `export-logs/` (export logs, pack file list, scene node counts on both sides, exported-build run log, SHA-256), `after-export/summary.tsv`, `build/walker-survival-shooting-windows.zip`; the "2026-12-21 (night)" revision in CHANGE-BRIEF. Next: I play the exported build myself and look at the new movements.

### 2026-12-21 — The player character's gait distortion and stepping in mid-air

- Date and what I was working on: I checked how the player character's legs, hips and upper body actually look when walking and running.
- I tried / expected: I wanted the supporting foot planted, a normal shape when the leg is pulled in, both arms moving with the steps, and the ground gait switched off after leaving the ground.
- What happened: in the old running pose the knee bulged backwards when the leg was pulled in; when walking, the hips were too low through the whole cycle and the upper body was frozen; jumping forward still kept stepping.
- What I did: I pointed out these things, asked for them all to be fixed in one batch, and asked for front and side frame-by-frame images laid out the same way.
- What Claude or another person contributed: Codex redid the walk and run in `xz_anim7.blend`, then, following the side-view frames 6–8 and 15–17 I pointed out, saved `xz_anim8.blend`, adjusted the foot path of the forward swing and rechecked the knee angles on both sides, changed the Godot bone filter and the grounded check, and did a full export, channel comparison, frame-by-frame images and automated tests.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: see the gait revision records in TEST-REPORT in the same folder and `xz_anim8.md` beside the source file (the main-character Blender files, not uploaded); I decide whether to accept after looking at this round's contact sheets.

### 2026-12-21 — From swinging limbs to a whole-body running pose

- Date and what I was working on: I checked the player character's running pose after the knee fix.
- I tried / expected: I wanted to see the weight bearing, push-off and the coordination of pelvis, shoulders and back of normal running.
- What happened: the knee angles pass the test, but when running it still looks as if the body is frozen and the limbs move on their own.
- What I did: I asked for real human running, how the muscles and body work together, to be used as the reference, and made it clear that the whole person has to take part.
- What Claude or another person contributed: Codex looked up running biomechanics research, revised the pelvis, spine, shoulders and neck, wrists and fingers, checked for reversed rotations on the game's actual skeleton in Godot, and made real-speed loop images from three views.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `xz_anim9.md`, TEST-REPORT and this round's animated loop images; I decide whether to accept after seeing it move.

### 2026-12-21 — Timing of the opposite-arm swing in the run

- Date and what I was working on: I checked the real-speed loop of the whole-body running pose.
- I tried / expected: when the left leg steps forward the right arm swings forward, and the other way round after switching legs.
- What happened: in the old version the opposite hand swung late, so it looked like the same-side arm and leg moving together; the old version failed the new timing check for the left and right steps.
- What I did: I clearly pointed out the same-side feel and which arm should swing forward on each of the two steps.
- What Claude or another person contributed: Codex compared the positions of ankles, knees, wrists and elbows frame by frame, adjusted the running pose, verified it on the game's actual skeleton, and marked left and right for me to see.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `xz_anim10.md`, TEST-REPORT, the 0.6-second loop image with coloured markers; I confirm by looking at the image.

### 2026-12-21 — Shoulders and palms, turning to real-person references

- Date and what I was working on: I checked the shoulder line, the arms' back swing and the palm direction in walking and running.
- I tried / expected: I wanted the shoulders slightly open, a back swing in both arms, and the palms facing slightly forward.
- What happened: the working version passed the pose check, but it still looked strange to me.
- What I did: I asked to stop changing it, to find reference tutorials or ready-made poses, and to record the learning sources.
- What Claude or another person contributed: Codex adjusted the walk and run in `xz_anim11`, then collected real-person videos, tutorials and optional motion capture. The candidate motion capture has not been used.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: candidate sources in `xz_anim11.md`; the visual result is not approved yet.

### 2026-12-21 — Adjusting the player character's walk and run to the chosen references
- Date and what I was working on: 2026-12-21, the arm swing in walking and running.
- I tried / expected: I chose two teaching references and hoped to look again after it was redone.
- What happened: the previous version still looked strange.
- What I did: I named the references and kept the visual review for myself.
- What Claude or another person contributed: Codex reset both arms of the walk and run against a side view of real running and the shoulder demonstration in a tutorial, and re-exported the whole model.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `xz_anim12.md`, real-speed animations and frame-by-frame contact sheets, waiting for me to look at the result.

### 2026-12-21 — Foot placement and weight shift in the player character's walk and run
- Date and what I was working on: 2026-12-21, making the player character's walk and run more like a real person.
- I tried / expected: I had looked at the previous version and wanted the body coordination in walking and running to be more natural.
- What happened: I was still not satisfied with the previous version's movement. The first test of the new version found the pelvis sinking more than 4.5 cm when walking.
- What I did: I asked for the walk and the run to be redone.
- What Claude or another person contributed: Codex rearranged the whole-body movement in `xz_anim13`, checked ground contact against the shoe-sole mesh, fixed the pelvis, re-exported the whole model and retested.
- What I understand now / still do not understand: tests cannot tell whether a movement is right.
- Evidence and next step: `xz_anim13.md`, gait test 31 PASS, three-view previews. I then replied "That's fine now. Put my requests and our chat into the md file, to keep a record", accepting this version; the key parts of the conversation were appended to `xz_anim13.md`.

### 2026-12-21 (morning) — Materials set to 0, parts crate, neither hand swings while holding the tablet, repackaging

> Compiled by Claude from this session's records (written on 2026-12-21), for me to review and confirm.

- **Date and what I was working on:** morning of 2026-12-21. I first described the problems, and packaging waited until I said "package": set all building materials to 0; make a parts crate appear on the spot when furniture is dismantled; no running in the air; no hand swing while holding the tablet. Finally, repackage.
- **I tried / expected:**
  - Dismantling furniture used to put the materials on the player, and whatever did not fit dropped on the floor, which is wrong when the backpack is full. I wanted a special box that takes 2 × 2 cells (1 × 1 m), with 10 × 100 slots inside, from which you can only take things out; it appears whatever is dismantled (even when empty), disappears when it is empty and the tablet is put down or the player walks out of range, and is saved.
  - I thought the hands already did not swing while holding the tablet; Claude checked: only the left hand gripping the tablet was locked, the right hand still swung, and a test even required the right hand to swing. No running in the air was already done.
  - I asked how exactly the backpack and the boxes interact, because sometimes after putting the tablet down I could still see what was in a box. Claude checked: an ordinary box only closes when you walk more than 1.4 m away, the parts crate also closes when the tablet is put down, and building reads every box in the base without opening them. I decided to keep it as it is.
- **What happened:** `test_game_loop` 101 → 125 checks, `test_walk_animation` 14 → 31 checks (Codex added checks too). The two full-suite runs match (`after-pack/`). Re-export: 482 files in the pack, the node counts of 37 scenes match between project and pack, the exported build starts from a path with Chinese characters, and the save is beside the exe.
- **What I did:** Made each decision above; played the editor version first, then after repackaging played the exported build, looked at the parts crate and said "the box is fine now"; approved Codex's `xz_anim13` walk and run; wrote the PA, PF and IJ capacities. What I also checked myself: I checked almost everything once: the drone, the drone's model, the drone's animation, the character's model, the character's animation, and then building all kinds of furniture in the base. Also, the character really can run outside the greybox I designed, because I left a passage on purpose, and the character can run to the second level of the subway and fall off from there into the void. But it is designed that way, OK? Because that place is meant to get a second level, I just haven't built it yet. So that can be left alone for now. Besides that, among the errors I found by checking there was also the extraction point error, and the backpack system, the Locke system, and all kinds of item pickup situations, for example when the backpack is already full. And as I told you before, if I had not done the checking myself, I would never have thought of this: when your backpack is already full and you dismantle furniture, extra parts are left over, right? That is also a problem I found by trying it myself, so I had you make a box to hold these things.
- **What Claude or another person contributed:** Claude Code (Claude Opus 5.5) wrote the code and tests for the parts crate, materials at 0 and neither hand swinging while holding the tablet, worked out the backpack and box rules, ran the full suite twice, deleted the old export, re-exported, checked the pack, test-ran the exported build, and updated the GDD, TEST-REPORT, HANDOFF, PERFORMANCE, CHANGE-BRIEF and `game-map/` (my design notes, Chinese, not in this repo). Codex (GPT-6) took the walk and run to `xz_anim13` in Blender and re-exported the model.
- **What I understand now / still do not understand:** [to fill in]
- **Evidence and next step:** `after-pack/summary.tsv`, `export-logs/` (this export's logs, pack file list, node counts, test-run log, SHA-256), `build/walker-survival-shooting-windows.zip`; the two CHANGE-BRIEF revisions of 2026-12-21 (parts crate, no hand swing while holding the tablet). Next: translation, upload, films, tag.

---

### 2026-12-21 — The two films

> Organized by Claude from this session and the reports of the two film subagents (written 2026-12-21); I check it before it is final.

- **Date and what I was working on:** 2026-12-21, afternoon. After the upload, the two 4K films: Film 1 shows what the game does (godot-waikthrough), Film 2 covers the GDD and the five capacities (godot-gdd), both in walker mode.
- **I tried / expected:** I told Claude to work on its own and finish both in one go, following earlier assignments where unsure. I expected the Assignment 9 method (isolated copy, scripted input, native 4K Movie Maker) to be enough.
- **What happened:**
  - Both are finished and every gate passes. Film 1: 7:23, SHA-256 `58966d3b…6adbf4bb`, five takes (run1–run4 share one save folder; one more in the test room). Film 2: 11:10, SHA-256 `aaa14e6d…c781e181`, all 21 GDD sections.
  - The two subagents recorded at the same time and took window focus from each other, and Godot released the held keys: Film 1's first run1 got stuck and every take was re-recorded with nothing else running; Film 2's first take was discarded too, and its second lost focus 15 times, with the driver pressing the keys again and logging each time.
  - Film 1 caught the drone going Patrol → Suspicious → Discovered → hiding behind a column → back to Patrol; in Film 2's take the drone stayed on Patrol, and the film says so.
  - Problems found: floating item names ("Screw") draw over the raised tablet; a drone going to check can get stuck on a column; the F3 debug text overlaps the tablet window title and the extraction label a little; the README layers table made the Assignment 6 dust sound like part of the game, but it is only in the test room (corrected).
  - Said in the films: the lock code was read by the driver from the screen or the game data, not decoded the way a player would; the memo in Film 1 says 7100, which is not that run's code 9685; nobody has listened to check the narration's pronunciation.
- **What I did:** let Claude finish on its own; uploaded both to YouTube (Film 1 https://youtu.be/goM0IWB_8t8, Film 2 https://youtu.be/6yeZSrRyJvU).
- **What Claude or another person contributed:** the main Claude Code session (Claude Opus 5.5) started two subagents (Claude Opus 5.5); each recorded in an isolated copy of `ea8df69b`, wrote the narration, passed the Brutalist gates and rendered the master. The main session checked both masters' resolution, length and SHA-256 and looked at frames, corrected the README row, and recorded the films in the README, HANDOFF and this FRICTIONAL.
- **What I understand now / still do not understand:** [to fill in]
- **Evidence and next step:** the film records (CAPTURE, FACTCHECK, SHOTLIST, `_qc/`) stay in my local film work folder, not in this repo. Next: tag `zhe-l-a10`, clean-clone check, SUBMISSION.md, ZIP.

## GitHub pushes

| Date | Commit note |
|---|---|
| 2026-12-20 | First A10 upload: CHANGE-BRIEF (before the first prompt that asks an AI to write code) and this FRICTIONAL. |
| 2026-12-21 | Game source as it will be filmed (`ea8df69b`: godot/, scripts/, teach/ from zhe-l-a9, CLAUDE.md, logs, import and export logs), then the A10 documents translated from my Chinese originals (GDD, TEST-REPORT, PERFORMANCE, HANDOFF, README, LICENSE, SOURCES, CHANGE-BRIEF revisions, this FRICTIONAL with the five capacities, local run summaries). |
| 2026-12-21 | The two films: README film section (links, file names, SHA-256, game source `ea8df69b`), the corrected Assignment 6 row in the README layers table, HANDOFF, and this FRICTIONAL film entry. Then tag `zhe-l-a10`. |
| 2026-12-21 | The two films' records (beat sheets, prompts, narration, capture drivers and logs, coverage, fact checks, gate reports) in `walker-survival-shooting/youtube/`, local paths replaced by placeholders, and the README sentence pointing to them. |
