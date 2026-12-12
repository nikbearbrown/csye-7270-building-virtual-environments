# DEBUGGING — failures that really happened

Every entry below happened while this game was built: #1–#9 and #11 in this assignment (2026-12-08 to 2026-12-09), #10 in Assignment 7. Each gives the symptom, what revealed it, and the fix, with where it is recorded. Entries marked *(mutation)* were planted on purpose to prove a check catches the mistake; the rest happened by accident. claude.ai drafted this file from the session records and logs; the entries are checked against them.

## Behaviour-tree mistakes

**1. The Sequence forgets which child was RUNNING** *(mutation)*
- **Symptom:** the wind-up runs its 45 ticks, the lunge lasts only 1 tick, then the wind-up starts again (in the game: `TELEGRAPH@83 x45, LUNGE@128 x1, TELEGRAPH@129 x45`). The actions keep their own timers, so the damage shows up in the steps after the first.
- **Revealed by:** `test_boss_rules.gd` — 7 failures (`logs/mutation-a9-sequence-forgets-running-child_60fps.log`): R2 (the lunge's length), R4 twice (HP lost during the lunge; the lunge running its 24 ticks), R5 twice (recover after the lunge; the stagger's length), R7 (a kill during the lunge), and the check that the lunge moves and costs the player 2 HP; in `teach/`, ex1 prints `TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING`.
- **Fix:** store the index of the running child and start from it on the next tick; reset it when the Sequence finishes.
- **Record:** the B3 mutation logs in `logs/`.

**2. The Selector does not reset the branch it leaves** *(mutation)*
- **Symptom:** after a stagger, the next wind-up lasts 25 ticks instead of 45: it resumes where the interrupted one stopped.
- **Revealed by:** `test_boss_rules.gd`, R3 — 1 failure.
- **Fix:** when the Selector moves to a different child, reset the one it left.
- **Record:** the B3 mutation logs. This is the tutorial's challenge.

**3. Line of sight ignores the rock** *(mutation)*
- **Symptom:** the boss winds up at a player hiding behind the rock.
- **Revealed by:** `test_boss_rules.gd`, R1 and R6 — 3 failures; in `teach/`, ex3 prints `the boss telegraphed through the rock: check line of sight, not only distance`.
- **Fix:** cast a ray from the boss to the player and require it to reach the player.

**4. The tree is ticked from `_process` instead of the physics tick** *(mutation)*
- **Symptom:** the boss no longer reacts on the tick a hit lands: the stagger starts late and its 40 ticks are off, and a killing hit does not give DEAD on the hit tick.
- **Revealed by:** `test_boss_rules.gd` at 60 fps — 5 failures (`logs/…tree-on-process-clock_60fps.log`).
- **Fix:** tick the tree once per `_physics_process`.

**5. The boss does not chase after being hit** *(mutation)*
- **Symptom:** shot from far away, the boss keeps patrolling.
- **Revealed by:** `test_boss_rules.gd`, R8 — 8 failures at each rate.
- **Fix:** the hit handler (`take_damage()`) sets a pending flag, the sensing step (`_sense()`) writes `was_hit` to the blackboard, and the Chase branch reads it.
- **Record:** `logs/mutation-a9-no-chase-after-hit_{30,60,144}fps.log`.

## Design failures the tests found

**6. Nothing stops a player shooting from far away** *(found in my playtest, 2026-12-08)*
- **Symptom:** standing far away, I could hit the boss again and again; it only reacted within 160 px.
- **Revealed by:** my eyes, in play.
- **Fix:** the boss chases when it sees the player beyond range or is hit (rules R6 revised and R8, `CHANGE-BRIEF.md`).

**7. The stagger lock**
- **Symptom:** a player casting on every cooldown (21 ticks) staggers every 45-tick wind-up and wins without moving; the boss never lunges.
- **Revealed by:** the R8 test's far-side scenario, which expected a lunge and never saw one.
- **Fix:** after one stagger, the next wind-up is armoured (gold) and cannot be interrupted (R3 revised).

**8. Still open: the far-side player wins on damage** 
- **Symptom:** a still player 440 px away, casting on every cooldown, kills the boss during its gold wind-up (TELEGRAPH@211, DEAD@242), 14 ticks before its armoured lunge would start.
- **Revealed by:** a scratch probe while Claude Code tried to write a stronger far-side check ("the still caster is lunged"); the probe counted 11 hits before the lunge would land, so the boss would need 12 HP. That check was never committed; the committed check (the boss reaches the player alive) holds, and the committed logs show `DEAD@242`.
- **Not fixed:** the tree acts as specified; the gap is the numbers (10 HP against the fireball's damage rate), left for the final project's balancing.

## Godot and tooling

**9. New `class_name` scripts are not found**
- **Symptom:** scripts using the new BT classes fail to resolve them.
- **Fix:** run Godot's import once (`--headless --import`) so the class cache is rebuilt.

**10. A fresh copy has no `.godot` cache**
- **Symptom:** every texture fails to load.
- **Fix:** import the project once before running any check (`CLAUDE.md`, Project context).

**11. A test's own threshold was wrong**
- **Symptom:** the new boss-entry test failed once.
- **Revealed by:** its output: 150 ticks of walking carried the player to x 329, past the rock (328) but short of the 340 the test asked for.
- **Fix:** the test walks for 200 ticks. The game was right; the test was wrong. Read a failure before changing code.
