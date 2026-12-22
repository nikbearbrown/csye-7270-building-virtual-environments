# REPORT — teaching a behaviour tree with the great wolf

Zhefan Zhang (zhefan-z) · CSYE 7270 Assignment 9 · drafted by claude.ai from my brief, the logs and my records; my decisions throughout.

## 1. The learner, the objectives, and why this order

**The learner** writes GDScript and has used `_physics_process` and signals, but has never written game AI. They know from playing games what "the boss winds up before it attacks" looks like, but not how to code priorities between behaviours.

**Objectives** (from `CHANGE-BRIEF.md`; drafted by claude.ai from my choices and accepted by me). After the tutorial, the learner can:

1. write a **Sequence** that runs its children in order, stops at the first FAILURE, and returns RUNNING while a child is still running (exercise 1, `ex1_sequence.gd`);
2. write a **Selector** that tries its children in priority order and returns the first that does not fail (exercise 2, `ex2_selector.gd`);
3. write a **condition** that reads the blackboard (distance and line of sight) without changing the game (exercise 3, `ex3_condition.gd`);
4. explain why an **interrupt must reset** the running branch (the challenge; no check).

**Why this order.** The Sequence comes first because RUNNING is the idea everything else depends on, and the boss's attack (wind-up, lunge, recover) is a Sequence the learner can watch. The Selector comes second because priority only makes sense once there are branches that last several frames. The condition comes third because it is the smallest piece of code but needs both earlier ideas to be seen working (the boss must reach its wind-up to show that it ignores you behind the rock). The interrupt comes last, as a challenge, because it is the one idea that needs a Sequence and a Selector working together, and because no check can show that someone understands *why*.

**Isolation.** Each check depends only on the learner's earlier steps: ex1 runs the attack branch alone; ex2 replaces the condition with a distance-only stand-in; with only ex1 solved, ex1 passes; with ex1 and ex2, ex2 passes too.

## 2. Implementation analysis

**Architecture** (`walker-magic-zhefan/features/ai/bt/`, `features/boss/`):

- `BTNode` with SUCCESS, FAILURE and RUNNING; `tick()` records the result and calls `_tick()`, which each node implements.
- `Sequence` and `Selector` remember a RUNNING child. The Selector resets the child it leaves, so an interrupted branch starts again from its first step.
- Condition and action leaves. Conditions only read the blackboard; actions write only the boss's own state.
- A **blackboard** filled once per tick by the boss's sensing step (`_sense()`): distance, line of sight by a ray, whether it was hit (set by `take_damage()` as a pending flag), whether it is armoured.
- The tree is ticked **once per physics tick** (60 Hz), so tick counts do not depend on the frame rate.
- The great wolf's **AnimationPlayer** is the only writer of its keyed properties (the Assignment 7 authority rule, checked by `test_boss_structure.gd`).
- The **debug view** (F3) shows the active path, the current leaf, the 160 px circle, the line-of-sight ray (red when blocked) and ARMOURED.

