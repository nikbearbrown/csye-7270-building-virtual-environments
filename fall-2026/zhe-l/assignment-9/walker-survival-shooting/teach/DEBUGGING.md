# Debugging guide: the patrol drone's AI

> Every entry below is a problem that really happened while I built this drone (the source is the last line of each entry); none is made up. Claude organised the entries from my FRICTIONAL log, the session records and the code, and I checked them. Translated into English from my Chinese original.
> Errors planted on purpose to test the checks (using the full angle as the one-sided limit, judging Discovered with the suspicion distance, and so on) are not here; they are in TEST-REPORT.

Each entry follows the same order: **Symptom** (what you see) → **How it showed up** (which check's output, or which observation) → **Cause** → **Fix**.

## Find it by symptom

| What you see | Entry |
|---|---|
| F6 shows the right picture, but the player character cannot move | 1 |
| The drone hovers in place and never patrols | 2 |
| From the start the drone cannot reach its patrol points, or the route goes through a wall | 3 |
| The drone keeps pushing against something and never stops to look around | 4 |
| You switched the lights off and the drone still shows ! | 5 |
| The test map in the exercise projects is not the one in the game | 6 |
| The CPU measurement says a brain ran twice in one frame | 7 |
| After adding a sound, the CPU 99th percentile went over budget | 8 |
| In a check you wrote, an event happens one frame late | 9 |
| A check's failure message points the learner to the wrong place | 10 |
| The drone in the game is a grey box | 11 |
| Line numbers quoted in a document do not match the code | 12 |

## Problems in the scene

### 1. F6 shows the right picture, but the player character cannot move

- **Symptom:** running the test map, the camera seems to look out from behind the player character, but WASD does nothing; the character neither walks nor jumps.
- **How it showed up:** I found it while playing in the editor. The scene file showed that this "player" was `Visual/PlayerScaleReference`, a scale-reference statue: the instance had `process_mode = 4` (disabled), the body script and `PlayerController` were both `script = null`, and collision and the `AnimationTree` were switched off.
- **Cause:** the statue switched off everything that moves, but not the camera. Godot only looks at which `Camera3D` is current, not at whether its node is running, so the picture looked right.
- **Fix:** delete the statue and put a `player.tscn` instance under the root node with nothing overridden. It is in the `players` group, which is how the drone finds it.
- **Source:** FRICTIONAL, "2026-12-15 — The exercise projects and a playable test map".

### 2. The drone hovers in place and never patrols

- **Symptom:** in the editor you link the drone's `Brain` to `Patrol Route` and `Ceiling Lights`, save, open the scene again, and both links are gone; at run time the drone hovers where it is.
- **How it showed up:** the two fields in the Inspector were empty again. Re-saving the same scene headless twice showed it: without the line `[editable path="PatrolDrone"]` in the file the links were lost, with it they stayed.
- **Cause:** `Brain` is a child node **inside** the drone scene. When you change a property of a node inside an instance placed in a level, Godot saves it only if that instance has "Editable Children" switched on. The brain script itself was always there; only the two links that belong to the level were lost, and without a patrol route the brain makes the drone hover.
- **Fix:** right-click `PatrolDrone` in the scene tree → tick "Editable Children", drag `PatrolRoute` and `CeilingLights` into the two fields of `Brain`, and save. The line then appears in the scene file ([`drone_test_layout.tscn` line 3305](../godot/maps/drone_test/drone_test_layout.tscn#L3305)).
- **Source:** FRICTIONAL, "2026-12-15 — The exercise projects and a playable test map".

### 3. From the start the drone cannot reach its patrol points

- **Symptom:** the drone's spawn point and its 4 patrol points are on opposite sides of a wall.
- **How it showed up:** I saw in the editor that the patrol points were not on the drone's side.
- **Cause:** when Claude built the test map on 12-14 it put the patrol points in the z < 5 half. That half is walled off by the widened central column `Column_06` and is not used; the description on the test map's root node says so, but Claude had not read it and took "no columns" to mean "empty and usable". Also, dragging the drone does not move the patrol points: `PatrolRoute` and the drone both hang under the root node, because the route belongs to the level, not to the drone.
- **Fix:** I dragged the 4 patrol points to the z > 5 side. Read a map's own description before placing anything in it. To move the whole route, select `PatrolRoute` and drag it; the 4 points move together.
- **Source:** FRICTIONAL, "2026-12-15 — The exercise projects and a playable test map".

### 4. The drone keeps pushing against something (not fixed yet)

- **Symptom:** when there is something ahead whose top is between about 1.87 and 2.0 m, the drone keeps pushing forward: it never reaches its target and never stops for its 3-second look-around.
- **How it showed up:** a headless experiment: the drone flies forward at y = 2 towards a block, with a different block height each run. 1.8 m and 1.85 m: flown straight over; 1.9 m: flown over, but pushed up about 3 cm; **1.95 m: stuck**; 2.05 m and 2.5 m: seen 1 m ahead, the drone stops and looks around (the designed behaviour).
- **Cause:** the bottom of the body's collision box is at y ≈ 1.87, but the blocking ray is a single ray cast forward from the body's centre at y = 2 ([`patrol_drone_brain.gd` lines 237–243](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L237)). Something whose top lies between those two heights is hit by the body, while the ray passes over it, so the brain thinks the way is clear.
- **Fix:** not changed yet; the current test routes have nothing at that height. The fix would be to ask `CharacterBody3D.test_move()` "would the whole body hit something if it moved 1 m forward?" instead of casting that one ray.
- **Source:** FRICTIONAL, "2026-12-15 — The exercise projects and a playable test map".

### 5. You switched the lights off and the drone still shows !

- **Symptom:** standing at about 9 m with the lights on, you are discovered; you then switch the lights off and predict the drone will go back to ?, but it still shows ! and keeps firing.
- **How it showed up:** looking at F3 while following section 4 of the tutorial: the sight level had already dropped to `SUSPICIOUS` (with the lights off, the discovery distance for standing is only 7.5 m), while the state was still `DISCOVERED`.
- **Cause:** this is the designed behaviour, not a bug. The sight level answers "how much is seen this frame"; the state answers "what the drone is doing". Once Discovered, the drone leaves only after it has **not seen the player at all** for 10 seconds; while it still sees the suspicion level, it stays Discovered.
- **Fix:** the tutorial changed: every comparison round starts from Patrol (hide until it loses you, looks and goes back to patrolling, or press F6 again), and only one condition changes at a time.
- **Source:** `TUTORIAL-TRIAL.md`, the row "the state before and after switching the lights".

### 6. The test map in the exercise projects is not the one in the game

- **Symptom:** opening the test map in an exercise project, there is no playable player character, the patrol points are in the unused half, and the brain's links are lost after one save.
- **How it showed up:** comparing the three copies of `drone_test_layout.tscn` (game, solution, starter) item by item: only the game's copy had `Player` and `[editable path="PatrolDrone"]`, and `Point_1` and the drone were in different places.
- **Cause:** the exercise projects are copies, not links. After the copy was made, the changes in entries 1–3 happened only in the game project.
- **Fix:** copy the new test map into both exercise projects and rerun the three checks in both. When the game's test map changes later, remember to copy it again.
- **Source:** FRICTIONAL, "2026-12-15 — The exercise projects and a playable test map".

## Problems in tests and checks

### 7. The CPU measurement says a brain ran twice in one frame

- **Symptom:** the CPU measurement calls every brain from a timer and switches the brain's own physics processing off, yet the drones still run twice a frame.
- **How it showed up:** the assertion "the brain runs only once per frame" failed on its very first run (the assertion is now at [`cost_drone_brains.gd` line 194](../godot/tests/cost_drone_brains.gd#L194)).
- **Cause:** when the test starts, the root node is not in the scene tree yet, so a brain's `_ready()` only runs on the first frame; at that moment Godot switches the brain's physics processing back on, undoing what we had switched off.
- **Fix:** wait one physics frame so that every brain's `_ready()` has run, then switch physics processing off ([`cost_drone_brains.gd` lines 109–114](../godot/tests/cost_drone_brains.gd#L109)).
- **Source:** FRICTIONAL, "2026-12-14 to 2026-12-15 — Drone tests and CPU cost".

### 8. After adding the gunshot, the CPU 99th percentile went over budget

- **Symptom:** the drone plays a gunshot for every round. Once that was connected, the 99th percentile of the 10 drones' per-frame total in `cost_drone_brains` rose to about 2.4 ms, over the 2 ms budget.
- **How it showed up:** the budget assertion in the CPU measurement failed.
- **Cause:** firing happens inside the brain's frame, and the gunshot started playing in the same step as the shot, so the cost of starting playback was counted in the brain's frame.
- **Fix:** do not start the sound at the moment of firing; use `_play_gunshot.call_deferred()` so that Godot plays it after this physics step ([`drone_gun_visual.gd` line 61](../godot/characters/mechanical/patrol_drone/drone_gun_visual.gd#L61)). After the change it is about 0.6 ms again; `test_drone_brain` 51 PASS, `test_layer_boundaries` 29 PASS. Sound is only presentation and decides no state, so delaying it a little changes nothing that happens in the game.
- **Source:** FRICTIONAL, "2026-12-16 — The drone's gunshot".

### 9. In a check you wrote, an event happens one frame late

- **Symptom:** case 2 of the E1 check must make a second noise 100 frames after arriving; on the first run that noise landed on frame 101.
- **How it showed up:** the check printed frame 101.
- **Cause:** a mistake in the check script itself: `_wait()` waits one extra frame so that the last frame is recorded too.
- **Fix:** instead of `_wait()`, wait 99 frames one at a time and let `_make_noise()` wait for frame 100 ([`check_e1_suspicious_to_patrol.gd` lines 86–89](solution/tests/check_e1_suspicious_to_patrol.gd#L86)). Checks can be wrong too: read the frame numbers in the output, not the ones you assume.
- **Source:** the session record of writing the checks (2026-12-15); the comments in `check_e1_suspicious_to_patrol.gd`.

### 10. A check's failure message points the learner to the wrong place

- **Symptom:** the distance table had already been changed to 40 m (far enough), yet the E3 failure said "40 m is not large enough".
- **How it showed up:** one case tried while writing the E3 check: E2 not finished yet, only the discovery distance in the running cell changed to 40 m; the check failed and the message still said the distance was too small.
- **Cause:** E3 checks whether a running player at 36 m is discovered, and the condition for "discovered" is what E2 asks the learner to write. Until E2 is done, no table value lets the drone discover anyone; the problem is not the distance.
- **Fix:** the failure message now covers two cases: when the distance really is too small it says so; when the distance is large enough but the player is still not recognised, it says the problem is the "discovered" condition and to finish E2 first ([`check_e3_run_distance.gd` lines 94–96](solution/tests/check_e3_run_distance.gd#L94)). The README and the tutorial also say to work E1 → E2 → E3 in order.
- **Source:** the session record of writing the checks (2026-12-15).

## Problems when an AI agent does the work

### 11. The drone in the game is a grey box

- **Symptom:** I already had the drone model as a Blender file, but opening the drone scene showed a flat grey box with a small red cube.
- **How it showed up:** I saw it when I opened the scene in the editor.
- **Cause:** Claude used a grey box as a placeholder and had scheduled the model swap as the last step, instead of exporting my model first.
- **Fix:** export only the drone's collection with a background Blender script to `patrol_drone.glb` and put it under `Visual`; the model's nose points differently from Godot's forward, so it is turned 180 degrees; the collision box is reset to the model's size, 0.981 × 0.21 × 0.87 m. Because the look is under `Visual`, apart from the logic, not one line of the brain or body code changed.
- **Source:** FRICTIONAL, "2026-12-14 — The drone: lights, model, patrol, sight, hearing".

### 12. Line numbers quoted in a document do not match the code

- **Symptom:** in the CLAUDE.md the agent wrote, the line numbers for `drone_sight_data.gd` did not match the file.
- **How it showed up:** during my review, checking every line number against its file.
- **Cause:** the agent read several files with one `cat -n`, which numbers lines continuously from one file into the next instead of starting each file at 1.
- **Fix:** corrected to the file's real lines 15 / 17, 19–25 and 33. Open the file and check every file and line number an agent gives you.
- **Source:** FRICTIONAL, "2026-12-16 — Step 1: the English start point and the agent's CLAUDE.md".
