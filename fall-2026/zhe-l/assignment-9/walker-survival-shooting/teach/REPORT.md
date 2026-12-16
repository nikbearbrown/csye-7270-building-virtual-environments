# Teaching report — the patrol drone's state-machine brain (Assignment 9)

*Translated into English from my Chinese original.*

> Put together by Claude from the brief, TEST-REPORT, the tutorial, the tryout record and the logs, and checked by me. The learner, the learning objectives and the tutorial's explanations are my own.

## 1. Learner, objectives and progression

**Learner:** a classmate who knows GDScript. They can write Godot scripts, use nodes and signals, and know that `_physics_process()` is called once per physics frame. They have not built enemy AI, do not know how to split "seeing" into steps, and have not written ray casts or a state machine.

**Learning objectives** (brief section 3, split into 5 from my three original paragraphs):

| # | After this, the learner can… | Exercise | How it is verified |
|---|---|---|---|
| O1 | Draw the three states Patrol, Suspicious and Discovered, and write the trigger condition on every arrow | E1, E2 | The checks pass only when the conditions are right; "can draw it" needs a person to look |
| O2 | Explain in one sentence the three steps of "was it seen" (distance → angle → cover) and the square root of the exposed ratio | E3 | The check tells whether the changed number is right; "can explain it" needs a person to listen |
| O3 | In the lights-on and lights-off scenarios, predict the state from position and still / walk / run, and use F3 to find which step the prediction got wrong | Tutorial section 4 demonstration, section 6 challenge | Only a person can check this |
| O4 | In starter, complete the conditions for "Suspicious → Patrol" and "switch to Discovered" so the checks pass | E1, E2 | headless |
| O5 | Change one cell of the distance table, predicting the behaviour first and then verifying it | E3 | The check tells whether the change is right; "predict first" needs a person to look |

