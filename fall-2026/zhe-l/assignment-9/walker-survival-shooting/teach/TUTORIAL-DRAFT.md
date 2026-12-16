*First draft of the tutorial, kept to show what the trial changed (see TUTORIAL-TRIAL.md). Translated into English from my Chinese original.*

# Godot Patrol Drone AI Tutorial (first draft)

This lesson is for classmates who can already write GDScript, use nodes and signals, and know when `_physics_process()` runs. We use the first enemy in the game, the small patrol drone, to learn finite state machines and raycasting. The scene is a standalone copy of the subway map, using the game's player character, drone and subway collision geometry.

## Run the scene first

1. Use the Godot 4.7.2 standard version to Import `teach/solution/project.godot`. First use this project to watch the complete behaviour; when writing the exercises, open `teach/starter/project.godot`.
2. Open `res://maps/drone_test/drone_test_layout.tscn` and press **F6** (Run Current Scene). Go up from the tunnel on the right of the south side to the platform and find the patrolling drone.
3. Use **WASD** to walk, hold **Shift** to run, and press **Space** to jump. There is a light switch on the south-facing side of a column on the central platform; get close and press **F**. Press **F3** to see the drone's state and sight lines, and press it again to put it away.

## After this lesson

| Objective | What you can do | Where to practise |
|---|---|---|
| O1 | Draw Patrol, Suspicious and Discovered, and label every arrow with its trigger condition | E1, E2 |
| O2 | Say the three steps of the sight decision in one sentence, and explain how the two distances change with the exposure ratio | E3 |
| O3 | With the lights on and off, predict the state from position and from standing, walking or running, then use F3 to find where the prediction was off | Scene demonstration |
| O4 | In `starter`, fill the two transition conditions back in and pass the checks | E1, E2 |
| O5 | Predict before changing the distance table, and after changing one cell, verify it with the check | E3 |

## What happens in one frame

`_physics_process()` in `patrol_drone_brain.gd` handles the drone as "find the player character and compute sight → update the state → fill in the intent by state → hand it to the body". Godot calls it every physics frame; this project runs 60 physics frames per second. It lets the drone switch state on the same frame the condition is met; the body is responsible for flying, turning and carrying out the aim or fire intent. [`patrol_drone_brain.gd` lines 75–91](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L75)

| Current state | What happens this frame | Next state or behaviour |
|---|---|---|
| Patrol | Sees the Discovered level | Goes straight to Discovered |
| Patrol | Sees only the Suspicious level, or sees nothing at all but hears a footstep or landing | Enters Suspicious, records the player character's position or the sound's position |
| Suspicious | Sees the Discovered level | Enters Discovered |
| Suspicious | Sees the Suspicious level again, or sees nothing at all but hears a new sound | Stays Suspicious, records the suspicious position and resets the look-around |
| Suspicious | Has looked around for a full 3 s after arriving or being blocked, with no new clue meanwhile | Back to Patrol, continues to the original patrol point |
| Discovered | Can still see, the Suspicious level counts too | Stays Discovered, updates the last confirmed position and resets the lost-target timer |
| Discovered | Completely unseen for 10 s in a row | Switches to Suspicious, flies to the last confirmed position to check |

`_update_state()` in `patrol_drone_brain.gd` judges sight, hearing and the lost-target timer. The brain's `_physics_process()` calls it before calling the state action. When it both sees and hears in the same frame, sight takes priority, and a sound can at most cause Suspicious. Going back to Patrol after the Suspicious look-around is handled by `_investigate()` in that file. [`patrol_drone_brain.gd` lines 127–167, 185–192](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L127)

