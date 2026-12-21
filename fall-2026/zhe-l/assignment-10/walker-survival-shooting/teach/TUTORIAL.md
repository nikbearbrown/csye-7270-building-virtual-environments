*Translated into English from my Chinese original; the explanations are mine.*

# Godot Patrol Drone AI

The player character comes out of a tunnel onto a subway platform. The patrol drone may keep flying its route, may light up a question mark and go to take a look, or may light up an exclamation mark, stay where it is and open fire. How does it tell these three cases apart? This lesson uses the first enemy in the game to practise finite state machines and raycasting.

You need to be able to write GDScript, use nodes and signals, and know that Godot calls `_physics_process()` every physics frame. The tutorial starts from the point of writing enemy perception and a state machine for the first time.

## 1. Set up the project

1. Use the **Godot 4.7.2 standard version** to Import [`teach/solution/project.godot`](solution/project.godot). First watch the state behaviour that is already wired up here. When you do the work, open [`teach/starter/project.godot`](starter/project.godot) separately. Both projects come with the game's player character, drone and collision geometry. The scene used is a standalone copy of the subway map.
2. Open `res://maps/drone_test/drone_test_layout.tscn` and press **F6** (Run Current Scene). The player character spawns on the tunnel track on the right of the south side. Walk from the tunnel toward the station, go up the stairs, and stand on the platform level before testing sight. The drone patrols between four points in the platform area. [`drone_test_layout.tscn` lines 3276–3299](../godot/maps/drone_test/drone_test_layout.tscn#L3276)
3. **WASD** to walk, **Shift + WASD** to run, **Space** to jump, **F** to interact, **F3** to toggle the debug view. The light switch is on the south-facing side of `Column_09` on the central platform, about 1.55 m above the floor, at `Z ≈ 35.5 m` in the scene. Get close to it from the side of the column nearer the spawn tunnel and press **F**; all the lights in the scene switch together. [`drone_test_layout.tscn` lines 1851–1853](../godot/maps/drone_test/drone_test_layout.tscn#L1851) · [`drone_test_layout.tscn` lines 3272–3274](../godot/maps/drone_test/drone_test_layout.tscn#L3272)

| Objective | When you finish you can... | Where it is verified |
|---|---|---|
| O1 | Draw Patrol, Suspicious and Discovered, and label the condition on every transition arrow | Your own state diagram; E1 and E2 verify the conditions in it |
| O2 | Explain the three steps of sight in one sentence, and explain how the two exposure ratios shorten the distances | Say it aloud; the worked example in section 2; E3 verifies the change to the distance table |
| O3 | With the lights on and off, predict the state from position and from standing, walking or running, and use F3 to find where the prediction was off | The demonstration in section 4 |
| O4 | In `starter`, fill in the conditions for going back to Patrol and for switching to Discovered, and pass the checks | E1, E2 |
| O5 | Change one cell of the distance table, predict the behaviour first, then verify it | E3 |

## 2. First work out what is seen this frame

**First compare the distance, then check the view angle point by point, and finally use rays to check for occlusion. Each zone takes the square root of its own exposure ratio to shorten that zone's distance threshold.**

`calculate()` in `drone_sight.gd` combines these steps into one perception calculation. On every physics frame that has a target, the brain's `_look_for_player()` calls it, passing in the camera's position and facing, the player character, the light state, and the physics world needed for the ray queries. The returned `level` drives the state transitions, and the same result can also be used to explain the numbers F3 shows. [`patrol_drone_brain.gd` lines 274–286](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L274) · [`drone_sight.gd` lines 41–57](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L41)

### Step 1: look up the table and measure the distance

`get_distances()` in `drone_sight_data.gd` picks one cell by the light-switch state and the player character's action. `calculate()` in `drone_sight.gd` calls it at the start. So the same player character at the same position may get a different sight level when running, or after the lights are turned off. The brain queries `CeilingLights.is_lights_on()`, and the light state decides which column is looked up. No movement intent counts as standing, movement intent with `sprint` counts as running, and any other movement counts as walking. [`drone_sight_data.gd` lines 14–48](../godot/characters/mechanical/patrol_drone/drone_sight_data.gd#L14) · [`patrol_drone_brain.gd` lines 284–286](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L284) · [`humanoid.gd` lines 241–253](../godot/characters/human/humanoid/humanoid.gd#L241)

Below are the base distances for the game and for the exercise `starter`. Each cell is stored in `patrol_drone_sight.tres` as one `Vector2`; `x` is the suspicion distance and `y` is the discovery distance, both in metres. In the demo project `solution`, the lights-on running cell has already been adjusted by E3; when reading that cell, go by F3. [`patrol_drone_sight.tres` lines 7–14](../godot/characters/mechanical/patrol_drone/patrol_drone_sight.tres#L7)

| Player character's action | Lights on (suspicion / discovery) | Lights off (suspicion / discovery) |
|---|---:|---:|
| Standing | 50 / 10 | 25 / 7.5 |
| Walking | 50 / 10 | 25 / 7.5 |
| Running | 50 / 32 | 25 / 25 |

The player character has nine bone sample points: the base of the skull, the chest, the hips, the left and right elbows, the left and right knees, and the left and right ankles. The average position of the nine points is taken as the body centre, and then the straight-line 3D distance from the drone's camera to the body centre is measured. When it is farther than the base suspicion distance, this frame returns "not seen" straight away, skipping the angle and ray checks. [`drone_sight.gd` lines 43–55](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L43)

### Step 2: check the view angle point by point

`_check_frames()` in `drone_sight.gd` marks which zone each of the nine points falls in. `calculate()` calls it after the distance check passes. It converts each point into camera coordinates, confirms the point is in front along `-Z`, then uses `atan2()` to compute the horizontal offset angle and the vertical up/down angle. **The limit on each side is half the full angle.** Turning the nose turns the whole field of view, and there is a blind spot directly below the camera. [`drone_sight.gd` lines 60–71](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L60)

| Zone | Horizontal / vertical full angle | Limit of offset from straight ahead | Horizontal boundary example |
|---|---|---|---|
| Suspicion zone | 80° / 60° | 40° each to the left and right, 30° each up and down | 39° is in, 41° is out |
| Discovery zone | 48° / 36° | 24° each to the left and right, 18° each up and down | 23° is in, 25° is out |

Suppose a point is 30° to the left of straight ahead of the camera, and its height is also within the range of both zones. It can enter the suspicion zone, because `30 ≤ 40`. It falls outside the discovery zone's boundary, because `30 > 24`. Turning the lights off only changes the distance table; these two angle ranges are used as usual.

### Step 3: cast rays from the camera to the points inside the view

`_cast_rays()` in `drone_sight.gd` checks whether anything blocks the line between the camera and a body point. `calculate()` calls it after marking the angles point by point. The query starts at the camera and ends at the body point. Godot's `PhysicsDirectSpaceState3D.intersect_ray()` finds the collision the ray meets in the physics world and returns the collision information, or an empty dictionary when the line is clear. The drone's and the player character's own collision bodies are excluded, and `Area3D` interaction areas are skipped too, so hitting a solid means the point is blocked. The discovery zone lies inside the suspicion zone, so the two zones share one occlusion query. At most nine rays per frame; points outside the suspicion zone are skipped. [`drone_sight.gd` lines 74–86](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L74) · [Godot's ray query](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html#class-physicsdirectspacestate3d-method-intersect-ray)

### Turning the result into a sight level

`_decide_level()` in `drone_sight.gd` counts the exposed points in each of the two zones, then decides which level to return. `calculate()` calls it after the rays are done. Each zone counts only the points that are **inside that zone's frame and unblocked**, and the divisor is always the nine sample points. The exposure ratio is a sampling ratio; columns and the edge of the frame can both make it smaller. [`drone_sight.gd` lines 89–107](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L89)

| Level | Effective distance | Condition |
|---|---|---|
| `DISCOVERED` (Discovered) | Base discovery distance × √(exposed points in the discovery zone ÷ 9) | At least one point is exposed in the discovery zone, and the actual distance is no more than the effective discovery distance |
| `SUSPICIOUS` (Suspicious) | Base suspicion distance × √(exposed points in the suspicion zone ÷ 9) | The Discovered condition is not met, at least one point is exposed in the suspicion zone, and the actual distance is no more than the effective suspicion distance |
| `NONE` (not seen) | Neither level's condition is met | For example, all nine points are blocked, or the target is too far |

**Work one out.** Lights on, standing, actual distance 9 m. Suppose 4 points are exposed in the suspicion zone and 3 in the discovery zone. The suspicion threshold is `50 × √(4/9) ≈ 33.3 m`, and the discovery threshold is `10 × √(3/9) ≈ 5.8 m`. 9 m is close enough to raise suspicion but is still beyond 5.8 m, so it returns Suspicious. Even if you keep standing at this position, as long as the distance, angle and occlusion stay the same, Discovered will not build up over time. If the exposure ratio is `1/2`, the threshold is left at about `0.71` times; remember to take the square root when calculating.

## 3. Then decide what the drone does

The sight level answers "how much is seen this frame"; the state answers "what the drone is doing now". When the sight level in the same frame is Suspicious, a drone on Patrol enters Suspicious, while a drone that has already discovered the player character stays in Discovered.

`_physics_process()` in `patrol_drone_brain.gd` is called by Godot every physics frame. It first resets the action intent, picks the nearest player character and computes sight, then calls `_update_state()`, decides the action by the updated state, and finally hands it to the body. `_update_state()` handles the immediate transitions, updating the Suspicious position, and the lost-target timer, so the state can change on the very frame when sight or hearing meets an entry condition. When you have finished, try closing this section and drawing the state diagram from the question mark and exclamation mark in the game. [`patrol_drone_brain.gd` lines 75–91](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L75) · [`patrol_drone_brain.gd` lines 127–146](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L127)

```mermaid
flowchart LR
    P[Patrol] -->|sees Suspicious level or sees nothing but hears a sound| S[Suspicious]
    P -->|sees Discovered level| D[Discovered]
    S -->|sees Discovered level| D
    S -->|done looking around for 3 s after arriving or being blocked with no new clue meanwhile| P
    S -->|sees Suspicious level again or sees nothing but hears a new sound| S
    D -->|completely unseen for 10 s in a row| S
```

- **Patrol.** `_patrol()` in `patrol_drone_brain.gd` is called by the Patrol branch each frame and loops through the level's `Marker3D`s in order. It first turns the nose toward the target, then flies straight horizontally. On reaching the point or detecting an obstacle it stops for 3 seconds, looks left, looks right, back to the middle, then goes to the next point. The body turns at 90°/s, and the test map's nominal flight height is world `y = 2 m`. [`patrol_drone_brain.gd` lines 173–182, 213–233](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L173)
- **Suspicious (question mark).** `_investigate()` in `patrol_drone_brain.gd` is called by the Suspicious branch each frame and drives the drone to fly to the last suspicious position. On the frame it arrives or is blocked, a 3-second look-around starts; when it is done it goes back to the point on its original route that it had not reached yet. A new clue resets the countdown; a sound counts as a new clue even when it sounds again at the same position. [`patrol_drone_brain.gd` lines 149–159](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L149) · [`patrol_drone_brain.gd` lines 185–192](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L185)
- **Discovered (exclamation mark).** `_engage()` in `patrol_drone_brain.gd` is called by the Discovered branch each frame; it keeps the drone in place, turns it, and gives aim and fire intents. The body controls the gun's left-right and up-down axes separately; the first shot of each burst waits until it is on target, and it fires three-round bursts, 0.1 s apart within a burst and 1 s between bursts. The main game has muzzle flash, tracer lines and gunshot sound; this version has no damage. When it has lost the target it still fires at where it last saw it, and if it sees the target again within 10 s the count is reset to zero. After 10 s in a row without seeing it, it switches to Suspicious and goes to check the last confirmed position. Losing the target starts counting when the sight level becomes `NONE`. [`patrol_drone_brain.gd` lines 138–146, 195–207](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L138) · [`patrol_drone.gd` lines 122–179](../godot/characters/mechanical/patrol_drone/patrol_drone.gd#L122) · [`drone_gun_visual.gd` lines 56–82](../godot/characters/mechanical/patrol_drone/drone_gun_visual.gd#L56)

`hear_noise()` in `patrol_drone_brain.gd` decides whether a footstep or landing reaches the drone's body. The player character's body calls it directly when a sound event happens. The drone compares the straight-line 3D distance from its body to the sound's position with 10 m, and within range it records the sound's position. The first step is made only after 0.5 s of walking or 0.3 s of running, and after that at the same interval. When muted, the events still happen. The player character runs its own physics frame first, and the brain uses the event together with sight later in the same frame. If it both sees and hears, sight takes priority; a sound can only trigger or update Suspicious. [`humanoid.gd` lines 130–155](../godot/characters/human/humanoid/humanoid.gd#L130) · [`patrol_drone_brain.gd` lines 64–67, 97–103, 128–146](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L97)

## 4. Lights on, lights off, then check with F3

1. **Start from Patrol.** When the drone has already discovered you, you can hide behind solid cover and stop moving, so that it cannot see you at all. Wait until it loses you, flies to the last confirmed position and finishes looking around; once the question mark disappears and the drone goes back to patrolling, try the next round. You can also stop the scene and press F6 in the editor to run it again. For the lights-off trial, first go to `Column_09` and press F, then approach while keeping out of the drone's sight.
2. **Write a prediction, then show yourself.** On the same platform level, pick a position where the player character is about 9 m away, straight in front of the camera, with as much of the body unblocked as possible. With the lights on, try standing and walking; after turning the lights off, repeat at a similar position, then compare running with Shift held. Change only one condition each time. Write the prediction down in a format like "lights off, about 9 m, straight ahead, standing, I expect ____".
3. **Press F3 and read the result at first sight.** Once the drone becomes suspicious it may turn or fly closer, and the distance changes with it. Watch the readings at the moment you see the question mark or exclamation mark. After finishing the lighting comparison, you can step sideways to the edge of a column and compare the exposed point counts and effective distances before and after part of the body is blocked.

<details>
<summary>Expand to check after you have made your predictions</summary>

The following assumes the drone is still on Patrol at the start of each round, and the player character is straight in front of the camera with both zones at `9/9`. You can also use a position of about 16 m to compare walking and running.

| Distance | Lights on, stand / walk / run | Lights off, stand / walk / run |
|---|---|---|
| About 9 m | Discovered / Discovered / Discovered | Suspicious / Suspicious / Discovered |
| About 16 m | Suspicious / Suspicious / Discovered | Suspicious / Suspicious / Discovered |

Standing at about 9 m with the lights off is the easiest to check. The actual distance is more than 7.5 m but still within 25 m. Switch to running: with the lights off and running, both base distances are 25 m, so with the whole body exposed straight ahead, Discovered takes priority. If it has already entered Discovered and you keep standing and turn the lights off, sight drops to the Suspicious level but the state stays Discovered. Only starting again from Patrol lets you compare the conditions for entering a state.

</details>

### When the prediction is wrong, which line to look at

`_unhandled_input()` in `drone_debug_view.gd` toggles the F3 panel when Godot dispatches unhandled key input. That file's `_process()` calls `_describe()` and `_draw_rays()` every rendered frame; the first writes the brain's result out in English, and the second draws the rays that were actually used for occlusion queries. Before and after you close it, the brain keeps deciding in the physics frame as usual; only the debug information you can see changes. [`drone_debug_view.gd` lines 62–74](../godot/characters/mechanical/patrol_drone/drone_debug_view.gd#L62) · [`drone_debug_view.gd` lines 87–127](../godot/characters/mechanical/patrol_drone/drone_debug_view.gd#L87)

| What you see on the panel | What to check first |
|---|---|
| `Distance to player` and `Table (full body)` | These are the measured distance and the base thresholds. If the table values differ from what you expected, first look at the lights and the movement intent. `Too far` means it is beyond the base suspicion distance, and the angle and occlusion have not been checked yet. |
| No `Too far`, but `Rays cast` is less than 9 | Points outside the suspicion zone's frame get no ray. First look at where the nose is turned, the left-right offset angle and the height difference. |
| There are red lines, and `Exposed` is lower than expected | A red line means that point is blocked by a solid. Then look at columns, walls or the edge of the track bed, and use each zone's own exposed point count to work out the effective distance. |
| Many green lines, but the discovery zone's `Exposed` is still low | A green line means inside the suspicion zone and unblocked. The discovery zone is narrower, so maybe only some of the green lines' end points are also inside its frame. |
| Neither effective distance is enough, but the state is still `DISCOVERED` | It may currently be within the 10 s after it completely lost you. Look at it together with the previous state; if the suspicion threshold is still met, the lost-target timer has not started yet. |

The blue and purple wireframes are always shown; they show the suspicion zone and the discovery zone, with lengths from the base distances in the table. A cyan circle is drawn at the position of every sound event to show its spread range, and fades out within 0.5 s. After you turn F3 off, these three shapes can still be used to find angles and sound positions in the scene.

## 5. Do E1, E2 and E3 in `starter`

Open the Godot project from [`teach/starter/`](starter/), or first run `godot --headless --path . --import` in that folder. The commands below are also run in that folder. If the terminal cannot find `godot`, replace it with the path to the Godot executable on your computer. Do them in order, and run the matching check after finishing each one. `--headless` means no window is opened, and `--fixed-fps 60` makes the check reproduce with a fixed frame step.

### E1 From Suspicious back to Patrol (O1, O4)

Open `patrol_drone_brain.gd` in `starter` and find `_investigate()`. Keep the logic that flies to the suspicious position, and add the logic that starts looking around after arriving or being blocked, and goes back to Patrol when the look-around is over. See how `_patrol()` in the same file starts the look-around and uses up the remaining frames, and how `_enter_suspicious()` clears the old timer. The state machine calls `_investigate()` every frame it enters the Suspicious branch, so the part you add decides how long the drone stays at the point. [`starter` `patrol_drone_brain.gd` lines 173–193](starter/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L173) · [`starter` `patrol_drone_brain.gd` lines 155–159](starter/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L155)

- **Only one sound.** Call the arrival frame `t=0`; the look-around starts on this frame. At `t=179` it is still Suspicious; at `t=180` it is back on Patrol. During the look-around frames the body only turns and stops flying forward.
- **Another sound at the same place at `t=100`.** Take the re-arrival for the second sound as the new starting point. The second sound happens directly below, so in the check that frame counts as arriving again. Going by the first sound's `t=180`, it is still Suspicious; it only goes back to Patrol on the 180th frame after the second sound. Don't look only at the assertion for the first sound.

```sh
godot --headless --fixed-fps 60 --path . --script res://tests/check_e1_suspicious_to_patrol.gd
```

### E2 Switching to Discovered (O1, O4)

Open `drone_sight.gd` in `starter` and find `if false:` in `_decide_level()`. Fill in the condition at that spot: the discovery zone has exposed points, and the measured actual distance is no more than this frame's **effective discovery distance**. `calculate()` calls it to get the sight level; the brain's state transitions are already wired up, so it enters Discovered on the same physics frame the condition is met. [`starter` `drone_sight.gd` lines 89–113](starter/characters/mechanical/patrol_drone/drone_sight.gd#L89)

| Check placement with the lights on | What it should be | What it mainly checks |
|---|---|---|
| About 8 m straight ahead, whole body exposed | Discovered | It can enter Discovered on the same frame the condition is met |
| About 8 m, 30° to the left | Suspicious | Inside the suspicion zone's frame, but the angle is not enough for the discovery zone |
| About 12 m straight ahead, whole body exposed | Suspicious | Beyond the 10 m discovery threshold |
| About 9 m straight ahead, most of the body behind a column | Suspicious | Only `3/9` exposed in the discovery zone; the effective discovery distance is about 5.8 m |

```sh
godot --headless --fixed-fps 60 --path . --script res://tests/check_e2_discovered.gd
```

### E3 Change one cell of the distance table (O2, O5)

The goal is that, with the lights on and the player character running, straight ahead and fully exposed, **it enters Discovered at 36 m and is still Suspicious at 45 m**. Finish E2 first, then restate the three steps (distance, angle, occlusion) in one sentence. Before you touch the resource, write one line each for `36 m` and `45 m`: which cell is used now? What state would it be now? Which component do you plan to change, and to what? What state will it be after the change?

Only change `lit_run.y` in `starter`'s `patrol_drone_sight.tres`, that is, the discovery distance for lights on and running, and keep that cell's 50 m suspicion distance. With the whole body exposed the zone's ratio is 1, so the effective distance after the square root equals the table value. When choosing the value, use 36 m as the lower bound while leaving enough margin for 45 m. Run the check, and use the two state assertions to look back at your predictions. [`starter` `patrol_drone_sight.tres` line 11](starter/characters/mechanical/patrol_drone/patrol_drone_sight.tres#L11)

```sh
godot --headless --fixed-fps 60 --path . --script res://tests/check_e3_run_distance.gd
```

### Reading the check results

| Check | When you open the original `starter` | After finishing this exercise |
|---|---|---|
| E1 | 5 PASS, 2 FAIL | 7 PASS, 0 FAIL |
| E2 | 9 PASS, 1 FAIL | 10 PASS, 0 FAIL |
| E3 | 5 PASS, 1 FAIL | 6 PASS, 0 FAIL |

When everything passes, the exit code is 0. When there is a `FAIL`, first read the specific assertion. Lines marked "Precondition" verify ready-made conditions such as the scene placement and the target being seen; when one fails, check whether you changed the given code. If E3 has already changed the table value enough but 36 m is still Suspicious, rerun E2 first. The exercises use only these three checks. The project's full tests also check the original distance table, and the performance check has a separate purpose. When you are done, open [`teach/solution/`](solution/) to compare. [Exercise README](README.md#reading-a-checks-output)

Three things to hand to a classmate to check: a state diagram labelled with the trigger conditions, a one-sentence explanation of the sight rule, and one lighting or action prediction explained with F3 readings. The checks can judge the code and the values; the drawing, the explanation and "predict first" need the reader to actually do them.

## 6. Challenge beyond the exercises: both distances are 25 m, so why is there still a question mark?

With the lights off, the player running has a base suspicion distance and a base discovery distance of 25 m each. Now start the drone in Patrol and run with the player about 12–16 m away, keeping clear of columns and walls. Predict the two cases below first, then check them with F3.

1. **Straight ahead.** All nine of the player's points are inside both view zones, with nothing in the way. Will the drone show a question mark or an exclamation mark?
2. **About 30° off the drone's nose.** The player is still inside the suspicion zone, but the body points are already outside the narrower discovery zone. What will the drone show? Before the second observation, let the drone return to Patrol first, and watch its state before it turns toward the player.
3. **Follow-up.** Suppose you are first discovered straight ahead, then stop where you are. With the lights off, the base discovery distance drops from 25 m to 7.5 m. The player is still within the suspicion distance. Does the drone's exclamation mark turn into a question mark at once?

<details>
<summary>Open the answers after you have made your predictions</summary>

1. **Exclamation mark.** The discovery zone shows 9/9, so the effective discovery distance is still 25 m, and Discovered takes priority.
2. **Question mark.** The discovery zone shows 0/9, the suspicion zone still has exposed points, and the distance is within the effective suspicion range, so it enters Suspicious.
3. **Still an exclamation mark.** After you stop, this frame's sight level drops to Suspicious. The drone has already discovered the player, and as long as it can still see them, it stays Discovered.

</details>

## 7. Where the numbers come from and the limits of the implementation

- **Angles and hearing design.** The two sets of angles are based on parameters the community extracted from the MGSV PC 1.15 game files. That material is also used to compare the close-contact zone and the hearing tiers. This project keeps the blind spot below the camera and uses 10 m for both footsteps and landings. [Community-extracted `enemy_soldier.csv`](https://raw.githubusercontent.com/PetarBadzhakov/mgsv-datamine/main/datamine/out/enemy_soldier.csv)
- **Distances for running and for the dark.** The lights-on running 50 / 32 m is based on players' measured 70 / 45, scaled to 50 m and rounded. Standing and walking with the lights off are based on multiplying the suspicion distance by 0.5 and the discovery distance by 0.75. Running with the lights off uses 25 m for both, based on cases in community tests and guides where the two levels' distances converge. They are the tuning basis the project adopted; the records are player experience. [Player discussion](https://www.reddit.com/r/metalgearsolid/comments/7cffdp/do_we_know_exactly_how_camouflage_works_mgsv/) · [2017 test record](https://pastebin.com/4vcG4D08)
- **Five to one and the square root.** The Johnson criteria distinguish the image detail needed to see that something is there from the detail needed to recognise the object. Based on this, the project chose 50 / 10 m for lights on and standing, treats the sampling ratio as an approximation of the visible area, and takes the square root to convert it to a linear scale. The other actions and lighting cases use the six-cell table directly. [Johnson criteria overview](https://www.mdpi.com/1424-8220/19/15/3313) · [A9 brief, section 9](../CHANGE-BRIEF.md#L123)
- **Nine body points.** The idea of multi-point line-of-sight checks is based on Martin Walsh's talk on *Splinter Cell: Blacklist*. The nine points and their bone positions were chosen by this project. [GDC 2014 talk](https://www.gdcvault.com/play/1021236/Modeling-AI-Perception-and-Awareness) · [Walsh's technical chapter](https://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter28_Modeling_Perception_and_Awareness_in_Tom_Clancy%27s_Splinter_Cell_Blacklist.pdf#page=3)
- **Blocking limitation.** The brain checks for a blocked path with one short ray forward from the centre of the body. When an obstacle's top is at world `y ≈ 1.87–2.0 m`, the edge of the body may hit it while the path ray passes over the top, and the drone keeps trying to fly forward. The current test route has no such obstacle. [`patrol_drone_brain.gd` lines 213–242](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L213)
- **Per-frame cost.** The budget is set for 60 Hz and at most 10 drones; the timing includes the brain and the body execution it calls. First measure the empty scene, then the map without drones, and finally the map with 10 drones all casting the full nine sight rays. F3 is off; each case warms up for 60 frames and records 300 frames, over three fresh processes. The budget is ≤ 0.2 ms average per drone, and ≤ 2 ms for both the average and the 99th percentile of the 10-drone total. In the three runs recorded so far, the 99th percentile of the 10-drone total is about 0.59–0.65 ms. [`cost_drone_brains.gd` lines 5–16](../godot/tests/cost_drone_brains.gd#L5) · [the revision at the end of the brief](../CHANGE-BRIEF.md#L153)
