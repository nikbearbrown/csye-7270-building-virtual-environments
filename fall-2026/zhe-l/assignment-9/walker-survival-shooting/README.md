# walker-survival-shooting — Assignment 9

*Translated into English from my Chinese original.*

A third-person 3D extraction shooter: the player character lives in a subway base, carries a rugged military tablet, goes out to fight monsters, and extracts. Assignment 9 adds the game's first enemy: a patrol drone controlled by a hand-written **finite-state-machine brain** (Patrol → Suspicious → Discovered), which decides whether it sees the player in three steps: distance → view angle → ray-cast cover. It is then turned into a teaching package: starter / solution exercise projects, three exercises with headless checks, a tutorial, a debugging guide and a report.

## Start point and versions

- **Start point:** my working project after Assignment 7, plus the Assignment 9 drone (course-repo commit `4c23c9e8`). Only the drone-related parts are translated. The tablet OS and its apps, the file system, the memo, Locke, their tests and debug scenes, the subway-base scenes, the vsync toggle, the hand-written shader and the `zh_CN` translation columns **keep their original Chinese**, because they are unrelated to this assignment (my decision). Those tests print Chinese, so their logs are not uploaded.
- **Godot:** 4.7.2-stable (Windows), renderer **Forward+**, D3D12, Jolt physics.
- **Claude Code:** Claude Opus 5.5.

## How to run

1. Open `godot/project.godot` in Godot 4.7.2, after importing once: `godot --headless --path godot --import`. On a fresh clone the first import reports errors about the `.translation` files (they are exactly what this import generates); a second import is clean.
2. Open `res://maps/drone_test/drone_test_layout.tscn` and press **F6** (run current scene). The player character starts in the right-hand tunnel on the south side; walk north and up the stairs to the platform, where the drone patrols.
3. The main scene `base.tscn` (F5) is the subway base; it has no drone.

**Controls:** WASD walk, Shift run, Space jump, right mouse button aim, Tab take out / switch / put away the tablet, F interact (the light switch is on a column of the central platform), V toggle vsync (debug key).

**Debug view:** press **F3** to toggle it. Top left of the screen, in English: the state name, the distance to the player, this cell of the distance table, how many points each zone sees, and the formulas of the two effective distances. The 9 rays are green = visible, red = blocked; points outside the view are not drawn. The blue and purple cone outlines (suspicion zone, discovery zone) and the cyan sound rings are always shown and are not part of F3.

**Two scenarios:** lights on and lights off (press F at the light switch). With the lights off the room is darker and the drone sees less far (the other column of the distance table).

## How to run the tests

Every check goes through `scripts/run-test.sh <check file> <fps|realtime> [timeout]`: always headless, with a timeout and a fixed frame rate. The log goes to `logs/<project folder>_<check>_<mode>.log`, and a `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` counts as a failure. `GODOT_PROJECT` picks the project (default `godot`).

```bash
./scripts/run-test.sh test_drone_brain.gd 60                 # drone behaviour: 51 PASS
./scripts/run-test.sh cost_drone_brains.gd 60 300            # cost: 6 PASS (the assignment asks for three fresh processes)
./scripts/run-test.sh a3_asset_check.gd 60                   # earlier tests: 55 PASS
./scripts/run-test.sh screen_glow_check.gd 60                # 29 PASS
./scripts/run-test.sh test_landing_dust_config.gd 60         # 157
./scripts/run-test.sh test_landing_dust_events.gd 60         # 27
./scripts/run-test.sh test_light_dust_config.gd 60           # 110
./scripts/run-test.sh test_light_dust_state.gd 60            # 41
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh check_e1_suspicious_to_patrol.gd 60   # 5 PASS, 2 FAIL (meant to fail)
GODOT_PROJECT=teach/solution ./scripts/run-test.sh check_e1_suspicious_to_patrol.gd 60   # 7 PASS
```

E2 (`check_e2_discovered.gd`) and E3 (`check_e3_run_distance.gd`) are run the same way on starter and on solution. All results are in [`TEST-REPORT.md`](TEST-REPORT.md).

## What this assignment added

- **The drone:** `godot/characters/mechanical/patrol_drone/`. Body `patrol_drone.gd`, brain `patrol_drone_brain.gd` (the state machine), central sight calculation `drone_sight.gd`, distance table `patrol_drone_sight.tres`, the icons above it, the range outlines, the F3 debug view `drone_debug_view.gd`, the muzzle flash and tracer, the gunshot. Model: `godot/assets/characters/patrol_drone/patrol_drone.glb`.
- **The player character:** 9 ray points on the body (`BoneAttachment3D`) and sound events for footsteps and landing (notifications only; movement is unchanged).
- **Test map:** `godot/maps/drone_test/drone_test_layout.tscn`, a copy of the subway map: 36 ceiling lights and a switch, the playable player character, 4 patrol points, one drone.
- **Input:** F3 (`toggle_debug_view`).
- **Tests:** `godot/tests/test_drone_brain.gd`, `godot/tests/cost_drone_brains.gd`.
- **Teaching:** `teach/starter/`, `teach/solution/` (each opens on its own), [`teach/README.md`](teach/README.md), [`teach/TUTORIAL.md`](teach/TUTORIAL.md), [`teach/TUTORIAL-DRAFT.md`](teach/TUTORIAL-DRAFT.md), [`teach/TUTORIAL-TRIAL.md`](teach/TUTORIAL-TRIAL.md), [`teach/DEBUGGING.md`](teach/DEBUGGING.md), [`teach/REPORT.md`](teach/REPORT.md), [`teach/LICENSE`](teach/LICENSE) (MIT, except the player model and third-party assets).
- **Records:** [`CHANGE-BRIEF.md`](CHANGE-BRIEF.md), [`CLAUDE.md`](CLAUDE.md), [`TEST-REPORT.md`](TEST-REPORT.md), [`SOURCES.md`](SOURCES.md), [`../FRICTIONAL.md`](../FRICTIONAL.md), and Step 1's [`prompt-1.txt`](prompt-1.txt) and [`session-1-excerpt.md`](session-1-excerpt.md).

## Known limitations

- The drone does not find paths: it flies in a straight line and counts anything 1 m ahead as arrival; it does not go round.
- An obstacle whose top is at about 1.87–2.0 m can make the drone stick; nothing on the current route is at that height (`teach/DEBUGGING.md` item 4).
- Bullets do no damage and the player cannot die. The rotors do not spin and the red light does not blink.
- One drone per scene; the budget is set for 10.
- Lights off changes only the distances, not the view angles.

## Explainer film

- **Link:** https://youtu.be/RZ9CFrza6XE
- **File:** `claude-liam-walker-survival-shooting-a9-drone-fsm.mp4`, 3840 × 2160, 30 fps, 10 min 24 s
- **SHA-256:** `f95a5b86fe60125b4c484581052d8c3680a66abd7283b557a7cfdefdaa046906`
- **Game-source revision shown:** course-repo commit `4c23c9e8` (docs as of `9b932c78`; nothing under `godot/`, `teach/starter`, `teach/solution` or `scripts/` changed between the two).
- **How the footage was made:** the gameplay is Movie Maker footage recorded from an isolated copy of `4c23c9e8` with scripted input (keyboard and mouse events), labelled as scripted input in the film; the game was not changed. Terminal output comes from real runs.
