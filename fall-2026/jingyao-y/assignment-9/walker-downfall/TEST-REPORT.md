# A9 · Verification

Game source e8b8ecce. Windows, Godot 4.7.2 stable ed1daf0bf. Windowed captures used D3D12 Forward+ on an NVIDIA RTX 4060 Laptop GPU (logs/a9_field.log). All performance data below are CPU timings.

## Regression and isolation

The original 153 suites passed 142. The after sweep passed 149/161 including eight rule suites. The trace test was added after enumeration and passed separately, for 150/162 combined. The overlay container fix landed during the sweep. All nine A9 checks were repeated on the fixed build in the clone. The sweeps were parallel runs, so timing and shared save contention are possible. Exit 124 means timeout. The guard comment alone changed in e8b8ecce.

Newly failing suites: test_bridges.gd, test_combat.gd, test_layout.gd, test_loot.gd. Recovered: test_heal_orbs.gd, test_recruit.gd, test_recruit_kits.gd. Full lists in logs/baseline-a9-before/summary.txt and logs/baseline-a9-after/summary.txt.

| Suite | Before | After |
|---|---|---|
| test_a9_r1_sense.gd | added | PASS 0 |
| test_a9_r2_cone.gd | added | PASS 0 |
| test_a9_r3_squad_wake.gd | added | PASS 0 |
| test_a9_r4_path.gd | added | PASS 0 |
| test_a9_r5_hold.gd | added | PASS 0 |
| test_a9_r6_drain.gd | added | PASS 0 |
| test_a9_r7_return.gd | added | PASS 0 |
| test_a9_r8_squad_release.gd | added | PASS 0 |
| test_amiya_input.gd | FAIL 124 | FAIL 124 |
| test_base_crew.gd | FAIL 124 | FAIL 124 |
| test_bridges.gd | PASS 0 | FAIL 124 |
| test_combat.gd | PASS 0 | FAIL 1 |
| test_heal_orbs.gd | FAIL 1 | PASS 0 |
| test_hotbar_input.gd | FAIL 124 | FAIL 124 |
| test_lappland_input.gd | FAIL 1 | FAIL 1 |
| test_layout.gd | PASS 0 | FAIL 1 |
| test_loot.gd | PASS 0 | FAIL 1 |
| test_loot_input.gd | FAIL 124 | FAIL 124 |
| test_market.gd | FAIL 124 | FAIL 124 |
| test_money_seed.gd | FAIL 124 | FAIL 124 |
| test_recruit.gd | FAIL 1 | PASS 0 |
| test_recruit_kits.gd | FAIL 1 | PASS 0 |
| test_ui_v1.gd | FAIL 1 | FAIL 1 |

Guard repeats, beyond the baseline: 1 · GUARD RESULT: 71 checks, 0 failures / 2 · GUARD RESULT: 71 checks, 1 failures / 3 · GUARD RESULT: 71 checks, 0 failures / 4 · GUARD RESULT: 71 checks, 3 failures / 5 · GUARD RESULT: 71 checks, 1 failures. An intermittent failure was reproduced. On repeat 2 the mine post was active with the player 9 m away from a 7 m trigger. Runs 4 and 5 also failed. Run 4 included the city and snow stations and snow reactivation, and run 5 reproduced the mine failure. The final observation does not establish how the post woke. No game logic or old assertion was changed. Individual logs are in logs/a9_guards_run1.log through run5.

Separate reruns of the four newly failing suites (name and exit code): combat 0, bridges 0, loot 0, layout 0. These do not overwrite the sweep. Combat initially counted zero enemies and then 68. All four retries passed. This leaves eight original failures or timeouts unresolved, and the repeats show the broader suite is not consistently green.

## Rule evidence

R1–R8 cover ordinary activation, cone alarms, squad activation, wall routing, holding, decay, rearming and group release. The eight check logs under logs/test_a9_r* contain 160 assertions including fixture checks. F3 compares SHA-256 traces of state, position, aggro, health, attack phase and facing for two enemies on every one of 300 physics ticks in paired seeded runs. The visible branch checks that labels exist. These checks cover the replay only.

## Cost on AMD Ryzen 9 7940HX · Windows, Godot 4.7.2

60 enemies averaged 2.9941 ms per tick (49.90 microseconds each). 80 enemies averaged 3.7117 ms per tick (46.40 microseconds each). The three-run mean was over the 2.0 ms target. 

| Trial | Enemies | Empty µs | Loaded µs | Net ms per tick | µs per enemy |
|---|---|---|---|---|---|
| 1 | 60 | 0.397 | 3013.33 | 3.0129 | 50.216 |
| 1 | 80 | 0.397 | 3869.943 | 3.8695 | 48.369 |
| 2 | 60 | 0.54 | 2914.03 | 2.9135 | 48.558 |
| 2 | 80 | 0.54 | 3600.75 | 3.6002 | 45.003 |
| 3 | 60 | 0.393 | 3056.16 | 3.0558 | 50.929 |
| 3 | 80 | 0.393 | 3665.773 | 3.6654 | 45.817 |

Three separate headless processes via scripts/a9-cost.sh, 60 fixed fps, debug off. Each group had 60 warm-up and 300 measured ticks. Two probes bracket enemy physics callbacks in a priority range, including their animation and status updates. The empty scene measures bracket overhead. Asynchronous navigation work outside those callbacks and drawing are excluded. Means do not bound the slowest tick. See logs/a9_cost_trial1.log through trial3 for p95 and peak. The seed 1729 mine count is measured before clearing the field. Each workload then uses ordinary thugs at that count or 80 around an invulnerable player. This reproduces the count, not the mix or layout. The concurrent measurements in logs/a9_cost_concurrent.log are excluded for contention. The three reported processes ran serially after other jobs finished. The target is a measurement criterion. No AI parameters or tick rates were adjusted to improve it.


## Visual and learner evidence

At seconds 5, 14 and 15 in the mine the per-state counts show chase, return and idle. The city has four pursuers at 6 seconds while the nearest post is inactive. These were scripted inputs and agent frame inspections. No student windowed playtest, personal tutorial walkthrough or learner trial has been recorded. Human assessment of path bends, squad ring legibility and game feel remains open.

Fresh local clone details and lab outcomes are in logs/a9_fresh.log. Godot reported three Unicode warnings during import and resource cleanup messages at game exit. The wrapper does not interpret those cleanup messages as failed assertions. The film does not demonstrate all edge cases. Remote access is unverified.
