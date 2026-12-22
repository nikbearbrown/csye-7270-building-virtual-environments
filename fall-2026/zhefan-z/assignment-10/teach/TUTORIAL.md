# Teach the great wolf to think: a behaviour tree from scratch

**Who this is for:** you can write GDScript and have used `_physics_process` and signals, but you have never written game AI.
**What you will build:** the decision-making of a boss: a box that patrols, winds up an attack when you come close, lunges, and can be knocked out of its wind-up.
**Time:** about an hour for the three exercises.

> **Authorship.** The explanations in this tutorial are mine, written in Chinese and translated into English by claude.ai; one sentence in section 3 was rewritten by me after the tryout (see `TRYOUT-2026-12-09.md`). The commands, file names, the diagram and the "what the check prints" lines were added by claude.ai from the project and its logs, and checked by Claude Code against the starter.

---

## 1. What a behaviour tree is

A behaviour tree is an AI control structure that organises an agent's decisions into a tree of tasks and actions by **level and priority**. It breaks a complicated behaviour into small reusable nodes, which are evaluated **from the top down** and run.

A state machine (FSM), like the one that drives the small wolf in this game, jumps between a fixed set of states through explicit transition conditions. When the states and the arrows between them multiply, a state machine easily turns into a "spider's web". A behaviour tree is better at combining conditions, falling back by priority, and reusing sub-behaviours.

The tree is **ticked** once per physics frame (60 times a second); in this tutorial a "frame" and a "tick" mean the same thing. Every node, when it is ticked, answers with one of three results:

| Result | Meaning |
|---|---|
| `SUCCESS` | done, and it worked |
| `FAILURE` | done, and it did not work (or the condition is false) |
| `RUNNING` | not finished yet: tick me again next frame |

