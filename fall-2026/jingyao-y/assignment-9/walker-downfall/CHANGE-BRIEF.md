# CHANGE-BRIEF.md — Assignment 9: teach one game-AI technique

The Assignment 7 brief (npc_idle, wave_release) is at tag `a7`,
`fall-2026/jingyao-y/assignment-7/walker-downfall/CHANGE-BRIEF.md`. This file
replaces it. Drafted by the agent (Claude Code) on 2026-12-12, before any
build prompt, from an audit of the game at GodotGame `dd66ee56` (the A9
starting point, commit `83c160f8`). **The user chose the technique** (user,
2026-12-12, translated: "we already implemented enemy activation, pathfinding
and disengage AI; use that, no need to implement another one"). The sections
marked **[USER WRITES]** are the user's by the assignment's rule (the learner,
the learning objectives and the exercise designs); the agent has left them
blank. Everything else is the agent's draft for the user's review. Dated
revisions go at the end; nothing above them is edited afterwards.

Pinned engine: Godot 4.7.2-stable (official), Forward+, D3D12 on Windows. The
repository root is the Godot project (`--path .`), so the course's `godot/` is
`.` here. Physics runs at the default 60 ticks/s.

## The technique

**An enemy finite state machine with three states — IDLE, CHASING, RETURNING
— driven by perception (activation), a navigation mesh (pathfinding) and a
draining aggro meter with a leash (disengage).** Squads of guards share one
machine through their guard post: one wakes them all, one letting go sends
them all home.

- Where it lives: `entities/enemy.gd` (`enum State { IDLE, CHASING,
  RETURNING }`, `:50`; the per-tick decision in `_tick_physics`, `:552-630`;
  perception `_can_perceive` `:651`, view cone `in_view_cone` `:508` and
  `cone_alert` `:520`; `begin_chase` `:662`; aggro `_tick_aggro` `:692`,
  `hit_aggro` `:711`, `feed_aggro` `:717`; `_reset`/`begin_return`
  `:723-735`; movement `_move_toward_target` with `NavigationAgent3D`) and
  `entities/guard_post.gd` (trigger 7 m, release 12 m, leash 14 m; `_activate`,
  `release`).
- Where it does real work: every ordinary enemy on every field floor — the
  wandering groups (5–8 per floor, `game/game_manager.gd:4534`), the guard
  squads at points of interest (2–6 per post, `:4560`) and the threat patrols.
  It decides when a fight starts, how the enemy reaches the player around
  walls and cliffs, and when the fight ends without a kill — the extraction
  loop's "can I slip past or shake them off?" question.
- What it replaces: nothing new. The machine predates this assignment (it was
  built for the game from Assignment 2 on; its current aggro form dates from
  2026-10-24). **This assignment adds no new decision logic.** It adds: a
  toggleable debug visualization of the machine's inputs and decisions,
  deterministic rule tests that drive the real loop, a measured CPU cost, and
  the teaching package under `teach/`. If a test exposes a bug, the fix is a
  dated revision here, in its own commit.
- Why it is worth teaching: almost every action game needs "notice, pursue,
  give up". A three-state machine is the smallest structure that makes those
  three decisions observable and testable, and the aggro meter shows the step
  beyond a plain distance check: *hysteresis* — the condition that starts a
  chase is not the one that ends it, so enemies do not flicker between states
  at the boundary. The guard post shows shared state for a group.
- Built-in part: pathfinding uses Godot's `NavigationAgent3D` on a baked
  `NavigationMesh`. Per the assignment's rule, the tutorial shows what it does
  underneath once in the learner's own code (see Answers, 1).

## The learner [USER]

_Written by the user in Chinese on 2026-12-12 and translated into English by
the agent (translated); the original is in the conversation record and in
`prompts/a9_user_sections_zh.md`._

**Who the learner is.** A beginning game developer who already has basic
Godot 4 development skills and wants to build enemy AI for their own action
game or RPG.

**What they already know.**
- Creating scenes and nodes in Godot.
- Writing basic game logic in GDScript.
- Variables, functions, conditionals and enums.
- Moving a character with `CharacterBody3D`.
- `Vector3`, distance calculations and the basic use of
  `_physics_process(delta)`.
- Running the game and reading the errors in the console.

**What they don't know yet.**
- How to manage an enemy's different behaviours with a finite state machine.
- How to combine distance, field of view and obstacles to decide whether the
  enemy has noticed the player.
- How to make the enemy go around obstacles instead of moving straight at the
  player.
- How to control the enemy's disengage with aggro and an activity range
  (leash).
- How to verify that the AI behaves as designed with deterministic tests and
  visual debugging.

**The problem the learner ends up solving.** The learner may already be able
to make an enemy that always moves toward the player, but that enemy notices
the player through walls, runs into walls, chases forever, or switches back
and forth between states at the edge of its perception range. This tutorial
helps the learner solve these problems step by step and build an enemy AI
with explicit behaviour rules that can be tested on its own.

## Learning objectives [USER]

_The user's, translated (translated)._ Four objectives, each matched to one
of four progressive exercises.

| # | Learning objective | Exercise | Automated check |
|---|---|---|---|
| LO1 | After the tutorial, the learner can use a finite state machine to decide, from distance and line of sight, when an enemy goes from idle to chasing. | Exercise 1: enemy perception and activation | Verifies the perception distance, line-of-sight blocking and the timing of the state switch. |
| LO2 | After the tutorial, the learner can implement the A* pathfinding algorithm on a simple grid and make the enemy follow the path around obstacles to approach the player. | Exercise 2: obstacles and path search | Verifies that the path is legal, the shortest path length, and the actual movement result. |
| LO3 | After the tutorial, the learner can control how long an enemy keeps chasing with a time-decaying aggro value and an activity range. | Exercise 3: aggro and disengage | Verifies that aggro holds, the decay rate, the out-of-range decay and the time to disengage. |
| LO4 | After the tutorial, the learner can implement a complete returning state and prevent the enemy from being re-activated while it returns. | Exercise 4: returning and state reset | Verifies the returning behaviour, the re-activation block, health recovery and the state reset. |

The four objectives form one complete teaching sequence:
**notice the player → chase the player → give up the chase → return home.**

## Implementation specification

### Observable rules

All distances are flat (x, z) metres; "seen" means inside the radius, inside
the enemy's leash ring, not concealed by the player's gear, and with a clear
`game.line_of_sight`. Multipliers from gear and faction (`_sight_mult`) are 1
in every test below. Every rule is decided on the enemy's physics tick.

| # | Rule (as the game does it today) | Source |
|---|---|---|
| R1 | **Activation by sense.** An IDLE ordinary enemy (behaviour NORMAL) whose home is within 22 m (`leash_radius`) of the player switches to CHASING on the first physics tick on which the player is within 10 m (`perception_radius`) with line of sight. A wall between them prevents it at any distance. | `enemy.gd:586-587, 651-656` |
| R2 | **Activation by view cone, and the alarm.** An IDLE enemy that has the player within 16 m and within ±30° of its facing, with line of sight, switches to CHASING on that tick, and so does every other IDLE ordinary enemy within 12 m of it (one hop; bosses, sentinels and roadblocks excepted). Outside the cone the 10 m sense of R1 still applies. | `:482-484, 508-528, 582-583` |
| R3 | **Squad activation.** When the player comes within 7 m of a guard post (`trigger_radius`), every guard of that post switches to CHASING on the same tick; the post does not trigger while any of its guards is RETURNING or re-arming, or for 0.8 s after a release. A RETURNING guard is never woken, even by the post (`begin_chase` returns for RETURNING whatever `force` says, `enemy.gd:669`), although `GuardPost._activate`'s comment says "those on their way home included". **User decision (2026-12-12, translated: "do not wake them"): the code is the rule**; the comment is wrong and is corrected in its own commit, with no change to behaviour. | `guard_post.gd:19-21, 44-50, 69-73` |
| R4 | **Pursuit by path.** A CHASING enemy moves along a navigation path to the player's last seen position, re-pathing every 0.3 s or when the target has moved more than 1.5 m. With a wall between them it walks around the wall; it does not pass through it, and it does not stop at it. | `:14-15`, `_move_toward_target` |
| R5 | **Aggro holds while seen.** While CHASING with the player seen (R1's conditions), `aggro` stays at 100. | `:692-698` |
| R6 | **Aggro drains when unseen.** Unseen inside the ring, `aggro` falls 15 a second: from full, the enemy gives up after 100/15 = 6.67 s (400 ticks at 60 Hz) of not seeing the player. If the player or the enemy is outside the ring by *d* m, it falls (30 + 5 *d*) a second instead. A hit by the player adds 35 inside the ring, fading linearly to 0 at 10 m outside. | `:63-70, 692-714` |
| R7 | **Disengage.** When `aggro` reaches 0 the enemy switches to RETURNING: it runs home at 2.5× speed, heals 12 % of its maximum health a second, and nothing makes it chase until it is home. Within 0.3 m of home it snaps home, is back at full health, becomes IDLE and ignores the player for 0.6 s more. | `:71-72, 594-606, 669, 723-735` |
| R8 | **Squad disengage.** For guards, the squad's hold is the post's: a guard holds the player while she is within 12 m of the post (`release_radius`). When one guard's aggro empties, the post releases and every guard returns together; a hit on one guard tops up every chasing guard of the squad. | `guard_post.gd:59-67`, `enemy.gd:704-706, 716-720` |

### Boundaries

Unchanged by this assignment: player movement, collision, input and the input
map's existing actions; the game-state authority from Assignment 7 (the
player's wave state machine and every one-authority rule in CLAUDE.md); the
A5 shaders, the A6 effects and the A7 animations; every enemy's decision
values above (radii, rates, timers) and its attacks; every earlier test and
its expected values. **The debug visualization reads enemy and post state and
never writes it**: it has no effect on any decision, and with it off the game
draws exactly what it draws today. It is off by default and in every timed
run.

### The debug visualization

Toggled by a new input action `debug_ai` (proposed key F3; the only addition
to the input map). Per enemy: the 10 m sense circle and the 16 m ±30° view
cone, coloured by state (IDLE / CHASING / RETURNING); its leash ring around
the ring centre; its current navigation path as a line to the target; a label
with the state and an aggro bar. Per guard post: the 7 m trigger and 12 m
release rings. Drawn with immediate geometry under one debug node that the
game manager owns; it reads `Enemy.state`, `aggro`, `leash_centre()`,
`leash_ring()` and `NavigationAgent3D.get_current_navigation_path()`.

### The evidence split

| Rule | Checked by |
|---|---|
| R1 | headless: a fixed-seed floor; the player is walked toward one enemy with `Input.parse_input_event`; assert IDLE at 10.5 m, CHASING within one tick of crossing 10 m; a second case behind a wall stays IDLE |
| R2 | headless: an enemy faced toward the player at 14 m (inside the cone, outside 10 m) switches; a neighbour 8 m away switches on the same tick; one 15 m away does not; the same distance behind its back does not switch |
| R3 | headless: walk to a post; every guard CHASING on the tick the player crosses 7 m |
| R4 | headless: player behind a wall; the enemy's path is longer than the straight line, the enemy's distance to the player falls over 3 s, and it never stands inside the wall's collision; **eyes**: the path line in the debug view bends round the wall |
| R5, R6 | headless: aggro stays 100 while seen; after the player breaks line of sight, the tick count until RETURNING is 400 ± 2 at 60 Hz; outside the ring, faster by the formula |
| R7 | headless: RETURNING ignores the player; reaches home; health full; IDLE; no re-trigger for 0.6 s |
| R8 | headless: one guard's aggro empties → all guards RETURNING on that tick |
| Debug view shows the decision the tests assert | **eyes**: toggle in play, in every scenario; plus a headless check that toggling it changes no enemy state over 300 ticks (state-hash with view on equals with view off) |
| In play, the enemies feel right, boundaries hold | **eyes**: the user's playtest in each scenario |

Tests drive the game through the real loop with the time step pinned
(`--fixed-fps 60`), a fixed map seed and seeded `RandomNumberGenerator`s, and
never call a decision function (`_tick_physics`, `begin_chase`, `_tick_aggro`,
`_reset`) directly. Where a test must place the player, it moves her by input
or sets her position between ticks and lets the enemy decide on the next tick;
it says which.

### Scenarios

At least these, each a fixed-seed floor: (S1) a lone wandering enemy in open
ground; (S2) a guard post with its squad; (S3) the player behind a wall or
cliff (pathing round an obstacle).

### Budget

Target 60 fps (16.7 ms a frame). The machine runs on the physics tick, 60 a
second. Budget: **all enemy AI together ≤ 2.0 ms per physics tick at 80
enemies** (stress count: well above a deep floor's wanderers, guards and
patrols, since threat patrols are uncapped), i.e. **≤ 25 µs per enemy per
tick**, with the debug view off. Measured with the A6 cost-script method: an
empty-scene baseline, 60 warm-up frames, 300 timed frames, three repeats in
three fresh processes, `--fixed-fps 60`. The real per-floor maximum at the
test seed is also measured and reported beside the stress count.

## Exercise plan [USER]

_The user's design, translated (translated). The failure messages were
written by the user in English and are kept verbatim._

### Exercise 1: enemy perception and activation

Objective LO1; game rule R1.

**The starter provides:** a simple Godot 3D greybox scene; a player that can
move and one ordinary enemy; a wall that blocks line of sight; the three
states IDLE, CHASING and RETURNING, already defined; helper functions for
distance and line of sight; an unfinished perception function; the automated
test script.

**The learner writes:** the enemy's perception test and the switch from IDLE
to CHASING. It must require all of:
- the player is no more than 10 m from the enemy;
- the player is no more than 22 m from the enemy's home (spawn point);
- nothing blocks the line of sight between the enemy and the player;
- only an enemy in IDLE can enter the chase through this perception logic.

In this exercise the view cone and the other enemies' alarm are switched off,
so they do not interfere with the basic perception test.

**The check asserts:**

| Test case | Expected |
|---|---|
| Player 10.5 m from the enemy | stays IDLE |
| Player exactly 10 m from the enemy, unobstructed | enters CHASING within one physics tick |
| Player 5 m from the enemy, with a wall between them | stays IDLE |
| Player 5 m from the enemy, but more than 22 m from the enemy's home | stays IDLE |

_Adopted from Claude's suggestion (user: "按建议改", translated: "change it as
suggested", 2026-12-12):_ an idle ordinary enemy stands on its home, so the
last case cannot arise on its own in the real loop. Its scenario places the
enemy's home marker 18 m or more from the enemy, and the tutorial says the
case is constructed on purpose (an enemy that has been pushed or lured away
from home). Every distance case puts the player on an axis from the enemy
(e.g. exactly (10, 0, 0) away), so "exactly 10 m" is exact in floating point.

**Typical mistakes and their messages:**

| Mistake | Message |
|---|---|
| Checks distance only, not line of sight | `FAIL: Enemy detected the player through a wall. Check line of sight before entering CHASING.` |
| Uses `<` instead of `<=` | `FAIL: The player at exactly 10 m should be detectable. Check the boundary condition.` |
| Ignores the leash around the home position | `FAIL: Enemy activated outside its leash. Measure the player's distance from the home position.` |

**Teaching focus:** the conditions of a state switch, and the difference
between perception distance and actual visibility.

### Exercise 2: obstacles and A* pathfinding

Objective LO2; game rule R4.

This is a key exercise for the assignment: when a technique uses a Godot
built-in, the course requires showing the underlying algorithm at least once.
The Downfall game uses `NavigationAgent3D`; the teaching project uses a
simplified grid A* to help the learner understand path search.

**The starter provides:** a fixed 7×7 grid map; a start, a goal and
impassable obstacles; a function returning the four orthogonal neighbours of
a cell; functions converting between grid and world coordinates; an enemy
already in CHASING; a first implementation that moves straight at the target;
path visualization and the automated test script.

**The learner writes:** a simple A* search that
- records the explored nodes and the nodes waiting to be explored;
- computes the actual cost g(n) from the start to the current node;
- computes the heuristic cost h(n) with the Manhattan distance;
- picks the next node by f(n) = g(n) + h(n);
- reconstructs the full path by walking back;
- makes the enemy follow the path's points in order.

**The check asserts.** Start (1,3), goal (5,3), a wall from (3,1) to (3,5),
four-way movement, cost 1 a step:

```
. . . . . . .
. . . # . . .
. . . # . . .
. E . # . P .
. . . # . . .
. . . # . . .
. . . . . . .

E = enemy   P = player   # = obstacle
```

| Test case | Expected |
|---|---|
| Wall removed | shortest path is 4 steps |
| With the wall above | shortest path is 10 steps |
| Every node of the path | contains no obstacle |
| Consecutive path nodes | each move is to one adjacent cell |
| Goal fully enclosed | returns an empty path |
| Second map (below) | shortest path is 10 steps |
| Run in the real physics loop | the enemy goes around the wall and arrives near the target |

_Adopted from Claude's suggestion (2026-12-12):_ on the first map a search
that uses only the heuristic (greedy best-first) also finds 10 steps, so the
"accumulated movement cost" message could never fire there. The second map
adds three walls at (2,1), (4,3) and (5,4). Correct A* finds 10 steps; a
heuristic-only search finds 12 under every one of the 24 neighbour orders and
both tie-break rules (checked by script, `prompts/a9_astar_map_check.py`).
That case carries the "accumulated movement cost" message.

```
. . . . . . .
. . # # . . .
. . . # . . .
. E . # # P .
. . . # . # .
. . . # . . .
. . . . . . .
```

**Typical mistakes and their messages:**

| Mistake | Message |
|---|---|
| Moves straight at the player | `FAIL: The enemy stopped at the wall. Follow the computed waypoints instead of steering directly toward the player.` |
| Does not exclude obstacles | `FAIL: The calculated path contains a blocked cell. Check neighbour filtering.` |
| Uses only the heuristic distance | `FAIL: Expected a shortest path of 10 steps. Check whether your search includes the accumulated movement cost.` |
| Reconstructs the path in the wrong order | `FAIL: The path starts at the goal. Reverse the reconstructed path before following it.` |

**Teaching focus:** the relation between path search and character movement,
and how a navigation system solves the obstacle problem.

### Exercise 3: aggro and disengage

Objective LO3; game rules R5, R6, R7.

**The starter provides:** an enemy that the check's scenario puts straight
into CHASING (see "Independent checks" below; Exercise 1's perception is still
the learner's stub in the starter); an `aggro` value starting at 100; a scene that can block line of sight; a
visible ring for the enemy's activity range; a display of the current aggro;
an unfinished aggro update function.

**The learner writes,** following Downfall's existing aggro rules:

| Condition | Aggro change |
|---|---|
| Player inside the activity range and continuously visible | stays 100 |
| Player inside the activity range but not visible | −15 a second |
| Player or enemy outside the activity range | −(30 + 5 × distance outside) a second |
| Aggro falls to 0 | switch to RETURNING |

Every decay uses `delta`, so the rate is set by the game time that actually
passed.

**The check asserts:**

| Test case | Expected |
|---|---|
| Player continuously visible for 3 s | aggro 100 |
| Player out of sight for 2 s | aggro 70 |
| Player out of sight for 4 s | aggro 40 |
| Player out of sight for about 6.67 s | aggro exhausted, enters RETURNING |
| Player 2 m outside the activity range for 1 s | aggro falls from 100 to 60 |
| Player back in sight inside the range | aggro returns to 100 |
| Same game time at different physics rates | aggro the same within floating-point tolerance |

_Adopted from Claude's suggestion (2026-12-12):_ one run has one pinned rate,
so the last case is the same check run twice, at 30 and at 60 fps; both runs
must give the same expected values (70, 40, 60, …) within tolerance. The
tutorial gives both commands:
`GODOT_PROJECT=teach/starter ./scripts/run-test.sh <exercise-3 check>.gd 30`
and the same with `60`.

**Typical mistakes and their messages:**

| Mistake | Message |
|---|---|
| Subtracts 15 every frame | `FAIL: Aggro depleted too quickly. Multiply the decay rate by delta.` |
| Disengages as soon as the player leaves sight | `FAIL: The enemy should continue chasing while aggro remains above zero.` |
| No out-of-range penalty | `FAIL: Expected 60 aggro after one second at 2 m outside the leash. Check the additional distance penalty.` |
| Aggro not restored when the player is seen again | `FAIL: Aggro should return to 100 when the player becomes visible inside the leash.` |

**Teaching focus:** time-based decisions, and how hysteresis keeps an enemy
from switching states back and forth at the edge of its perception.

### Exercise 4: returning and state reset

Objective LO4; game rule R7.

**The starter provides:** an enemy that the check's scenario puts straight
into RETURNING, with its aggro just run out (see "Independent checks" below;
Exercises 1–3 are still the learner's stubs in the starter); its recorded
spawn position `home_position`; a base move speed and
maximum health; a navigation movement helper; a test scene that triggers a
disengage; the unfinished RETURNING logic.

**The learner writes** the full return when aggro runs out:
- switch to RETURNING;
- return to the spawn point at 2.5× the normal move speed;
- recover 12 % of maximum health a second;
- ignore any re-activation by the player while returning;
- finish returning when less than 0.3 m from the spawn point;
- restore full health and switch to IDLE;
- block re-activation for 0.6 s after returning.

**The check asserts:**

| Test case | Expected |
|---|---|
| Player approaches during the return | stays RETURNING |
| Normal speed 4 m/s | return speed 10 m/s |
| Max health 100, current 50, returning for 1 s | health 62 |
| 0.2 m from the spawn point | back at the spawn point, switches to IDLE |
| Return complete | health at maximum |
| Player approaches 0.3 s after returning | stays IDLE |
| More than 0.6 s after returning, player meets the perception conditions | can enter CHASING again |

**Typical mistakes and their messages:**

| Mistake | Message |
|---|---|
| Still allows the chase while returning | `FAIL: A returning enemy restarted the chase. Block activation until it reaches home.` |
| Requires reaching the spawn point exactly | `FAIL: The enemy is oscillating near home. Use an arrival tolerance of 0.3 m.` |
| Forgets to restore health | `FAIL: Enemy reached home without restoring maximum health.` |
| Re-activates immediately after returning | `FAIL: Enemy reactivated during the 0.6-second recovery period. Check the activation cooldown.` |

**Teaching focus:** mutually exclusive states, entry and exit conditions, and
how to keep an AI out of unreasonable behaviour loops.

### Independent checks

_Adopted from Claude's suggestion (2026-12-12)._ `teach/starter/` is one
project in which all four exercises are still stubs. A check that needed an
earlier exercise solved would either fail for that earlier exercise (the
wrong reason) or need solution code in the starter (forbidden). So each
check's scenario starts the enemy in the state its own exercise is about —
Exercise 1 in IDLE, Exercise 2 in CHASING, Exercise 3 in CHASING with aggro
100, Exercise 4 in RETURNING with aggro just run out — and each check fails
on the starter only because of its own exercise. The test "aggro exhausted →
enters RETURNING" belongs to Exercise 3 (the 6.67 s case) and is not repeated
in Exercise 4. The scenario sets the starting state between ticks; it never
calls a decision function, and the enemy decides everything after that on
its own physics tick.

### Constraints from the assignment

Constraints every exercise design must meet (from the assignment): the
starter and solution are standalone Godot projects under `teach/starter/` and
`teach/solution/` with greybox shapes only; each check drives the scenario
through the real loop with seeded randomness, prints one PASS/FAIL line per
assertion, exits 1 on failure, fails on the starter **on an assertion** (not a
script error) with a message that teaches, and passes on the solution. One
exercise must show what `NavigationAgent3D` does underneath, in the learner's
own code.

## Predicted learner challenges

Drafted by the agent; the user may revise before the tryout.

| # | Prediction |
|---|---|
| L1 | The learner writes the disengage rule as the negation of the activation rule ("chase while within 10 m"), so the enemy flickers between CHASING and IDLE at the 10 m line. They will not see why hysteresis (a meter, or a larger release radius) is needed until the debug view shows the flicker. |
| L2 | The learner checks distance but forgets line of sight, or checks line of sight against the wrong point (the enemy's feet into the floor), so the enemy sees through walls or never sees at all. |
| L3 | The learner decrements aggro by a fixed amount per call instead of per second (`aggro -= 15` rather than `15 * delta`), so the give-up time depends on the frame rate; the check at 60 fps passes or fails by accident. |
| L4 | The learner treats the navigation path as one straight target and steers directly at the player, so the enemy walks into the wall in S3. |
| L5 | In RETURNING the learner lets perception re-trigger the chase, so an enemy yo-yos at its leash. |

## Predicted failure cases (implementation)

| # | Failure | Check that catches it |
|---|---|---|
| F1 | A rule test that calls `begin_chase()` or `_tick_aggro()` directly, so the clock and the perception path stop mattering (the A5 lesson; `tests/test_guards.gd:175` already does it once) | review of every new test; a grep for decision-function calls in `tests/test_a9_*.gd` |
| F2 | The debug view writes state (e.g. calls `leash_centre()` that later gains a side effect, or forces a navigation re-path by reading the path), changing behaviour when on | the view-on/view-off state-hash test |
| F3 | The give-up time measured with a variable step or the player teleported through a wall, so the 400-tick result is luck | the test pins `--fixed-fps 60` and asserts ± 2 ticks; the wall case uses the R1 wall fixture |
| F4 | A test passes because the navigation map was not ready yet (`is_navigation_ready()` false) and the enemy did not move at all, read as "stayed IDLE" | each test asserts navigation is ready before its first assertion and asserts a positive control (the enemy *does* react in the matching open-ground case) |
| F5 | The cost run times the debug view or the floor's generation instead of the AI | the cost script asserts the view is off, warms up 60 frames after the floor is ready, and reports an empty-scene baseline |
| F6 | Godot 3 navigation names (`Navigation`, `get_simple_path`, `NavigationMeshInstance`) in the teaching projects | the exercise checks fail with SCRIPT ERROR on the solution; the class reference |

## Answers

1. **Built into Godot?** Partly. The state machine, perception and aggro are
   our own code. Pathfinding is Godot's `NavigationAgent3D` over a baked
   navigation mesh. The tutorial shows what it does underneath once in the
   learner's own code: A* over a small grid graph (the same search the
   navigation server runs over mesh polygons, followed by path smoothing),
   with the enemy following the waypoints it returns.
2. **Clock.** Every physics tick (`_physics_process`, 60 Hz): perception, the
   aggro update and the state switch run every tick per enemy; line of sight
   is a physics ray, cached so it is asked once per pair of points per tick
   (`enemy.gd:530-550`); path queries run at most every 0.3 s per enemy. At 80
   enemies that is 4 800 decisions and up to 4 800 rays a second, plus up to
   about 267 path queries a second. The budget above prices it.
3. **Determinism.** A fixed map seed (`game.fixed_map_seed = 1729`, as
   `tests/test_guards.gd:47` does) and `game.seed_rng(seed)` for the
   generators; `--fixed-fps 60`; spawn positions from the seeded layout; enemy
   facing comes from position, not a random stream (`enemy.gd:492-498`). The
   teaching projects place their greybox agents by hand and use one seeded
   `RandomNumberGenerator`.
4. **Headless versus a real learner.** A headless check can verify that the
   learner's code *produces* the rules — the state switches on the right tick,
   the give-up time, the path around the wall, the squad wake-up. Only a real
   learner can show whether they can *explain* why the meter is needed
   (hysteresis), *predict* what a changed number does before running it, and
   *diagnose* a broken enemy from the debug view.

## Revisions

- **2026-12-12 r1 (agent, from the Step 1 review; user: "全部接受",
  translated: "accept all").** Three corrections, each found by the Step 1
  session or the probe `tests/a9_probe_headless.gd`
  (`logs/a9_probe_headless_30fps.log`, `logs/a9_probe_headless_60fps.log`):
  1. **Exercise 3, different physics rates.** The adopted suggestion "run the
     check at 30 and at 60 fps" was wrong (the agent's error): `--fixed-fps`
     pins the rendered frame rate, not the physics step. At `--fixed-fps 30`
     the engine runs two physics ticks a frame, each with delta 1/60 s
     (probe: 59 ticks in 30 frames, mean delta 0.016667 s), so a per-tick
     `aggro -= 15` would pass both runs. Instead the check itself runs the
     same scenario three times in one process at
     `Engine.physics_ticks_per_second` = 30, 60 and 120, set between runs
     (as `tests/test_guards.gd:44` already does), and asserts the same
     expected values (70, 40, 60, …) in each within tolerance; a decrement
     without `delta` is off by 2× at 30 and 120 and fails. The tutorial gives
     one command, at 60: `GODOT_PROJECT=teach/starter ./scripts/run-test.sh
     <exercise-3 check>.gd 60`. This supersedes the 30/60 note in Exercise 3.
  2. **R1's radius depends on the enemy type.** 10 m holds for ordinary melee
     types; ranged enemies (`keeps_distance`) and sentinels (`alarm`) sense
     at 14 m, the ice hunter at 17 m (`entities/enemy.gd:227`). R1 and its
     tests use a 10 m type; the debug view draws each enemy's own radius.
  3. **Scenario S1** is "a lone ordinary (NORMAL) enemy in open ground", not
     a wandering one: wanderers and patrols are PATROL with
     `leash_radius = 1.0e6` and move their home to where a chase starts
     (`entities/enemy.gd:677, 746-749`), so they cannot show R1's 22 m leash.
- **2026-12-12 r2 (agent, from the Step 2 plan session and its review;
  user: "按推荐批准", translated: "approve as recommended").** The plan
  (`sessions/session-2-plan.excerpt.jsonl`, eight steps, each approved
  separately) is accepted. Corrections it found, checked against the code:
  1. **Guards have no all-round sense.** In IDLE the code tries the cone for
     every behaviour, then the 10 m sense for PATROL and NORMAL only
     (`entities/enemy.gd:582-587`). R1 applies to NORMAL (and PATROL)
     enemies; a guard wakes only by its view cone, its post (R3) or a hit.
     The debug view draws no sense circle for a guard.
  2. **R4's target is where the player is now.** While chasing,
     `_tick_aggro` sets `_last_seen_position` to the player's position on
     every tick unless gear conceals her (`:701`), so "last seen position"
     means "current position" in practice, and a wall that only blocks
     sight does not stop the chase: the enemy paths round it. `_step_toward`
     refuses a step that would cross a sight-blocking body (`:914-922`).
  3. **R1's "home more than 22 m away" case** cannot arise headless for an
     idle NORMAL enemy without writing `home_position`, which Enemy alone
     owns; in the game it is left to Exercise 1. R4's "re-path when the
     target moves more than 1.5 m" is not asserted; the 0.3 s cadence is.
  4. **Line references.** R3 cites `guard_post.gd:19-21, 44-50, 69-73`; they
     are `:18-20, :42-48, :65-68`. R8's `:59-67` is `:59-68`.
     `WANDER_GROUPS` is `game_manager.gd:4535`.
  5. **Determinism.** `tests/test_guards.gd` never calls `seed_rng`, so its
     guard stations vary between runs. The A9 tests call
     `game.seed_rng(1729)` after the scene is built and `seed(1729)` after
     the floor is built (`_floor_built` calls the global `randomize()`,
     `game/game_manager.gd:1433`).
  6. **Input.** The game has no movement actions; the player walks where
     the left mouse button points on the ground (`game/keybinds.gd:12-13`,
     `game/gm_pointer.gd:105-111`). Tests walk her with
     `Input.parse_input_event` mouse motion and button events at the screen
     projection of a ground point, as `tests/test_a7_pins.gd:58-79` does.

  Decisions (the agent's recommendations, accepted):
  - **Q1** `debug_ai` (physical F3) is created in code in
    `GameManager._setup_input`, like `toggle_pause`; `project.godot` has no
    `[input]` section and stays unchanged.
  - **Q2** The debug view reads `enemy._nav_agent` directly, read-only;
    `entities/enemy.gd` is not edited.
  - **Q3** `game/ai_debug_view.gd` is committed with `git add -f`, the
    upload rule's way.
  - **Q4** Declared fixture writes are allowed, each printed in the log as
    it happens: `threat.value = 0` after the floor is built, `health =
    0.5 × max` before the R7 return, `player.invulnerable = true`, and
    player placements between ticks (`PLACED (between ticks)`). Tests never
    write `state`, `aggro`, `home_position` or `_rearm_timer`, and never
    call a decision function.
  - **Q5** The cost script reports and prints a verdict line against the
    budget; it exits 1 only if its own preconditions fail (debug view on,
    floor not ready), not for being over budget. "The real per-floor
    maximum" is the mine's first floor at seed 1729.
- **2026-12-12 r3 (user: "接受并开始", translated: "accept and start").**
  Two fixture kinds beyond r2 Q4, found in plan step 1, are allowed, each
  printed when it happens: (a) test enemies spawned through the game's own
  `GameManager._spawn_enemy` / `_spawn_guard_post` and the floor cleared
  with `_clear_field` (as `tests/test_guards.gd` does); (b) a sight-blocking
  test wall (`StaticBody3D`, collision layer 1) added or removed between
  ticks.
- **2026-12-12 r4 (user: "按推荐改", translated: "change it as
  recommended").** Plan step 3's R4 test failed one assertion as delivered
  (commit `1553c0b2`, `logs/a9_r4_path_A2fail_60fps.log`): A2, "the
  distance to the player falls by more than 3 m in 3 s", gave 8.000 →
  5.851 m. The enemy was walking round the wall, as R4 says; the 3 s window
  in the evidence split was the plan's error, because it did not allow for
  the detour. The path round the 8 m wall is 13.374 m, and the enemy's
  speed is 2.520 m/s, so it needs about 5.3 s (318 ticks). Changes to
  `tests/test_a9_r4_path.gd` only:
  1. The window is 6 s (360 ticks), and the comment derives it from the
     path length over the speed. A4's mid-window sample moves to tick 180.
  2. A2 keeps its 3 m: the expected value is not weakened.
  3. A3 (never inside the wall) and A5 (never stops at the wall) cover the
     whole window.
  4. New A6: within the window the enemy comes within its attack reach
     (2.4 m) of the player. It prints the first tick and the predicted tick.
  Result: 21/21 in four runs at 60 fps. A6's first tick is 266, against
  the prediction of 318 (the prediction ignores the 2.4 m reach). A2 goes
  from 8.000 to 2.058 m. Between runs one log note differs: the navigation
  path appears 2 or 3 ticks after the forced rebake (`map_force_update`
  does not make the new mesh visible to `map_get_path` on the same tick).
  That line is a note, not an assertion; every asserted value is identical.
- **2026-12-12 r5 (user: "按推荐改", translated: "change it as
  recommended").** Plan step 4 was delivered with R5 16/16, R7 19/19 and R6
  20/21 (commit `77f6e427`, `logs/a9_r6_drain_Cfail_60fps.log`). R6 check C,
  a hit 0.409 m outside the ring, measured a jump of 34.104 against
  35 × (1 − 0.409/10) = 33.570 ± 0.5. The game was right; the plan's model
  of the hit tick was wrong. The model subtracted that tick's drain
  (0.534), but her landed swing sets the enemy's `hitstop_remaining` to
  0.03 or 0.05 s (`entities/player.gd:1041, 1051`). While that is above 0,
  the enemy's tick returns before `_tick_aggro`
  (`entities/enemy.gd:556-558`), so nothing drains on that tick. Change to
  `tests/test_a9_r6_drain.gd` only: C subtracts the drain only on a tick
  the enemy really updated its aggro. The test decides that from the
  enemy's `hitstop_remaining` before and after the tick, read-only, and
  prints the decision. C's expected value and tolerance are unchanged.
  Result: 21/21 in four runs, identical. On the hit tick hitstop goes
  0 → 0.0133 s (0.03 − 1/60), a frozen tick, and the jump is 33.570. The
  other branch (a hit landing after the enemy's own tick, so the drain
  counts) does not occur at seed 1729 and is not exercised.
