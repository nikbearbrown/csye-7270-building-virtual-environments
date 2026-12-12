# CHANGE-BRIEF — Assignment 9: a behaviour tree for the great wolf

Zhefan Zhang (zhefan-z) · 2026-12-08 · game `walker-magic-zhefan`, from Assignment 7 at `840b501`

**Authorship.** The technique, the boss, its numbers and the scenarios are my choices. claude.ai drafted this brief from them, including the learning objectives and the exercise plan, and I accepted them; if I rewrite the objectives in my own words, that goes in a dated revision below.

This is the first piece of my Assignment 8 pitch (*The Little Flame Witch*): the great-wolf boss, its brain written as a behaviour tree. The small wolves keep their Assignment 7 state machine; nothing about them changes.

## The technique

A **behaviour tree** written from scratch in GDScript (Godot has none built in): a tree of nodes ticked from the root once per decision, where each node returns SUCCESS, FAILURE or RUNNING. Composite nodes (Sequence, Selector) decide which child runs; leaf nodes are conditions (is the player in range?) and actions (telegraph, lunge, stagger). It is worth teaching because it is how most action games organise an enemy with several behaviours and priorities, and because the RUNNING status (an action that takes many frames) is where people go wrong.

**Where it does real work:** the great wolf, the boss of a new boss room (level 2 in my GDD). Level 1 still ends exactly as before (the WIN screen at the exit); from that screen, Enter loads the boss room. The tree replaces nothing that exists; it is the boss's whole decision-making. The boss is the Assignment 2 wolf sprite at twice the size, with 10 HP and a lunge that costs the player 2 HP (my Assignment 2 decisions).

**The tree:**

```
Selector (root, priority order)
├── Sequence: Dead?            → Die
├── Sequence: Hit while telegraphing? → Stagger
├── Sequence: Player in lunge range and visible?, Lunge ready? → Telegraph → Lunge → Recover
├── Sequence: Player visible?  → Approach
└── Patrol
```

## The learner

A Godot programmer who can write GDScript and has used signals and `_physics_process`, but has never written game AI or a behaviour tree. They have played action games with bosses, so they know what "the boss winds up before it attacks" looks like, but not how to code priorities between behaviours.

## Learning objectives

After the tutorial, the learner can:

1. **write a Sequence** that runs its children in order, stops at the first FAILURE, and returns RUNNING while a child is still running → Exercise 1, check `ex1_sequence.gd`;
2. **write a Selector** that tries its children in priority order and returns the first that does not fail → Exercise 2, check `ex2_selector.gd`;
3. **write a condition leaf** that reads the blackboard (distance and line of sight) without changing the game → Exercise 3, check `ex3_condition.gd`;
4. **explain why an interrupt has to reset a running branch**, so the boss does not resume a lunge it was knocked out of → the challenge, and the tryout.

## Implementation specification

**Observable rules** (60 Hz physics, one tree tick per physics tick):

