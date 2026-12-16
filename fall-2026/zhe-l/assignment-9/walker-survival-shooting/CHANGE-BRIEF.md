# CHANGE-BRIEF — Assignment 9: Teach One Game-AI Technique

Written 2026-12-13 to 2026-12-14, committed before the first prompt of this assignment. The design decisions are mine; Claude Code (Claude Opus 5.5) organized them, drafted the parts marked "drafted by Claude", and I reviewed every item. My working notes are in Chinese and are not in this repository.

## 1. The technique

- **What it is:** a hand-written **finite state machine brain** that controls a patrol drone. Three states: Patrol → Suspicious (question mark) → Discovered (exclamation mark, fires). "Did it see the player?" is decided in three fixed steps: distance first, then the field-of-view angle, then rays from the lens to 9 points on the player's body. The less of the body is exposed, the shorter the distances, by the square root of the exposed fraction. No model and no random numbers.
- **Why it is worth teaching:** stealth-game enemies look "smart", but most of it is a few rules you can see and compute. Once you can split "seeing" into distance → angle → occlusion, and split "how to react" into states and transition conditions, you can build enemies that are predictable and tunable. Most characters in my game will use this same structure later.
- **Where it does real work in my game:** it is the game's first enemy. In the story it is a small reconnaissance robot assembled by an AI (section 2.1 of my original design document, a Chinese .docx not in this repository). It patrols a subway platform; the player comes in from the tunnel. The game has no enemy yet, so it replaces nothing; it is a new layer.
- **How it fits my code rules:** the drone has its own body (it does not inherit `humanoid.tscn`). Its brain fills an intent every physics frame and hands it to the body, the same body-and-brain split the player uses. "Did it see the player?" lives in one central calculation function, so adding crouching or clothing later changes only that function, not the state machine.
- **Which scene it runs in:** `res://maps/drone_test/drone_test_layout.tscn`, a separate copy of the game's subway map (the subway map itself will become the player's base later). It uses the real player (`player.tscn`) and the real map geometry. The scene exists to show the logic; the same state machine is what the full game will use.

## 2. The learner

- **Who:** a classmate who knows GDScript.
- **Already knows:** writing Godot scripts, using nodes and signals, and that `_physics_process()` is called once per physics frame.
- **Does not know yet:** has never built enemy AI; does not know how to split "seeing" into steps; has never written a raycast (`PhysicsDirectSpaceState3D.intersect_ray()`); has never written a state machine.

## 3. Learning objectives

I wrote these as three paragraphs; here they are split into five, with my wording kept.

| # | After the tutorial, the learner can… | Exercise | How it is checked |
|---|---|---|---|
| O1 | draw the drone's three states (Patrol, Suspicious, Discovered) and write the trigger on every transition arrow, for example "the player enters the suspicion distance", "a footstep is heard within 10 m", or "10 seconds after losing the player" | E1, E2 | partly headless (the check passes only if the conditions are right); "can draw it" only a real learner can show |
| O2 | say in one sentence how "did it see the player?" is decided: distance first, then the view angle, then rays checking whether the points on the player's body are blocked; the less of the body is exposed, the shorter both distances, by the square root of the exposed fraction | E3 | headless checks whether the value the learner changed is right; "can say it" only a real learner can show |
| O3 | in the lights-on and lights-off scenes, predict from where the player stands and what they do (standing, walking or running) which state the drone will enter, then open the debug view to check; when a prediction is wrong, see which step of the decision differs from what they expected | the Show part (no headless check) | real learner only |
| O4 | in `teach/starter`, complete the condition from Suspicious back to Patrol and the condition into Discovered, so that the given headless checks pass | E1, E2 | headless |
| O5 | change one cell of the distance table (for example make the "running" discovery distance larger), first say how the drone's behaviour will change, then confirm it with the check | E3 | whether the change is right is headless; "predicts first" only a real learner can show |

## 4. Implementation specification

### 4.1 Observable rules

Clock: the brain decides once per physics frame (60 Hz). "In the same physics frame" below means the state changes in the frame the condition becomes true.

