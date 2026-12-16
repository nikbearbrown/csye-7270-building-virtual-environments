# The patrol drone's state-machine brain: exercises

There are two separate Godot projects here:

| Folder | What it is |
|---|---|
| `starter/` | The exercise project. Three places are left for you to write (E1, E2, E3); until you do, none of the three checks passes. |
| `solution/` | The answer project. All three places are done and all three checks pass. **Do the exercises yourself before you look.** |

Both projects are copies of the whole game project: the real player character (with the tablet OS), the real drone and a copy of the subway map. You only need the files named below; you do not have to open the rest of the game. The parts the exercises do not use keep their original Chinese comments and text: the tablet OS and its apps (file system, This PC, memo, Locke signal analyzer) with their tests and debug scenes, the subway-base scenes, the V-key vsync toggle, the hand-written tablet screen shader and the zh_CN columns of the translation tables. The drone, the drone test map, the player character's body and brain, the lights, the drone tests and the three checks are in English.

Tutorial: [`TUTORIAL.md`](TUTORIAL.md)

## What you need

- **Godot 4.7.2** (the standard build; .NET is not needed). In the commands below, replace `godot` with the path to the Godot executable on your machine.
- The first time you use a project, import it once: open this folder's `project.godot` in Godot, or run this in the folder:

  ```
  godot --headless --path . --import
  ```

## Play it first

1. Open `starter/project.godot` in the Godot editor.
2. Open `res://maps/drone_test/drone_test_layout.tscn` and press **F6** (run the current scene).
3. The player character spawns in the right-hand tunnel at the south end. Walk north and up the stairs to the platform; the drone patrols there.

| Key | What it does |
|---|---|
| WASD | Walk |
| Shift | Run |
| Space | Jump |
| Right mouse button | Aim |
| Tab | Tablet |
| F | Interact (the light switch is on a column on the central platform; with the lights off the drone sees less far) |
| F3 | The drone's debug view: the state name, this frame's suspicion and discovery distances, the 9 rays, the exposed fraction |

The drone's bullets do no damage yet; the player character cannot die.

Note: in the starter the drone cannot "discover" you yet, and after reaching the suspicious position it never returns to patrol. Those are the places you fill in.

## Order: E1 → E2 → E3

Always do them in this order. E3 checks whether the drone can "discover" the player character, and the condition for "discovered" is the one you write in E2. So until E2 is done, E3's check cannot pass however right your E3 change is (its failure message tells you to go back to E2 first).

### E1: from "suspicious" back to "patrol"

- **File:** `characters/mechanical/patrol_drone/patrol_drone_brain.gd`, function `_investigate()`.
- **What it does now:** after flying to the last suspicious position, the drone hovers there forever.
- **What to write:** on the frame it arrives (or is blocked ahead), it stops and looks around for 3 seconds; while looking around it does not fly forward, it only swings left and right; when the 3 seconds are over and it has seen or heard nothing in that time, it returns to patrol. The [Exercise E1] comment in the function lists the ready-made functions you can use.
- **Check:**

  ```
  godot --headless --fixed-fps 60 --path . --script res://tests/check_e1_suspicious_to_patrol.gd
  ```

- **To pass:** on frame 179 after arriving it is still suspicious, on frame 180 it is patrolling; when it hears a sound again halfway through looking around, it counts 3 seconds again from that new sound.

### E2: switching to "discovered"

- **File:** `characters/mechanical/patrol_drone/drone_sight.gd`, function `_decide_level()`.
- **What it does now:** the drone never "discovers" the player character; at most it is "suspicious".
- **What to write:** replace the `false` in `if false:` with the condition for "discovered": the player character has exposed points in the discovery zone's frame, and their distance is no more than this time's real discovery distance. The [Exercise E2] comment in the function lists the variables you can use.
- **Check:**

  ```
  godot --headless --fixed-fps 60 --path . --script res://tests/check_e2_discovered.gd
  ```

- **To pass:** 8 m straight ahead, fully exposed, is discovered; 8 m but 30 degrees to the left (outside the discovery zone's frame), 12 m straight ahead (beyond the discovery distance), and 9 m with most of the body behind a column (the discovery distance shrinks with the exposed fraction) are all only suspicious.

### E3: changing the distance table

- **The task:** make the drone recognise the player character running with the lights on at **36 m**, but not yet at **45 m**, where it stays only suspicious.
- **File:** `characters/mechanical/patrol_drone/patrol_drone_sight.tres` (the drone's distance table). You can change it in Godot's Inspector or in a text editor. Each cell is `Vector2(suspicion distance, discovery distance)`, in metres.
- **Change only one cell.** Before you change it, write down how you predict the drone's behaviour will change; then run the check and see whether it matches what you thought.
- **Check:**

  ```
  godot --headless --fixed-fps 60 --path . --script res://tests/check_e3_run_distance.gd
  ```

- **To pass:** with the lights on, the player character running and fully exposed, 36 m straight ahead is discovered and 45 m is suspicious.

## Reading a check's output

- One line per assertion: after `PASS` comes what was checked; after `FAIL` comes the failure message, which tells you where the mistake may be.
- The last line is the total, for example `check_e1: 7 PASS, 0 FAIL`. The exit code is 0 when everything passes and 1 when anything fails.
- The lines that start with "Precondition" check the code you were given, not the part you write. If a precondition fails, you changed something outside the exercise.
- The checks run with `--fixed-fps 60`: exactly 60 physics frames per second, so "3 seconds" is always frame 180 and every run gives the same result.

`tests/test_drone_brain.gd` is the game's own full test, not an exercise check. In the starter 10 of its assertions fail; after all three exercises two still fail, because it expects the values from before the distance table was changed. `tests/cost_drone_brains.gd` is the script that measures CPU cost, and it is not an exercise check either: in the starter its "worst case holds" assertion fails, because without E2 the drones cannot recognise the player character, all 10 fly over while suspicious, and once they are close part of the player character's points leave the frame, so not every call casts all 9 rays; once E2 is done it passes. While doing the exercises, look only at the three checks above.

## Licence

`teach/` as a whole is under the MIT License (see [`LICENSE`](LICENSE)): you may freely use, modify and reuse the code, scenes, tests and documents in your own projects, as long as you keep the copyright notice and the licence text. The two items below are exceptions:

- **The player character model** (`assets/characters/main_character/`): copyright belongs to me; it may be used only in these exercises and not taken elsewhere.
- For the sources and licences of the other assets, see the `ATTRIBUTION.md` / `LICENSE` file in each folder.