**Why this order:**
- **First "what was seen", then "what to do".** Tutorial section 2 covers perception first (distance → angle → cover → sight level); section 3 then covers the state machine. Every state-change condition is "this frame's sight level" plus a timer, so without the sight level first, the conditions on the arrows cannot be written.
- **Sight level and state are taught separately.** The sight level answers "how much is seen this frame"; the state answers "what the drone is doing". The lights row of the tryout (see section 3) shows these two are the easiest to confuse.
- **E1 → E2 → E3 is a fixed order.** E1 touches only a timer in the state machine (not perception) and is the smallest; E2 uses the effective discovery distance from section 2; E3 changes one number, but the Discovered condition is the one written in E2, so E3 cannot pass before E2 is done (the check's failure message points back to E2).
- **E3 changes only data, not code.** The distance table is a `Resource` (`patrol_drone_sight.tres`); changing one cell shows the learner how a design value changes behaviour, which fits "predict first, then verify".
- **The exercise projects are the game itself.** Both starter and solution are copies of the whole game project, with the real player character, the real controls and the tablet OS, so the learner practises on what the game really uses (my decision).

## 2. Implementation analysis

### Structure

- **Body and brain are separate.** The drone body `patrol_drone.gd` (`CharacterBody3D`, floating motion mode, fixed at world height y = 2) only carries out intents: fly, turn the body, turn the gun, fire. The brain `patrol_drone_brain.gd` decides the intent every physics frame and hands it to the body (`apply_intent()`). The player character has the same structure, so a test can replace the player's brain with a "driver" and still run the real loop.
- **Perception is one central calculation.** `calculate()` in `drone_sight.gd` works out the sight level in three steps: look up the distance table and measure the distance to the body's centre → `_check_frames()` checks each point against the angles of both zones → `_cast_rays()` checks cover with `PhysicsDirectSpaceState3D.intersect_ray()` (at most 9 rays per frame) → `_decide_level()` shortens both distances by √(exposed points / 9). Adding crouching or clothing later changes only this function.
- **The numbers are in data.** The 6-cell distance table is in `patrol_drone_sight.tres` (`drone_sight_data.gd`); angles, speeds and timers are exported variables.
- **The state machine** is in `_update_state()`: Patrol ⇄ Suspicious → Discovered; Discovered goes back to Suspicious after 10 s of seeing nothing at all; Suspicious, after arriving or being blocked, looks around for 3 s (180 frames) and returns to Patrol, and a new clue restarts the timer. Hearing (`hear_noise()`) only records what was heard and where; whether the state changes is decided in `_update_state()` together with sight, and when the drone both sees and hears on the same frame, sight counts.
- **Randomness only in where shots land.** The spread is a central calculation (pick a body part: head 10%, the rest split evenly; disc radius = distance × 5%, ×1.5 when the shooter walks, ×2 when it runs), using a `RandomNumberGenerator` with a fixed seed, so every run gives the same result. The state machine uses no random numbers.
- **Presentation is separate from state.** The ? / ! icons, the range outlines, the F3 debug view, the muzzle flash, the tracer and the gunshot only read the brain's result. The gunshot is played with `call_deferred()` after the physics step; with audio muted, the test results are exactly the same.

### Measured cost

60 Hz, the design's maximum of 10 drones, once in each of three fresh processes, 60 warm-up frames, 300 timed frames, F3 off (TEST-REPORT section 3):

- Mean brain cost per drone per frame **44.5–45.9 µs**, against a budget of 200 µs: about 23% of the budget.
- 10 drones in one frame: mean **445–459 µs**, p99 **618–675 µs**, against a budget of 2 ms; about 3–4% of a 60 fps frame (16.7 ms).
- The timing includes the body work the brain calls (the firing ray), and an assertion checks that all 9 rays were cast every time, so this is a pessimistic worst case.
- The maximum of a single call sometimes reaches 314–349 µs, above the per-drone budget; it comes from operating-system scheduling and, following the brief's revision, is recorded but not asserted.

### Limits

- **No pathfinding.** The drone flies in a straight line to a suspicious position and counts anything 1 m ahead as arrival; it does not go round a column to find the player. Going round needs a waypoint graph or a navigation mesh first (future work).
- **Obstacles with tops at about 1.87–2.0 m can make it stick**, because the blocking ray is cast only from the body's centre (DEBUGGING item 4); the fix would use `test_move()`; not fixed.
- **One drone per scene**, with the budget set for 10; slowing distant drones down or handling a large map is not done yet.
- Lights off changes only the distances, not the view angles; bullets do no damage; the rotors and the red light do not move.
- The test map is a copy of the subway map, not a real level; the same brain will be used unchanged in the real game later.

## 3. Predicted challenges and what was seen

**What the tryout was:** on 2026-12-16 a real person (anonymous) worked from the tutorial draft: they ran the three exercise checks on starter and solution; in a temporary copy, they planted one error at a time and watched how the checks reacted; and they did the lights-on / lights-off comparison from section 4. I wrote up the record from their account in `teach/TUTORIAL-TRIAL.md`, and the tutorial was changed in 6 places because of it (draft `TUTORIAL-DRAFT.md`, final `TUTORIAL.md`).
**Walking through the tutorial from a fresh clone:** [to be filled in: after tagging and cloning]

| Challenge predicted by the brief | What the tryout showed | What the tutorial changed because of it |
|---|---|---|
| 1. Reading the view angle as one side | With the full angle used as the one-side limit, the sight test reports 10 R2 failures (e.g. "41° outside the suspicion zone") | Full angle, one-side limit and boundary examples in one table, plus a 30° question |
| 2. Mixing up the two distances | With the Discovered branch using the suspicion distance, E2 gives 8 PASS, 2 FAIL: 12 m and 9 m beside the column both wrongly become Discovered | Sight level and state taught separately; stress that Discovered uses the effective discovery distance, and that standing still does not build up to Discovered over time |
| 3. Leaving out the √ | With both zones multiplied by the ratio directly, two R4 value assertions fail (22.2 m instead of 33.3 m at 4/9) | One worked example comparing the actual distance, the table value, both zones' exposed ratios and the effective distances, matched to the F3 fields |
| 4. Timer not reset | With a second sound at the same place keeping the old timer, E1 gives 6 PASS, 1 FAIL | Two timelines (one sound only / a second sound at the same place), counted from the arrival frame t=0 |
| (Not predicted) the state before and after switching the lights | Discovered with the lights on, then lights off: the sight level drops to Suspicious, the state stays Discovered | Every comparison round starts from Patrol, two ways to get back to Patrol are given, and the switch's real position is marked |
| (Not predicted) E3's answer too obvious | The draft's text gave the reference answer's number; set to 50 m, 45 m also wrongly becomes Discovered, E3 5 PASS, 1 FAIL | Write the before / after predictions for 36 m and 45 m first, then choose the number; the reference answer removed from the text |

**What can and cannot be claimed:**
- The errors in the first 4 rows were **planted on purpose** during the tryout, so they show that "every predicted mistake is caught by a check, and the failure message points to where it is"; they **do not show** that learners make these mistakes themselves. Whether learners really fall into these 4 traps is still a **prediction**.
- Row 5 was **really observed** in the tryout: readers easily treat "how much is seen this frame" and "what the drone is doing" as the same thing. The brief did not predict this.
- The "can draw it, can explain it, predicts first" parts of O1, O2, O3 and O5 cannot be verified by the checks. The tryout record has no results for them, so the tutorial's effect on these parts is also marked as a **prediction**.