| # | Rule |
|---|---|
| R1 | **Patrol:** fly through the `Marker3D` points placed in the scene, in order, and start again after the last one; fly in a straight line between points, at a fixed 2 m above the ground. Stop if something blocks the way ahead. The body turns at 90° per second (half a turn takes 2 s). |
| R2 | **Two view zones** (the lens faces where the body faces): suspicion zone 80° horizontal, 60° vertical (±40° / ±30°); discovery zone 48° horizontal, 36° vertical (±24° / ±18°). Directly below the drone is a blind spot, with no close-contact zone: within 0.7 m horizontally the drone cannot see even the player's head, within 3.5 m it cannot see the feet. |
| R3 | **Distance table** (suspicion / discovery, metres): lights on, standing still or walking 50 / 10, running 50 / 32; lights off, standing still or walking 25 / 7.5, running 25 / 25. "Standing still" = no move intent this frame; "running" = `sprint` in the intent. Flipping the switch is not itself an event that affects detection; only the darkness after the lights go off changes the distances. The brain asks `CeilingLights.is_lights_on()` (a read-only query); it does not make decisions from the `lights_changed` signal (signals are for presentation only). |
| R4 | **Exposed fraction:** rays go from the lens to 9 points on the player's skeleton (head, chest, hips, both arms, both legs, both feet); unblocked points ÷ 9 = exposed fraction p. Both distances are multiplied by √p. At p = 0 nothing is seen. |
| R5 | **Into Suspicious:** while patrolling, if the player is inside the suspicion zone's angles and the distance ≤ suspicion distance × √p, the drone enters Suspicious in the same physics frame and records the last suspicious position = where the player was. |
| R6 | **Hearing:** the player's footsteps and landings are "noise events" (position + 10 m range), independent of whether any sound file played. A footstep happens every 0.5 s while walking and every 0.3 s while running; standing still makes none. A landing uses the body's existing `landed` signal. While patrolling, a noise within 10 m puts the drone into Suspicious in the same physics frame; the last suspicious position = where the noise happened (the drone does not get the player's current position). Noise only ever leads to Suspicious, never straight to Discovered. |
| R7 | **Suspicious:** question mark over the drone; fly straight to the last suspicious position (stop if blocked); on arrival hover and look around for 3 s; if nothing is seen or heard, return to the patrol route. If, while Suspicious, it sees the player at the suspicion level again or hears another noise, the last suspicious position becomes the new place, it flies there, and the 3 s start again on arrival. |
| R8 | **Into Discovered:** if the player is inside the discovery zone's angles and the distance ≤ discovery distance × √p, the drone enters Discovered in the same physics frame (from Patrol or from Suspicious). |
| R9 | **Discovered:** exclamation mark over the drone; the gun turns on its own (`GunYaw` / `GunPitch`) to aim at the player; three-round bursts, 0.1 s between rounds and 1 s between bursts; muzzle flash, tracer line and gunshot sound; no damage. |
| R10 | **Losing the player:** after Discovered, the drone keeps Discovered and keeps aiming at the player as long as the player is still visible at the suspicion level (inside the suspicion zone's angles and the distance ≤ suspicion distance × √p). Only when the player is not visible even at that level (behind a wall, beyond the suspicion distance, or outside the view angles) is the player lost. The drone then keeps firing at the last place it saw the player; after 10 s it flies there, looks around for 3 s, and returns to the patrol route. If it sees the player again during those 10 s, it is back to normal Discovered at once. Reason: the drone already knows where the player is, so the player has to get completely out of sight to shake it. |
| R11 | **Range circles are always shown:** every footstep and landing draws a 10 m circle where it happened; the drone's suspicion and discovery zones are drawn too. |
| R12 | **Debug view**, toggled by an input action on **F3**: the state name, the two distances computed this frame, the 9 rays (hit / blocked in two colours) and the exposed fraction. |

### 4.2 Boundaries

Unchanged: the player's movement, jumping, collision and input keys; Assignment 7's game-state authority (the tablet-hold state table in `humanoid.gd`, presentation reads and never writes) and the tablet animations; the Assignment 5 shaders, the two Assignment 6 dust effects, the light switch, the base scene `base.tscn` and the subway map `maps/subway_base/`. All existing tests keep passing (I run them once first and record the baseline).

What this assignment adds or changes, and nothing else:
1. The player's body emits a "footstep" noise event (a notification only; movement does not change). Landing uses the existing `landed` signal.
2. Nine ray target points on the player (empty nodes attached to bones). They belong to the side being seen, and every enemy uses the same set.
3. One new input action: toggle the debug view.
4. The test map `drone_test_layout.tscn`: move the player spawn into the tunnel; raise the ambient light (the base is at `ambient_light_energy = 0.35`, nearly black with the lights off; the final value is set by eye in the game).
   **Lights: one switch for every light in the scene.** Press once, everything is lit; press again, everything goes dark. This reuses the Assignment 6 pieces with no new code: a `CeilingLights` node and a `LightSwitch` (`world/light_switch/light_switch.tscn`), ceiling lights along the whole station (about 22 × 140 m), every one in the `ceiling_lights` group.
   - The map's grey-box preview sun (`PreviewLighting/PreviewLight`) joins the same group, otherwise the scene stays lit with the lights off.
   - How many ceiling lights, how bright, and whether they cast shadows is decided while building; the station is long, and shadows on every light would be expensive.
5. New: the drone's body, brain, the central "did it see the player?" function, the distance table, the question / exclamation marks, the range circles, the debug view, muzzle flash, tracer line and gunshot sound (OGG).
6. The drone model is exported to `.glb` from `design/item_resource/drone_patrol/drone_patrol_rotors_v04.blend`. Rotor spin and the blinking red dot are Blender drivers, which do not export, so they are rebuilt in Godot.

### 4.3 Evidence split

| Rule | How it is checked |
|---|---|
| R2 angle edges (39° / 41°, 23° / 25°, the same vertically), the blind spot below | headless: put the player on both sides of each edge, run real physics frames, read the state |
| R3 every cell of the distance table, R4 √p (e.g. 5 points blocked, p = 4/9) | headless: fixed positions and blockers, read the two computed distances and the state |
| R4 not seen behind a wall | headless: player behind a wall, p = 0, the state does not change |
| R5 / R8 "in the same physics frame" | headless: record the frame the condition becomes true and the frame the state changes; they are equal |
| R6 hearing: Suspicious within 10 m, nothing beyond; the same result when muted | headless: emit noise events; mute the audio bus and run again, same result |
| R7 / R10 timing: 3 s = 180 physics frames, 10 s = 600 physics frames | headless (`--fixed-fps 60`) |
| R9 burst rhythm, no damage | headless: count the frame numbers of the shot events |
| R1 the patrol route, the marks, the range circles, the debug view, how the flash and tracer look | my eyes in the game, and the film |
| whether the lights-on / lights-off scenes can be predicted (O3) | real learner tryout |
| everything outside this change still behaves the same | rerun all existing tests |

### 4.4 Budget

Target 60 fps (16.7 ms a frame). The design allows **at most 10 drones in one scene**. **Each drone's brain takes ≤ 0.2 ms per physics frame** in the worst case (all 9 rays cast); 10 drones ≤ 2 ms, 12% of a frame. One test runs 10 drones and measures it with `Time.get_ticks_usec()` around each brain update; the numbers go into the test log.

## 5. Exercise plan

`teach/starter/` and `teach/solution/` are two standalone Godot projects in this repository, so a learner can open them without the rest of the game. They contain the real player, complete with its model, its controls and its tablet system, exactly as in the game, and the real drone model: the learner practises on what the game really uses. The player model's copyright is mine; the `teach/` licence will say that the player model may be used only in these exercises and not elsewhere.

| Exercise | The starter provides | The learner writes | The check asserts (drafted by Claude, reviewed by me) | Failure message for a typical wrong answer (drafted by Claude, reviewed by me) |
|---|---|---|---|---|
| E1 | a working drone whose state machine has the Suspicious → Patrol condition left empty | the condition from Suspicious back to Patrol | after reaching the suspicious position, the drone is back in Patrol on physics frame 180 (3 s), not earlier and not later | e.g. "3 s after reaching the suspicious position the drone should be back in Patrol, but on frame 180 it is still Suspicious: the return condition is missing, or the timer did not start on arrival" |
| E2 | the same, with the condition into Discovered left empty | the condition into Discovered | the drone enters Discovered in the same physics frame the player is inside the discovery zone at distance ≤ discovery distance × √p; it does not when the player is only inside the suspicion zone | e.g. "The player is 8 m away, straight ahead, fully exposed: this should be Discovered, but the state is Suspicious. The condition may use the suspicion distance, or it does not check the discovery zone's angle" |
| E3 | the complete drone and the distance table, plus a goal such as "make the drone recognize a running player at 36 m with the lights on" | changes one cell of the distance table (for example a larger running discovery distance), and first says how the behaviour will change | given a scene, check the state: lights on, player running, fully exposed, at 36 m → Discovered; at 45 m → still Suspicious | e.g. "The player is running at 36 m and the drone is still Suspicious: the running discovery distance is still 32 m, not large enough" |

Each check fails on the starter because an assertion fails (a script error is the wrong reason) and passes on the solution.

## 6. Predicted learner challenges

Claude proposed candidates; these four are the ones I agree with. I will compare them with what the tryout shows.

1. **Reading the view angle as one side:** thinking 80° horizontal means 80° to each side, and predicting that a player standing off to the side is seen (it is 40° to each side).
2. **Mixing up the two distances:** thinking the drone fires as soon as the player is within 50 m; or thinking that staying inside the suspicion distance long enough turns Suspicious into Discovered (an accumulation idea; here a threshold is either reached or not, nothing accumulates).
3. **Forgetting the square root:** thinking that hiding half the body halves the distance (it multiplies by √0.5 ≈ 0.71).
4. **Not resetting the timer:** when writing Suspicious → Patrol, the 3 s timer does not restart on arriving at the suspicious position, or is not reset when a new suspicious position replaces the old one.

## 7. Predicted implementation failures (drafted by Claude, reviewed by me)

1. **Half-angle mistake:** treating 80° as 80° to each side (it is 40° each) → the R2 edge test (seen at 39°, not seen at 41°).
2. **Rays hitting their own bodies:** a ray hits the drone's or the player's own collider, so p is always 0 or 1 → in an empty scene a fully exposed player must give p = 9/9; with one blocking box, p must be < 1.
3. **Rays blocked by invisible areas:** an `Area3D` such as the light switch's `InteractArea` counts as a blocker → rays hit solid bodies only (`collide_with_areas = false`); a test puts the player inside the switch's interact area and p must still be 9/9.
4. **Multiplying by p instead of √p** → with 5 points blocked (p = 4/9) the suspicion distance must be 50 × 2/3 ≈ 33.3 m, not 22.2 m.
5. **Timing with real time instead of physics frames,** so results change between runs → run with `--fixed-fps 60`; 3 s must land exactly on frame 180.
6. **Hearing based on whether a sound played,** so a muted game makes the drone deaf (sound must never decide game state) → rerun the hearing test muted; the result must be identical.

## 8. Short answers (drafted by Claude, reviewed by me)

1. **Is the technique built into Godot?** No. Godot has no built-in state machine or enemy perception; the state machine, the distance table and √p are my own code. The rays use Godot's `PhysicsDirectSpaceState3D.intersect_ray()`, and the tutorial explains what it does (from point A to point B, find the first body hit). Patrol uses straight-line flight, not `NavigationAgent3D`.
2. **On which clock does the AI decide, and what does it cost?** On the physics tick (60 Hz), like the player's brain (the brain fills an intent every physics frame). One drone per scene, at most 9 rays per frame; the budget is in 4.4. The marks and range circles are drawn on the render tick and do not affect decisions.
3. **What makes it deterministic enough to test?** The brain uses no random numbers (no seed needed); tests run with `--fixed-fps 60`; the player and drone spawn positions, patrol points and blockers are fixed; in tests the player's actions come from a script that supplies an intent each frame, not from a human pressing keys.
4. **Which objectives can a headless check verify, and which only a real learner?** O4 fully; for O1, O2 and O5, "the condition / value is right" can be checked, while "can draw it, can say it, predicts first" only a real learner can show; O3 only a real tryout.

## 9. Where the numbers come from

- The 80° / 60° suspicion zone, the 48° / 36° discovery zone, the 2 m close-contact zone I chose not to use, and the idea of hearing tiers: Metal Gear Solid V (PC 1.15) parameter tables extracted from the game files by the community (PetarBadzhakov/mgsv-datamine, `enemy_soldier.csv`). They are not published by Konami and are not Konami's algorithm. 80° also matches the horizontal view of a common 4 mm CCTV lens.
- The running distances (50 / 32), the lights-off ratios (×0.5 / ×0.75), and suspicion = discovery when running in the dark (25 / 25): player tests and a guide summary (GaijinB, 2017 Reddit post and raw test notes), scaled to my 50 m. They cannot be verified.
- Discovery distance = 1/5 of the suspicion distance, and the square root of the exposed fraction: my own derivation from the Johnson criteria (how much more detail recognizing a target takes than detecting it; target size taken as √(width × height)). No commercial game is known to publish this.
- Nine ray points: inspired by Splinter Cell: Blacklist casting sight checks to several points on the body (Martin Walsh, GDC 2014). The specific "8 bones" figure comes from a third-party video, not from the developers. The choice of points is mine.
- My reading of how Metal Gear Solid's camouflage index works comes from my own play, with no developer source.

## Revisions

(Changes after this first version are added here.)

### 2026-12-14 — details settled while writing the code (my decisions unless noted)
- **R1 addition: turn first, then fly.** On the way to the next patrol point the drone first turns in place until its nose faces the point, then flies forward; the lens always looks where it flies.
- **R1 addition: stop 3 s at each patrol point and look left and right.** The 3 s are split into three parts: swing left, swing right, back to the middle. The swing angle is not decided yet; the code uses 30° for now (a temporary value, tuned in the Inspector).
- **R4 addition: where the ray points are.** The arm points are at the elbows and the leg points at the knees (placed against the skeleton); head, chest, hips and feet are at the base of the skull, the upper chest, the pelvis and the ankles.
- **R4 change: a point outside the frame does not count as exposed.** A point counts as exposed only if it is inside the frame and not blocked. The suspicion zone and the discovery zone have different frames, so there are two exposed fractions: the suspicion distance is multiplied by √(points exposed inside the suspicion frame ÷ 9), the discovery distance by √(points exposed inside the discovery frame ÷ 9). Example: the player 5 m in front of and below the drone, feet below the discovery frame's lower edge → 7/9 exposed in the discovery zone, discovery distance 10 × √(7/9) ≈ 8.8 m, so 5 m is still Discovered. This makes R2's "within 0.7 m horizontally not even the head is seen, within 3.5 m the feet are not seen" hold exactly, point by point. The debug view (R12) shows both exposed fractions.
- **R7 / R10 additions (added by Claude while writing the state machine, confirmed by me):** (1) when Suspicious flies to the suspicious position it also turns first, then flies, and the "look around" on arrival is the same as on patrol (left, right, back to the middle); (2) blocked counts as arrived: on patrol it stops, looks around 3 s and goes on to the next point; when Suspicious it stops, looks around 3 s and returns to Patrol; (3) when Discovered the drone stays where it is and does not chase, it only turns its body to face the player; (4) the "go and check" 10 s after losing the player uses the Suspicious state directly (a question mark while checking; if it sees the suspicion level again on the way, it switches to the new position).
- **R5 / R8 addition: what the distance is measured to.** Distance = the straight line from the lens to the centre of the player's body (the average position of the 9 points) (decided by Claude while implementing).
- **R6 additions (added by Claude while writing hearing, confirmed by me):** (1) the first footstep comes one full interval after starting to move (after 0.5 s walking, 0.3 s running); (2) heard = the straight-line distance from the drone body's centre to where the sound was made (at the player's feet) is ≤ 10 m; the drone flies 2 m up, so about 9.8 m horizontally; (3) footsteps follow the move intent, so walking in place against a wall still makes footsteps; (4) when the drone both sees the suspicion level and hears a sound in the same frame, what it saw wins: it flies to the player's position, not to the sound.
- **R9 addition / change to section 1 (my decision): the gun and its spread.** The gun turns at 180° per second, within ±40° left/right and ±30° up/down relative to the body; it fires the first burst only once it is on target (within 1°). Each shot first picks a body part (head 10%, the other 8 points share 90% equally), then lands at a uniformly random point on a disc centred on that part, perpendicular to the line from the muzzle, radius = distance × 5%; when the shooter is moving the radius is multiplied again (walking ×1.5, running ×2; the drone does not move while firing, so this has no effect yet). **Section 1's "no random numbers" becomes: the state machine uses no random numbers; only the impact point of a shot is random, from a fixed seed, so every run gives the same result.**
- **R11 addition (my decision): how the range circles are drawn.** A sound circle fades out within 0.5 s; the suspicion and discovery zones are drawn as cone wireframes from the lens (both the horizontal and the vertical angles); their length is that cell's full-body distance (it changes only with the lights and the player's movement, it is not multiplied by √p); three cool colours: sound circles cyan, suspicion zone blue, discovery zone purple.
- **R12 addition (my decision): how the debug view is drawn.** A green ray = visible, red = blocked; points outside the frame get no ray and are not drawn; the text is in English only, in the top-left corner of the screen. The input action is called `toggle_debug_view`.
- **4.4 addition (proposed by Claude while writing the test, confirmed by me on 2026-12-15): how the budget is asserted.** What is measured is one brain frame plus the body's `apply_intent()` that it calls at the end (flying, turning the gun, the ray of a shot), which is stricter than the brain alone. The assertions use the mean (≤ 0.2 ms per drone, ≤ 2 ms for 10 drones in one frame) and the 99th percentile of the per-frame total (≤ 2 ms); the maximum of a single call is pushed up by operating-system scheduling, so it is only logged, not asserted. Measured single-call maxima are sometimes above 0.2 ms (255–467 µs); the largest per-frame total was 0.81–1.36 ms, still within 2 ms.