- **Patrol.** `_patrol()` in `patrol_drone_brain.gd` is called by `_physics_process()` during Patrol. The drone loops through the `Marker3D`s in order, turning first and then flying straight; on reaching a point or detecting something in the way it stops for 3 s and looks left, right, and back to the middle. The test map's flight height is world `y = 2 m`. [`patrol_drone_brain.gd` lines 173–182](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L173)
- **Suspicious.** `_investigate()` in `patrol_drone_brain.gd` is called by `_physics_process()` during Suspicious. The drone, with the question mark over it, goes to the last suspicious position, looks around after arriving or being blocked, and goes back to Patrol when the timer finishes. [`patrol_drone_brain.gd` lines 185–192](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L185)
- **Discovered.** `_engage()` in `patrol_drone_brain.gd` is called by `_physics_process()` during Discovered. The drone shows an exclamation mark, stays in place and turns, and has the gun aim on its own. When it has completely lost the target, it keeps firing at the position where it last saw it while the timer runs. The body fires three-round bursts, 0.1 s apart within a burst and 1 s between bursts, and the first shot waits for the aim. Shooting in this version does no damage. [`patrol_drone_brain.gd` lines 195–201](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L195) · [`patrol_drone.gd` lines 140–179](../godot/characters/mechanical/patrol_drone/patrol_drone.gd#L140)
- **Hearing.** `hear_noise()` in `patrol_drone_brain.gd` receives the sound's position and range. The player character's body calls it when it gives a footstep or landing event. Footsteps are timed by the movement intent: every 0.5 s when walking, every 0.3 s when running, none when standing. When the straight-line distance from the drone's body to the sound is within 10 m, the drone records the sound. When muted, sound events still fire as usual. [`humanoid.gd` lines 130–155](../godot/characters/human/humanoid/humanoid.gd#L130) · [`patrol_drone_brain.gd` lines 97–103](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L97)

## The three steps of sight

`calculate()` in `drone_sight.gd` combines one frame's distance, view and occlusion into one sight level. On every physics frame with a target, the brain calls it from `_look_for_player()` in `patrol_drone_brain.gd`; the state machine reads the level, and F3 reads the same result. [`patrol_drone_brain.gd` lines 274–286](../godot/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L274) · [`drone_sight.gd` lines 41–57](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L41)

1. **Distance.** Use the straight-line distance from the camera to the player character's body centre. The body centre is the average position of nine points: the head, the chest, the hips, both elbows, both knees and both ankles. The brain queries the light switch state and looks up the table by the player character's movement intent. If it is beyond the suspicion distance for a fully exposed body, it ends early. [`drone_sight.gd` lines 43–53](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L43)
2. **View angle.** `_check_frames()` in `drone_sight.gd` checks point by point whether the player character is in the two zones. `calculate()` calls it after the distance passes. The points are converted to a coordinate system with the camera at the origin, where `-Z` is forward. The suspicion zone's full angles are 80° horizontal and 60° vertical; the comparison takes half of each, that is ±40° and ±30°. The discovery zone's full angles are 48° and 36°, giving ±24° and ±18°. Both zones face forward, and there is a blind spot directly under the body. [`drone_sight.gd` lines 60–71](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L60)
3. **Occlusion.** `_cast_rays()` in `drone_sight.gd` checks whether there is a solid between the camera and a body point. `calculate()` calls it after checking the angles. `PhysicsDirectSpaceState3D.intersect_ray()` queries collisions between the given start and end points and returns the hit information or an empty dictionary. The project excludes the drone's and the player character's collision bodies and skips `Area3D`, so an empty dictionary means this line of sight is clear. The discovery zone is contained in the suspicion zone, so each body point gets only one ray, at most nine per frame. [`drone_sight.gd` lines 74–86](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L74) · [Godot's ray query](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html#class-physicsdirectspacestate3d-method-intersect-ray)

`_decide_level()` in `drone_sight.gd` computes each zone's own exposure ratio, then applies the thresholds. `calculate()` calls it after the ray checks are done, and it decides whether this frame returns Discovered, Suspicious or not seen. Each zone counts only the points that are in that zone's frame and unblocked, always divided by 9. The base distance from the table is multiplied by the square root of each zone's ratio. Discovered is judged first, then Suspicious; each level needs exposed points and a close enough distance. With 4/9 exposed, the threshold is 2/3 of the original. [`drone_sight.gd` lines 89–107](../godot/characters/mechanical/patrol_drone/drone_sight.gd#L89)

### Distance table (base values, metres)

| Action | Lights on (suspicion / discovery) | Lights off (suspicion / discovery) |
|---|---:|---:|
| Standing | 50 / 10 | 25 / 7.5 |
| Walking | 50 / 10 | 25 / 7.5 |
| Running | 50 / 32 | 25 / 25 |

`get_distances()` in `drone_sight_data.gd` picks the cell for the current lights and action. `calculate()` in `drone_sight.gd` calls it at the start, so switching the lights changes the distance table at once, while the view angles stay the same. In the resource `patrol_drone_sight.tres`, `Vector2.x` is the suspicion distance and `Vector2.y` is the discovery distance. The table above holds the original values of the game and of `starter`; the `solution` used for the full demonstration has already changed the lights-on running discovery distance to 40 m. [`drone_sight_data.gd` lines 14–48](../godot/characters/mechanical/patrol_drone/drone_sight_data.gd#L14) · [`patrol_drone_sight.tres` lines 7–14](../godot/characters/mechanical/patrol_drone/patrol_drone_sight.tres#L7)

## Try it once with the lights on and once with them off

While the drone is patrolling, approach it from straight ahead, and stay on the platform at the same height as far as you can. First write down the state you predict, then press F3 to check. Pick similar distances and try standing, walking and running in turn; before changing the lights, let the drone go back to Patrol first. Try standing about 9 m straight ahead: with the lights on it should be Discovered, with the lights off Suspicious. Run once more, and see how the discovery distance changes with the lights off. Move next to a column, show only half of your body, and watch the exposure ratio and the effective distance.

`_unhandled_input()` in `drone_debug_view.gd` receives F3 when Godot dispatches an unhandled key event. That file's `_process()` is called by Godot every rendered frame; when the panel is open it refreshes the text at the top left and the rays. `Drone state` is the current state, `Table (full body)` is the table values, `Exposed` is the exposed point counts of the two zones, and `Suspicion distance` and `Discovery distance` are the distances after the square root is applied. A green line means checked and clear; a red line means blocked. There are no lines for points outside the frame, and beyond the base suspicion distance it shows `Too far`. [`drone_debug_view.gd` lines 62–74, 87–127](../godot/characters/mechanical/patrol_drone/drone_debug_view.gd#L62)

The range shapes are always shown. The blue and purple wireframes draw the suspicion zone and the discovery zone; they are drawn from the table values, out to the full-body distance. The cyan circle is the spread range of this footstep or landing, and it fades out within half a second.

## Do the three exercises in `starter`

The first time, Import `project.godot` first, then run the commands below from `teach/starter/`. Replace `godot` with the Godot executable on your machine. Do them in the order E1, E2, E3, and after finishing each one, run that exercise's check first.

| Exercise | Where to change and what to do | Pass condition |
|---|---|---|
| E1 | `_investigate()` in [`patrol_drone_brain.gd` lines 186–193](starter/characters/mechanical/patrol_drone/patrol_drone_brain.gd#L186). After reaching the suspicious point, start looking around; when done, go back to Patrol. You can look at how `_patrol()` in the same file reuses the look-around logic. | On frame 179 after arriving it is Suspicious, on frame 180 it is Patrol. When a sound is made again at the same position on frame 100, the timing restarts from the second sound. |
| E2 | `_decide_level()` in [`drone_sight.gd` lines 103–109](starter/characters/mechanical/patrol_drone/drone_sight.gd#L103). Fill in the missing Discovered condition in `if false:`. | With the lights on, 8 m straight ahead and fully exposed is Discovered; 8 m but 30° to the left, 12 m straight ahead, and 9 m with most of the body blocked by a column are all Suspicious. |
| E3 | [`patrol_drone_sight.tres` line 11](starter/characters/mechanical/patrol_drone/patrol_drone_sight.tres#L11). Change one cell, and write your prediction before changing it. | Lights on, target running and fully exposed: 36 m straight ahead is Discovered, 45 m is still Suspicious. |

```sh
godot --headless --fixed-fps 60 --path . --script res://tests/check_e1_suspicious_to_patrol.gd
godot --headless --fixed-fps 60 --path . --script res://tests/check_e2_discovered.gd
godot --headless --fixed-fps 60 --path . --script res://tests/check_e3_run_distance.gd
```

`PASS` means an assertion passed; `FAIL` is followed by a failure hint. When all the exercises pass, the three commands print 7, 10 and 6 `PASS` lines respectively, and the exit code is 0. When a `Precondition` assertion fails, first check whether you changed the given logic. Use the headless checks to verify the conditions, values and timing, then explain the three sight decisions to a classmate, fill in the state arrows, and use the light-switch demonstration to explain what your predictions are based on.

## Where the numbers come from

- The comparison of the two zones' angles, the close-contact zone and the hearing tiers comes from MGSV PC 1.15 parameters extracted by the community. The project adopts these two sets of angles, keeps the blind spot directly below, and uses one 10 m range for both footsteps and landings. [Community-extracted `enemy_soldier.csv`](https://raw.githubusercontent.com/PetarBadzhakov/mgsv-datamine/main/datamine/out/enemy_soldier.csv)
- The lights-on running 50 / 32 m, the distance ratios for standing and walking with the lights off, and the 25 m for both levels when running with the lights off come from converting and rounding player tests and secondhand accounts in guides. Player experience is used only as a tuning reference. [Player discussion](https://www.reddit.com/r/metalgearsolid/comments/7cffdp/do_we_know_exactly_how_camouflage_works_mgsv/) · [2017 test record](https://pastebin.com/4vcG4D08)
- The Johnson criteria distinguish the image detail needed for detection and for recognition. The project borrows this idea to set the 50 / 10 m thresholds for lights on and standing, and uses the square root of the area ratio to estimate the visible linear size, forming its own distance formula. [Johnson criteria overview](https://www.mdpi.com/1424-8220/19/15/3313#sec2dot1-sensors-19-03313)
- The approach of checking lines of sight to several points on the body is based on Martin Walsh's talk; the number and placement of the nine points were chosen by this project. [GDC 2014 talk](https://www.gdcvault.com/play/1021236/Modeling-AI-Perception-and-Awareness) · [Walsh's technical chapter](https://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter28_Modeling_Perception_and_Awareness_in_Tom_Clancy%27s_Splinter_Cell_Blacklist.pdf#page=3)

## Limits of the current implementation

Blocking relies only on a short ray forward from the centre of the body. When a temporary obstacle's top is at about `y = 1.87–2.0 m`, the collision box may hit the solid while the path ray skims over the top, and the drone gets stuck in place. The current test route has no such obstacle. For the design and the verified cases, see [the A9 brief and its revisions](../CHANGE-BRIEF.md#L153).