**The tree** (final, `great_wolf_tree.gd`): Dead? → Die; Hit while telegraphing and not armoured? → Stagger; in range and visible and lunge ready? → Telegraph → Lunge → Recover; was hit? → Chase; player visible? → Pause → Chase (because the attack branch is checked first, it is reached when the player is beyond range, or in range but not yet hittable again: after a lunge hits, the player's 60 ticks of invulnerability outlast the rest of the lunge and the 40-tick recover, so the boss pauses about 8 ticks before its next wind-up); Patrol.

**Evidence** (all in `TEST-REPORT.md`): rules R1–R8 in `test_boss_rules.gd`, 36 assertions, identical at 30, 60 and 144 fps; six mutations planted and each caught (Sequence forgets its running child: 7 failures; Selector does not reset: 1; line of sight ignores the rock: 3; tree on `_process`: 5; no chase after a hit: 8 at each rate; armour never set: 4 at each rate); the 35 earlier test runs unchanged after every step.

**Measured cost.** 4 great wolves, the Assignment 6 method (60 warm-up and 300 timed frames, three fresh processes, `--fixed-fps 60`, debug view off), on an AMD Ryzen 9 8945HX, Godot 4.7.2 headless. On the **final game** (re-measured 2026-12-12, after the chase and the armour, `logs/cost-boss-final_run{1,2,3}.log`): **31.2–37.4 µs per wolf per frame** against the room without wolves, inside the 50 µs budget in all three runs; 85–89 µs against the empty scene, which also charges the room and player to the wolves. Before the chase and the armour (`fb91e36`) it was 30.1–32.4 µs. The runs disagree with each other by more than their 2 SE, and the room without wolves alone drifted from 203 to 221 µs between runs, so the 1–7 µs rise cannot be separated from machine noise. The figure is the whole wolf (movement, animation, the ray, the hitbox), not only the tree. The cost load casts no fireball, so the armour flag's read is included but the stagger and the gold wind-up were not exercised.

**Limits.**

- A still player far away, casting on every cooldown, kills the boss during its gold wind-up (DEAD@242), 14 ticks before its armoured lunge would start. The tree acts as specified; the gap is in the numbers (10 HP against the fireball's damage rate), left for the final project.
- Both wolves slide across the floor on one run frame; a run cycle is planned for the final project.
- The rock blocks only sight; the player and fireballs pass through it.
- The greybox tree in `teach/` has no chase and no armour, on purpose: they are the "going further" part of the challenge.
- The cost load does not exercise the stagger or the gold wind-up (no fireball is cast).

## 3. Predicted learner challenges against what happened

The tryout (`teach/TRYOUT-2026-12-09.md`): my roommate, who programs, worked exercise 1 from the starter on 2026-12-09 using only the tutorial, with no help, and passed (`4 checks / 0 failures`) in about 30 minutes, running the check twice. The fresh-clone walkthrough (`teach/WALKTHROUGH-2026-12-09.md`) was done twice by Claude Code following the tutorial word for word.

| Predicted (CHANGE-BRIEF) | What the tryout and the walkthrough showed |
|---|---|
| 1. Treating RUNNING like SUCCESS, so a Sequence moves on before the wind-up has finished | **Partly seen.** The learner said they were slowed by GDScript syntax and the nodes' return values. They then explained RUNNING correctly in their own words, including why the running child must be remembered. |
| 2. Getting the Selector's priority order backwards | **Not tested:** the tryout covered exercise 1 only. The learner's explanation afterwards ("further left is higher priority … if Patrol were first, the attack would never get a turn") suggests they understood it, but they did not write a Selector. |
| 3. Writing the condition to change state | **Not tested** (exercise 3 was not attempted). Their explanation of why a condition only reads was right. |

**Not predicted, and found:**

- **My own tutorial confused the learner** (tryout): in section 3, my sentence said a forgetful Sequence restarts the wind-up every frame, and a note after it said what actually happens (a full wind-up, a 1-frame lunge, then a restart). Changed: one sentence that says what happens.
- **Editing the Godot path felt risky** (tryout). Changed: a before/after example, and "leave it if the checks already run".
- **The `{...}` after a failure message was confusing** (tryout); the English sentence before it helped. Changed: a short "How to read a check's output" part.
- **The clone breaks on Windows before the tutorial starts** (walkthrough): long file names elsewhere in the course repository. Changed: step 0, `core.longpaths`.
- **The challenge could not be done as first written** (walkthrough): it asked the learner to remove a reset line their Selector never had. Changed: the challenge asks them to add the reset.
- **A trap the checks do not catch** (walkthrough, measured): a Sequence `reset()` written without calling `super()` leaves the wind-up's timer running, and all three checks still pass. Not yet in the tutorial.

**What the checks prove and what they do not.** A passing check proves the learner's code makes the boss behave as the check asserts in those scenarios. It does not prove they understood; the tryout's explanations are the only evidence of that, for one learner and one exercise. Objective 4 is supported only by that learner's explanation, not by any check.