### 2026-12-15 — exercise projects and checks
- **Section 5 addition (my decision): where the exercise projects live, what they contain, where the blanks are.** The two exercise projects are `teach/starter/` and `teach/solution/`. Both are copies of the whole game project with nothing removed (without the `.godot/` cache); only the project name changes. E1 blanks the whole "after arriving at the suspicious position" part of `_investigate()` in `patrol_drone_brain.gd`: start counting 3 s, and return to Patrol when the count is done; the line that flies there stays. E2 blanks the "Discovered" condition in `_decide_level()` in `drone_sight.gd`: there are exposed points in the discovery zone, and the distance ≤ discovery distance × √p.
- **Section 5 addition (added by Claude while writing the checks, confirmed by me): what each check tests.** Besides "back to Patrol on frame 180 after arriving, still Suspicious on frame 179", E1 also checks that when a sound is made at the same place on frame 100 of the look-around, the 3 s count starts again from that sound (learner challenge 4). Besides "8 m straight ahead, fully exposed, is Discovered", E2 also checks three cases that must only be Suspicious: 8 m but 30° to the left (inside the suspicion frame, outside the discovery frame), 12 m straight ahead (beyond the discovery distance), and 9 m with most of the body behind a column (3/9 exposed in the discovery zone, the discovery distance shrinks to 10 × √(3/9) ≈ 5.8 m). E3 stays as planned, Discovered at 36 m and Suspicious at 45 m; while E2 is not done, its failure message points to E2. In the solution the running cell's discovery distance is 40 m (anything from 36 to 45 works). Every check first tests its preconditions (the player is seen, the exposed fraction is right); a failed precondition means something outside the exercise was changed.
- **R10 (3) confirmed again (me):** now that the test map is playable, the drone still stays in place and fires when Discovered; it is not changed to rush at the player.

### 2026-12-16 — measuring the cost the way the assignment asks ("Price it"; confirmed by me)
- **4.4 addition:** the assignment asks for an empty-scene baseline first, 60 warm-up frames and 300 timed frames, one run in each of three fresh processes, all at `--fixed-fps 60`, with the debug view off while timing. The earlier measurement had no baseline, timed 600 frames and ran once, so it is changed to: each process measures the whole frame in three cases in order (the empty scene, the test map without drones, the test map with 10 drones), and in the third case also times each brain from before to after. The assertions and the budget are unchanged (still asserted on the brain), plus one more: "all 10 drones' debug views are off while timing". The test wrapper `scripts/run-test.sh` also gets `GODOT_PROJECT`, as in the Assignment 9 template; the log name starts with the project folder's name, so one script runs the game, the starter and the solution.