The tree you will complete in this tutorial (the starter's boss):

```mermaid
flowchart TD
    R["Selector (root)"] --> D["Sequence: Dead? → Die"]
    R --> S["Sequence: Hit while telegraphing? → Stagger"]
    R --> A["Sequence: PlayerInRange? → Telegraph → Lunge → Recover"]
    R --> P["Patrol"]
```

The root is a **Selector**, so the children are tried left to right, highest priority first. The attack is a **Sequence**, so its steps happen in order. `PlayerInRange?` is a **condition**.

---

## 2. Getting started

0. **On Windows, before cloning:** run `git config --global core.longpaths true`. The course repository has some very long file names, and without this the clone prints `Filename too long` errors and leaves those files out, including part of this assignment.
1. Open Godot 4.7 and import `teach/starter/project.godot`. Let it import once.
2. Press F5. The boss (the box) stands still: that is expected, because three pieces of its brain are stubs. You will write them.
3. All commands below are run from the `assignment-9` folder in Git Bash.
4. `scripts/run-test.sh` has the path to Godot on my machine on its `GODOT=` line (line 6). If the checks already run on your computer, leave it. Otherwise change only the path between the quotes to where your Godot 4.7 **console** executable is, written the Git Bash way (`/c/...` for `C:\...`, forward slashes):

   ```bash
   # before (my machine)
   GODOT="/e/7270/godot/Godot_v4.7.2/Godot_v4.7.2-stable_win64_console.exe"
   # after (an example: Godot unzipped into C:\Tools\Godot)
   GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
   ```
5. Running a check rewrites its log in `logs/`. When your output differs from the committed log, `git status` shows that log as modified. That is expected.

Each exercise has a check. On the starter it fails and tells you what is wrong; when your code is right, it passes.

### How to read a check's output

Each assertion prints one line: `PASS` or `FAIL`, its name, then, on a FAIL, a sentence telling you what went wrong. The `{...}` at the end of the line is what the check **observed**, for when you want the details; you can ignore it at first. For example:

```
FAIL ex1 telegraph-when-in-range: the boss never entered TELEGRAPH ... {"first_in_range_tick":45,"first_telegraph_tick":-1}
```

means: the player came into range at tick 45, and the boss's first wind-up was at tick `-1`, which means **never**. The last line, `EXERCISE 1: 4 checks / 3 failures`, is the score.

---

## 3. Exercise 1 — the Sequence

**Objective:** after this exercise you can write a Sequence that runs its children in order, stops at the first `FAILURE`, and returns `RUNNING` while a child is still running.

**You write:** `_tick()` in `teach/starter/bt/bt_sequence.gd`.

**How it works.** A Sequence runs its children in order from left to right, and goes on to the next one only when the previous one returned `SUCCESS`. As soon as any child returns `FAILURE`, the whole Sequence immediately returns `FAILURE`.

`RUNNING` means the current action has not finished and needs several frames to move forward. For example, the wind-up takes 45 frames: on frame 1 it is not full yet, so it returns `RUNNING`.

Why must the Sequence remember which child is `RUNNING`? Because otherwise, on the next frame, it starts again from the first child. In this project each action keeps its own timer, so what you actually see is this: the wind-up fills its 45 frames, the lunge lasts only 1 frame, and then the boss is back in its wind-up, so the attack never completes.

**Run the check:**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_sequence.gd 60
```

On the starter, among its FAIL lines, it prints:

```
FAIL ex1 telegraph-when-in-range: the boss never entered TELEGRAPH with the player in range: your Sequence must tick its children in order, the condition first, then Telegraph
```

A common wrong answer (starting again from child 0 every tick) prints:

```
FAIL ex1 telegraph-never-restarts: TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING
```

---

## 4. Exercise 2 — the Selector

**Objective:** after this exercise you can write a Selector that tries its children in priority order and returns the first that does not fail.

**You write:** `_tick()` in `teach/starter/bt/bt_selector.gd`.

**How it works.** A Selector tries its children one by one, in order ("or" logic): the first child that returns `SUCCESS` or `RUNNING` is chosen and its result is reported upward. Only when all the earlier ones returned `FAILURE` does it go on to try the next.

Why does the order (priority) matter? The further left, the higher the priority: the AI handles the most urgent or most valuable intention first (for example, being hit, escaping or a close-range lunge come before patrolling).

What happens if Patrol is put first? As long as the patrol node returns `SUCCESS` or `RUNNING`, the higher-priority behaviours after it (attack, dodge, chase) are never evaluated at all. The great wolf would only patrol and ignore the player.

**Run the check:**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex2_selector.gd 60
```

On the starter, among its FAIL lines, it prints:

```
FAIL ex2 nobody-in-sight-patrols: with nobody in sight the boss did not patrol: your Selector must try its children in priority order and answer with the first that does not fail (Patrol is last, and never fails)
```

A common wrong answer (ticking every child) prints:

```
FAIL ex2 one-branch-acts-per-tick: the boss patrolled and telegraphed in one tick: your Selector must stop at the first child that does not fail
```

---

## 5. Exercise 3 — the condition

**Objective:** after this exercise you can write a condition leaf that reads the blackboard (distance and line of sight) without changing the game.

**You write:** `in_range(bb) -> bool` in `teach/starter/boss/player_in_range.gd` (the `PlayerInRange` condition).

**How it works.** A condition node checks whether the environment or the agent's own state meets a precondition, and returns `SUCCESS` or `FAILURE` (usually it does not stay `RUNNING` across frames).

Why also check line of sight, not only distance? The great wolf may be behind a rock or cover. Even if the straight-line distance is inside its lunge range, without line of sight a lunge would hit the rock or miss, so the decision has to take the blocking into account (or go around the obstacle first).

Why may a condition only read the state, never change it? Keeping it a pure query, with no side effects, keeps decisions predictable and traceable. It avoids rewriting HP, cooldowns or positions by accident while a branch is only being tried and no action has really happened yet, which would scramble the logic and make it hard to debug and test.

**Run the check:**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex3_condition.gd 60
```

On the starter, among its FAIL lines, it prints:

```
FAIL ex3 in-range-and-in-sight-telegraphs: the boss never telegraphed with the player within 160 px and in sight: PlayerInRange must answer true then
```

A common wrong answer (distance only) prints:

```
FAIL ex3 behind-the-rock-no-telegraph: the boss telegraphed through the rock: check line of sight, not only distance
```

When all three checks pass, press F5 again. F5 runs `scenes/open.tscn`: the player starts 140 px away and in sight, so the box winds up at once and lunges. Walk right, past the box, and it goes back to patrolling; come back and fire during the wind-up, and it staggers. (Walking left does not work: the lunges carry the box after you to the wall.) The rock is in the other scenario, `scenes/behind_rock.tscn`; open it and press F6 to see the box ignore you behind the rock.

---

## 6. Challenge (no check): why an interrupt must reset the branch

When the fireball interrupts the wind-up, the boss leaves the attack Sequence for the Stagger branch. If that interrupt does not reset the attack branch, the wind-up's timer or sub-state keeps the progress from last time. After the stagger the boss skips the full wind-up (for example, it lunges with only 25 frames left), which breaks the attack's lead-up rhythm and the player's chance to react.

**Try it:** a Selector written from section 4 passes all three checks without resetting anything. (If you pasted the solution's Selector, it already resets; write your own for this.) Hit the boss during its wind-up and watch the next wind-up: it is shorter than 45 ticks, by exactly the ticks the interrupted one had run (24 ticks when the hit lands 21 ticks in, as in the ex2 check). Now make your Selector reset the child it leaves (call that child's `reset()` when a different child answers), and make sure your Sequence's `reset()` also clears the running-child index you stored in exercise 1. Try again, and explain in one sentence what changed.

**Going further:** the full game's great wolf (`walker-magic-zhefan/features/boss/`) adds two branches the starter does not have: it **chases** when it is hit or sees you far away, and after one stagger its next wind-up is **armoured** (gold): it cannot be interrupted, so you have to jump away. Try adding the chase branch to the starter's tree, and decide where in the root Selector it belongs.

---

When something goes wrong, see `DEBUGGING.md`: every entry there really happened while this project was built.