- **R1** When the player is within 160 px and in line of sight, the boss starts TELEGRAPH within one decision tick.
- **R2** TELEGRAPH lasts 45 ticks (0.75 s; the small wolf's growl is 31), then LUNGE starts on the next tick and lasts 24 ticks.
- **R3** A fireball hit during TELEGRAPH switches the boss to STAGGER on the hit tick; that cycle's LUNGE never starts.
- **R4** A hit during LUNGE costs HP but does not cancel the lunge.
- **R5** After LUNGE comes RECOVER for 40 ticks, and no new TELEGRAPH starts until it ends. STAGGER lasts 40 ticks too.
- **R6** When the player is visible but beyond the lunge range, the boss approaches; when the player is not visible (behind the rock in scenario 2), it patrols.
- **R7** Each fireball costs the boss 1 HP; at 0 HP (after 10 hits) it dies, whatever it was doing.

**Readability** (the instructor's Assignment 8 note: the warning, lunge and interruption must read at normal speed with the sound off): during TELEGRAPH the boss's eyes glow and a warning line shows the lunge's path; STAGGER has its own pose and a brief flash.

**Scenarios:** (1) the flat boss room; (2) the same room with a rock that blocks line of sight.

**Boundaries:** player movement, collision, input, the game-state authority from Assignment 7 (one AnimationPlayer per sprite, played only by the state code), the small wolves, level 1, earlier effects and animations, and every earlier test stay unchanged. The tree reads game state through a blackboard and writes only the boss's own state.

**Debug view:** an input action (`debug_ai`, F3) toggles a view showing the active path through the tree, the current leaf above the boss, the lunge-range circle and the line-of-sight ray.

**Evidence split:**

| Rule | Evidence |
|---|---|
| R1–R7 | Headless tests through the real loop: the player driven by `Input.parse_input_event`, a fireball cast at a chosen tick, seeded `RandomNumberGenerator`, fixed 30/60/144 fps; never calling the tree's tick directly |
| Readability | My eyes, at normal speed with the sound off |
| Debug view shows the decision the tests assert | My eyes, toggled in play |

**Budget:** at most 4 agents running a tree (the boss now; up to 3 more later), at 60 fps: **at most 0.05 ms of CPU per agent per frame**, measured with the Assignment 6 cost method (empty-scene baseline, 60 warm-up frames, 300 timed frames, three fresh processes, `--fixed-fps 60`, debug view off).

## Exercise plan

The starter and solution are greybox projects under `teach/`: a box for the boss, a capsule for the player, a block for the rock, the tree library, and one scene per scenario.

| Exercise | Starter provides | Learner writes | Check asserts | Typical wrong answer → message |
|---|---|---|---|---|
| 1 Sequence | The tree, all leaves, a Sequence whose `tick()` returns SUCCESS | `Sequence.tick()` | With the player in range, the boss enters TELEGRAPH, then LUNGE, then RECOVER, in order | Restarting from child 0 every tick → "TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING" |
| 2 Selector | A working Sequence, a Selector that returns FAILURE | `Selector.tick()` | A hit during TELEGRAPH leads to STAGGER; with nobody in sight the boss patrols | Ticking every child → "the boss patrolled and telegraphed in one tick: your Selector must stop at the first child that does not fail" |
| 3 Condition | A working tree, `PlayerInRange` returning false | `PlayerInRange.tick()` using distance and a line-of-sight ray | In scenario 1 the boss telegraphs; in scenario 2, behind the rock, it does not | Distance only → "the boss telegraphed through the rock: check line of sight, not only distance" |

**Challenge** (no check): make the stagger interrupt reset the lunge branch, and explain what goes wrong if it does not.

## Predicted learner challenges

1. Treating RUNNING like SUCCESS, so a Sequence moves on before the telegraph has finished.
2. Getting the Selector's priority order backwards, so patrol wins over attacking.
3. Writing the condition to change state (for example, setting the boss's target) instead of only reading.

## Predicted implementation failures

| Failure | Check that would catch it |
|---|---|
| A Sequence that forgets its running child, so TELEGRAPH restarts every tick and never ends | R2's tick count |
| The stagger interrupt does not reset the running lunge branch, so the lunge resumes after the stagger | R3: no LUNGE in that cycle |
| The tree ticks on `_process` instead of the physics tick, so tick counts change with the frame rate | R2 and R5 at 30, 60 and 144 fps |
| The line-of-sight ray hits the boss's own collider and never sees the player | R1 in scenario 1 |
| The debug view keeps drawing when off and costs time | the cost run with the view off, against the budget |

## Short answers

1. **Built into Godot?** No. Godot 4 has no behaviour tree; I write the nodes myself.
2. **Which clock?** The physics tick: one tree tick per 60 Hz physics frame, so a 4-agent cost is about four tree ticks per frame, measured against the 0.05 ms budget.
3. **Deterministic enough to test?** A fixed frame rate, fixed spawn positions, input driven by script, and one seeded `RandomNumberGenerator` (the only randomness: a short idle pause before each approach).
4. **Headless versus learner?** Objectives 1–3 are verified by the checks; objective 4 (explaining why an interrupt resets a branch) only a real learner can show.

## Revision 2026-12-08 — after my first playtest

**What I saw.** In the boss room I could stand far away and hit the great wolf with fireball after fireball: it only reacts inside 160 px, and a fireball flies much farther, so the fight had no threat. I also saw that both the small wolves and the great wolf slide across the floor on one run frame.

**Change (mine): the great wolf chases.** R1–R5 and R7 stay as they are. R6 is replaced, and R8 is new:

- **R6 (revised)** When the player is visible but beyond 160 px, the boss waits a short seeded pause (the only randomness) and then **chases** at a fast run until the player is within 160 px, where R1 takes over. When the player is not visible and the boss has not been hit, it patrols.
- **R8 (new)** A fireball hit while the boss is patrolling, pausing or chasing makes it chase **at once**, toward the player, even without line of sight, until the player is within 160 px and visible (R1) or 180 ticks pass without that (then it patrols again).

Its evidence is the same headless rules test, with R6 and R8 assertions at 30, 60 and 144.

**Not changed now (mine): the run animation.** Giving the wolves a run cycle would change the small wolf, which this assignment keeps fixed, and is not part of the technique. Both wolves keep sliding on one frame in this assignment; a run cycle for both is planned for the final project and listed as a known limitation.

## Revision 2026-12-08 (evening) — the stagger lock

**What was found.** Claude Code's R8 test showed that a player who casts on every cooldown (21 ticks, shorter than the 45-tick telegraph) staggers every telegraph and wins without moving: the great wolf died without ever lunging.

**Change (mine): interrupt once, then dodge.** R3 is revised:

- **R3 (revised)** A fireball hit during TELEGRAPH switches the boss to STAGGER on the hit tick, and that cycle's LUNGE never starts. **The next TELEGRAPH after a stagger cannot be staggered**: its warning line and eye glow turn gold instead of red, a hit still costs 1 HP, and the LUNGE follows after its 45 ticks. After that armoured cycle (LUNGE and RECOVER), the next TELEGRAPH can be staggered again.

So the player interrupts the first telegraph and has to read the gold one and jump away. Evidence: the rules test, at 30, 60 and 144, including a still player casting on every cooldown who must now be lunged.
