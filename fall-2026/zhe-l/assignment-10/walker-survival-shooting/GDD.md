# GDD — walker-survival-shooting (Assignment 10 version, English copy of the Chinese first draft)

> This GDD.md was organised by Claude from my original design document (Chinese .docx, not in this repo) and the game-map (`godot/game-map/`, my design notes, Chinese, not in this repo); it reflects the state as of 2026-12-21. For the big direction, the .docx wins.
> The structure follows the sixteen sections of the Zelda prompt set by the assignment (`walker/prompts/zelda-gdd.md`): metadata, vision, pillars, core loop, player experience goals, mechanics, systems, progression, world, narrative, characters, features, non-goals, technical, risks, open questions; followed by tests, traceability, places that disagree with the .docx, and the revision history.
> Marked [to fill in] = not yet in my GDD, the game-map or the brief; marked [to confirm] = organised by Claude, needs my confirmation. Claude did not add any faction, story or numbers.
> Names of items, software and furniture follow my item spreadsheet (Chinese .xlsx, not in this repo); names in the .docx are only examples.

## Status labels (one per feature)
| Label | Meaning | How the evidence is written |
|---|---|---|
| `tested` | In the game, and covered by an automated test | Test file name + number of checks (taken from `after-pack/summary.tsv`; on the morning of 2026-12-21, before repacking, the whole suite was run twice, both runs identical, all exit code 0) |
| `implemented` | In the game, no automated test (or only my own hand test / screenshots) | Code path / game-map file |
| `proposed` | Written in the .docx or game-map, not in the game yet | .docx section number / game-map file |
| `human decision pending` | The design itself is not decided yet (blanks and [to fill in] in the .docx, "things not decided yet" in the game-map) | Same as above |

"Has a test or not" was decided after grepping `godot/tests/` for the function names and node names, not guessed. Tests only prove the few things written into assertions, not whether it is fun (Zelda prompt: a human judges communication, fairness, fun).

---

## 1. Metadata
| Item | Content | Source |
|---|---|---|
| Game ID | `walker-survival-shooting` | Working folder name |
| Genre | Extraction shooter (the .docx writes "extraction design") | .docx 1.2 |
| View | Third-person over-the-shoulder, first-person when aiming | .docx 1.2, CONCEPT |
| Platform | .docx: Steam; Assignment 10 export target: Windows desktop | .docx 1.2, A10 brief section 4 |
| Engine | Godot 4.7.2.stable (`ed1daf0bf`), GDScript, Forward+, Jolt Physics, D3D12 on Windows | HANDOFF.md, CLAUDE.md |
| Session length | 20 minutes to longer | .docx 1.2 |
| Target players | [to fill in] (this cell in .docx 1.2 is empty) | .docx 1.2 |
| Reference games | .docx: Escape from Tarkov, Metal Gear, Monster Hunter | .docx 1.2 |
| Multiplayer | Single-player first; built as "networked single-player", server → client; host-based co-op added later (no PvP) | .docx 1.2, 1.6, CLAUDE.md rules 6, 6a |
| Version of this document | Assignment 10 version 1, 2026-12-21 | — |
| Master GDD | My original design document (Chinese .docx, not in this repo) + my item spreadsheet (Chinese .xlsx, not in this repo) | CLAUDE.md |
| Details | `godot/game-map/` (in each file, section "1" = built, "2" = decided but not built, "3 / 4" = temporary or undecided) | game-map README |

**Four human gates (Zelda):** vision, systems, world, scope. A Claude draft does not count as sign-off.

| Gate | Who, which day, which version was reviewed | Status |
|---|---|---|
| Vision | [to confirm] whether I treat chapter 1 of the .docx as approved | human decision pending |
| Systems | [to confirm] | human decision pending |
| World | [to confirm] (.docx 8.1 and 8.2 are still empty) | human decision pending |
| Scope | Assignment 10 scope decided by me on 2026-12-20 in A10 brief section 0 (resource loop); scope of the whole game [to confirm] | human decision pending |

---

## 2. Vision
- **One sentence (.docx 1.1):** In a post-apocalyptic city, live hidden in the subway, build a stronghold, and use a tablet to gather information and contact other people. In a raid, kill monsters, complete tasks, pick up gear and extract successfully.
- **Overall gameplay (.docx 1.3):** The subway is a base that can be built up; put on gear and go out to the surface or to abandoned facilities connected to the subway to explore, then extract. Focus on street fighting and small-to-medium maps; no big world or open world.
- **Two sentences (CONCEPT):** The player is a survivor living hidden in the subway, using a military tablet carried on the body to gather information, contact others and run all kinds of software; each raid goes out to the surface or an abandoned facility, where in small, complex building clusters the player kills monsters, scavenges supplies, completes tasks, then extracts.
- **What this version lets you play (Assignment 10):** start screen → base → raid → pick up materials in the raid map and avoid the patrol drone → open the extraction door with Locke → extract back to the base and save → press B to build furniture with the materials → next round (game-loop.md). The protagonist cannot fire, the drone's bullets do no damage, there is no death.

## 3. Design pillars
.docx 1.4 has four (the original meaning, design not rewritten):

| ID | Pillar (.docx 1.4) | What in the game shows it now |
|---|---|---|
| P-1 | The tablet is one of the main gameplay and interaction elements; different software enriches the gameplay, not just displaying information | Three tablet-holding states, the tablet system, thought pad, backpack software, Locke (opening the door is needed to extract) |
| P-2 | Extraction design; mainly searching for a rich variety of supplies, reducing the role of money | Resource loop: pick up materials → extract → build; no currency |
| P-3 | Finding new things is the main means of getting stronger and of RPG, while keeping RPG numbers | [to fill in] there is no progression system now |
| P-4 | Loadout freedom at the core (tablet software, base computer, gear on the body, gun attachments all to be chosen); the RPG part simulates "proficiency" | Four equipment slots, grid backpack; software storage, attachments and proficiency not yet |

Note: CONCEPT (the Assignment 2 extract) lists three pillars (the tablet is the gameplay, small and complex maps, high-risk high-reward extraction), which differ from the four in the .docx; see Appendix C item 1.

## 4. Core loop
.docx 1.5: **base preparation → raid → explore / fight / scavenge / tasks / trade → extract (or die) → return to base and use the gains → next round.**

| Loop step | Now | Status | Evidence |
|---|---|---|---|
| Base preparation | Base boxes, gear on the body; no loadout screen | Partial (see F-123) | game-loop.md flow 2 |
| Raid | Press F in the SouthLeft tunnel → choose map | tested | `test_game_loop.gd` (125) |
| Explore / scavenge | Pick up materials in the raid map | tested | `test_game_loop.gd`, `test_inventory_world.gd` (87) |
| Fight | Only the drone fires at the protagonist; the protagonist cannot fire | Partial | enemy-ai.md, health.md |
| Tasks / trade | None | proposed | .docx 6.5, 8.5 |
| Extraction | Locke opens the door → stay in the extraction point for a full 10 seconds | tested | `test_game_loop.gd` |
| Death | None (bullets do no damage) | human decision pending | game-loop.md section 4 |
| Return to base and use the gains | Save + press B to build furniture | tested | `test_game_loop.gd`, `test_save_files.gd` (83) |

## 5. Player experience goals
The .docx has no separate "player experience goals" section. Each item below is the meaning of the original words in the .docx / CONCEPT; Claude only laid them out in the Zelda format; **whether these are the experience goals I want is [to confirm]**.

| ID | Goal | Source of the original words | Related mechanics |
|---|---|---|---|
| PX-1 | Raids are tense | CONCEPT audio direction: "raids are tense, so no background music in surface raids" | M-01, M-10 |
| PX-2 | The world does not stop when the tablet is open; using the tablet is itself risk and gameplay | .docx 5.8: "the game does not pause when the tablet is opened, first, to add difficulty" | M-03, M-04 |
| PX-3 | In single-player, play however you want | .docx 3.3: "time limit: none; single-player aims to let you do whatever you want" | M-13 |
| PX-4 | Players connect the clues for tasks themselves, no waypoints | game-map memo.md "why there is a memo" (me, 2026-11-25, 2026-12-09) | F-41, F-128 |
| PX-5 | Hardcore puzzles; the difficulty is intentional | locke.md "how to crack it" (me, 2026-12-10) | M-09 |
| PX-6 | Realism is for fun, not realism for its own sake | .docx 3.2.1 "gameplay intent" | M-16, F-66 |

---

## 6. Mechanics
Each mechanic lists: player purpose, input, state, rules, output, edge cases (at least 3), scope boundary, needed evidence. All numbers come from exported variables in the code or from the game-map; they are feel values, not measured "good" values.

### M-01 Move, run, jump (status: tested)
- **Purpose:** walk around the map, hide from sight.
- **Input:** WASD (`move_*`), Shift (`sprint`), Space (`jump`). The brain reads the input into an intent `CharacterIntent`, the body's `apply_intent()` carries it out (rule 7a).
- **State:** the body's velocity, `_facing_yaw`, `Movement { STILL, WALK, RUN }`, whether on the floor.
- **Rules:** walk `walk_speed` 1.5 m/s, run `sprint_speed` 6 m/s, jump take-off 4.5 m/s, acceleration 42 m/s² (`humanoid.gd` lines 84–88); holding the tablet steady one-handed allows walking but not running; holding the tablet two-handed allows no walking; for the 20 frames of raising it, no walking, running or jumping.
- **Output:** walking every 0.5 s, running every 0.3 s, and landing each send one 10 m noise event (for the drone to hear); landing emits `landed` (landing dust).
- **Edge cases:** ① walking in place against a wall still counts as footsteps (enemy-ai.md hearing ③); ② after starting, a full interval must pass before the first step counts; ③ while sitting (start screen), pressing forward does not move (`test_game_loop.gd` "pressing forward while sitting does not move"); ④ in the moment of speeding up or slowing down between walk and run, the two animations blend at their original speeds and the feet slide a little; ⑤ the rails have no collision (decided by me on 2026-12-21), so the feet clip through the rails when walking over them.
- **Scope boundary:** no crouch, no slowdown from carried weight.
- **Evidence:** `test_walk_animation.gd` (31), `test_landing_dust_events.gd` (27), `test_drone_brain.gd` (51, hearing part).

### M-02 Camera and aiming (status: implemented)
- **Purpose:** look around in third person, first person when aiming (.docx 1.2, 4.1).
- **Input:** mouse turns the view, hold right button (`aim`).
- **Rules:** camera pivot height 1.45 m; shoulder arm 0.45 m to the right, camera arm 2.2 m back, shortened when hitting a wall; aiming switches to the first-person marker in 0.15 s, field of view 75° (player-tablet.md, `player_controller.gd`).
- **Edge cases:** ① against a wall on the right, the shoulder arm shortens; ② against a wall behind, the camera arm shortens; ③ both arms ignore the protagonist's own capsule and hitboxes (they only hit layer 1).
- **Scope boundary:** aiming only changes the camera; **the protagonist cannot fire yet** (F-06).
- **Evidence:** no automated test; needs a human to look at the picture.

### M-03 Three ways of holding the tablet (status: tested)
- **Purpose:** P-1, PX-2: use the tablet while walking, or stop and look closely.
- **Input:** Tab short press / long press (`tablet`).
- **State:** the body's `_tablet_hold`: put away 0 / one-handed 1 / two-handed 2; animation states `hip`, `raise_1h`, `hold_1h`, `lower_1h`, `raise_2h`, `hold_2h`.
- **Rules (.docx 5.8 switching table):** put away: short press → one-handed, long press → two-handed; one-handed: short press → put away, long press → two-handed; two-handed: short press → one-handed, long press → put away. The screen lights up only when the tablet is fully in place; put away = powered off, the canvas does not draw.
- **Output:** `tablet_hold_changed` → mouse mode, the on-screen copy of the tablet slides in and out, power-on / power-off sounds.
- **Edge cases:** ① going straight from put away to two-handed with a long press plays the power-on sound only once (`test_tablet_sounds.gd`); ② pressing Tab while looking at the lock panel does not raise the tablet; ③ no power sound between one-handed ↔ two-handed; ④ with sound muted, raising and lowering work the same.
- **Scope boundary:** no walking during the 20 frames of raising (later changed to raising while walking, F-09).
- **Evidence:** `screen_glow_check.gd` (29), `test_tablet_sounds.gd` (18), `test_keypad_lock_panel.gd` (44).

### M-04 Input into the tablet (status: partly tested, see F-15–F-18)
- **Rules:** one-handed: the mouse only works when clicking the on-screen copy of the tablet in the lower right, and the keyboard only passes R to the tablet; two-handed: the mouse casts a ray from the player camera onto the tablet in the hand, all keys (except Tab) go into the tablet, the system IME is available. Only when two-handed can the tablet have focus (so WASD is not swallowed by the IME).
- **Edge cases:** ① one-handed, clicking a text box drops focus at once; ② one-handed, text cannot be selected, and the right-click menu only has "Paste" (decided by me on 2026-12-09); ③ the IME candidate box is in the top-left of the window and does not follow the cursor (I decided not to fix it for now).
- **Evidence:** two-handed, a left click hitting the screen plays the key sound, covered by `test_tablet_sounds.gd`; one-handed mouse and two-handed keyboard have no automated test (I tested Chinese input by hand on 2026-11-25).

### M-05 Press F to interact (status: tested)
- **Rules:** among things in the group `interactables` whose `can_interact()` says yes and which the protagonist faces (horizontal angle ≤ 60°), the nearest one; the prompt "F: action" is written just below the centre of the screen. Can be pressed only when not holding the tablet two-handed and not in the middle of raising it.
- **What can be pressed with F now:** light switch, keypad lock, door-closing point, loose items on the ground, boxes, raid exit.
- **Edge cases:** ① with the back to the lock, no prompt and pressing F does not count (`test_keypad_lock_panel.gd`); ② when there is no room on the body, the prompt says "(no space)"; ③ the extraction point does not need F (`test_game_loop.gd`).
- **Evidence:** `test_keypad_lock_panel.gd` (44), `test_inventory_world.gd` (87), `test_game_loop.gd` (125).

### M-06 Grid backpack and equipment slots (status: tested)
- **Rules:** four equipment slots: chest rig, belt pouch, backpack, safe box (.docx 9.1). The container's `can_place()` checks in order: is there a grid → is there this block → is it already elsewhere → is it going into itself → does it stick out → tags → overlap. While dragging, press R to rotate 90°. Grid tags: an item is accepted if it carries any one of them. Stackable things: one stack per cell (the spreadsheet's "max stack" column is all empty now = 1).
- **Output:** the three-column backpack software screen (left: equipment / health, middle: on the body, right: box or ground).
- **Edge cases:** ① a backpack being worn cannot be put into a box; ② a bag going into itself is rejected (`into_itself`); ③ when splitting, the original stack keeps at least 1; ④ when picking up, stacks already on the body are filled first.
- **Scope boundary:** no carried-weight effect (me, 2026-12-20: not for now, treat the number as 0).
- **Evidence:** `test_inventory_grid.gd` (86), `test_human_equipment.gd` (34), `test_inventory_app.gd` (86), `test_inventory_world.gd` (87).

### M-07 Body-part health, bleeding, bandages (status: tested, but nobody takes damage in the game)
- **Rules (me, 2026-12-17):** 11 body parts; death when the head or chest reaches 0; a hit on an already empty part passes whole to the neighbouring part (forearm → upper arm → chest; lower leg → thigh → abdomen → chest); extra damage is discarded; no total health. Bleeding does not drain health now; dragging a bandage onto a bleeding part stops the bleeding.
- **Edge cases:** ① damage ≤ 0 does nothing; ② after death, further hits change nothing; ③ a bandage is not wasted when the part is not bleeding (`not_bleeding`).
- **Scope boundary:** drone bullets are not connected; bleed rate, fractures and medical item numbers are not decided (on 2026-12-18 I said to leave the medical system for now).
- **Evidence:** `test_human_health.gd` (55), `test_inventory_world.gd` (87).

### M-08 Keypad lock panel (status: tested)
- **Input:** press F in front of the lock → the camera cuts to the front of the lock; click the number keys with the mouse, the numeric keypad (numpad only), click the door handle to confirm.
- **Rules:** 4-digit code; if not filled in the scene, random on every load; a wrong code clears, the digits flash 3 times, HandleRattle plays; the right code turns off the collision, plays HandleTurn → DoorOpen, the panel closes 0.8 s later; when the door closes it locks again, with the same code within one session. Closing the panel: F, Esc, clicking X, walking out of range, 0.8 s after unlocking.
- **Edge cases:** ① the main keyboard's digits do not count; ② the panel cannot be called while holding the tablet two-handed; ③ while the door is open, Locke does not list this lock.
- **Evidence:** `test_keypad_lock_panel.gd` (44).

### M-09 Locke decryption (status: tested)
- **Purpose:** P-1, PX-5: tablet software changes the world (opening the door to extract).
- **Rules (designed by me on 2026-12-10):** the lock sends an FSK signal in a loop, one frequency per digit (1–9 Hz = 1–9, 10 Hz = 0), each digit 1–3 whole seconds; capturing for 2 s gives a recording of at least two loops; the player looks at the waveform and picks the period, the software cuts it by "period ÷ number of digits", clicking a digit shows a 1–10 Hz bar chart, the highest bar is that digit. Interference level C: ceiling 0.50, noise floor 0.15. Locke's range = the F range (1.2 × 1.6 × 1 m in front of the lock).
- **Edge cases:** ① walking out of range while loading or decrypting → unlock fails, back to search after 3 s (this is the "failure and recovery" in the film); ② putting the tablet away or minimising does not count as failure; ③ another lock opening does not count as success for this one; ④ solvability check: when cut correctly, the right bar in each segment is at least 0.01 higher.
- **Scope boundary:** Locke is now preinstalled on the test tablet; later it goes onto a USB drive (F-85).
- **Evidence:** `test_locke_signal.gd` (8), `test_locke_math.gd` (10), `test_locke_flow.gd` (30), `test_locke_in_tablet.gd` (28).

### M-10 Patrol drone: sight, hearing, firing (status: tested)
- **Rules (Assignment 9, me 2026-12-13/14):** states patrol → suspicious (question mark) → spotted (exclamation mark, three-round bursts). Sight: first compare against the cell in the distance table, then check whether in the suspicion zone (80° × 60°) / detection zone (48° × 60°), then cast rays from the camera to 9 bone points on the protagonist; both distances are multiplied by √(exposed fraction). Distance table: lights on, standing / walking 50 / 10 m, running 50 / 32 m; lights off, standing / walking 25 / 7.5 m, running 25 / 25 m. Hearing: footsteps, landing 10 m, only ever leads to suspicious. After losing the target for 10 s, it goes to check the last confirmed position, stays 3 s, returns to patrol. Three-round burst: 0.1 s within a burst, 1 s between bursts; aim points: head 10%, the other 8 points share the rest equally, error radius = distance × 5%, fixed seed.
- **Edge cases:** ① directly below is a blind spot (no close-range zone added); ② seen and heard in the same frame counts as seen; ③ while looking at the lock panel the protagonist's local model is hidden, the drone can still see them (audit); ④ obstacles with a top at about 1.87–2.0 m get the drone stuck (known, I decided not to fix).
- **Scope boundary:** bullets do no damage; no search or alert state; 1 drone per scene.
- **Evidence:** `test_drone_brain.gd` (51), `test_drone_audit.gd` (14), `cost_drone_brains.gd` (6).

### M-11 Extraction (status: tested)
- **Rules (me, 2026-12-20/21):** in the raid map the `SouthLeft` tunnel at z = 66 is sealed by the Locke door and a wall; once the door is open, walking into the extraction point behind the door (z 66.4..69.7) needs no key; after a full 10 seconds (`extract_seconds`) extraction happens automatically; there is a semi-transparent green marker and the words "Extraction point" on the ground; standing in it shows "Extracting... N s left" at the bottom centre of the screen.
- **Edge cases:** ① with the door locked, standing in it does not count down (query point `can_extract()`); ② walking out restarts the count and hides the countdown; ③ at 9-something seconds not yet extracted; it leaves only at a full 10 seconds.
- **Output:** what is on the body is handed to the backend → back to the base at `SouthRight` → save (save moment 2).
- **Evidence:** `test_game_loop.gd` (125).

### M-12 Saving (status: tested)
- **Rules (A10 brief section 3):** four JSON files: `tablet_files.json`, `backpack.json`, `base_boxes.json`, `base_furniture.json`; in the exported build in `save\` next to the exe, in the editor in `user://save/`; each file writes `version` first, then `save_number`. Save moments: on departure, on extracting back to the base, every 600 s in the base, when closing the window in the base; no saving in the raid map. All files are first written as `.tmp`; only when all succeed are they renamed into place one by one. Loading: read the version first; a broken file is renamed `.corrupt`; a file of a newer version is neither read nor written for the whole session; only when all checks pass is it swapped into the backend.
- **Edge cases:** ① a file whose `version` is 2 and whose other fields are also broken → treated as "version update", not "corrupt"; ② if it cannot be written, a warning is given only once and the game continues; ③ tests do not touch the real save (`run-test.sh` compares md5 before and after).
- **Evidence:** `test_save_files.gd` (83), `test_game_loop.gd` (125).

### M-13 Building and dismantling (status: tested)
- **Rules (me, 2026-12-20):** in the base, press B for the menu; the ghost preview is 2 m in front of the protagonist, snapped to a 0.1 m grid, R rotates 90°; it can be placed when = flat floor underfoot, height difference ≤ 0.4 m, floor under all four corners, no overlap with walls / furniture / columns / characters, enough materials (since 2026-12-21 the rails have no collision, so it can be placed on top of the rails). Materials = on the body + all base boxes (no matter how far), taken from the body first; the material kinds of the four recipes are kept, all amounts are now 0 (decided by me on 2026-12-21). Dismantling: the nearest piece within 3 m in front, within 45° left and right; a box with things in it cannot be dismantled; after dismantling, a **parts crate** appears where the furniture was (1 × 1 m, 10 × 100 cells inside, things can only be taken out; it appears even if what is returned is empty), it disappears when empty once the tablet is put down or the player walks out of opening range, and it is written into the save (decided by me on 2026-12-21). Four things can be built: computer desk, L-shaped computer desk, small box, large box.
- **Edge cases:** ① it cannot be placed on top of a column; pressing does nothing; ② it cannot be placed without materials; ③ after dismantling, it is still gone after loading.
- **Scope boundary:** recipe amounts are all 0 now; no crafting bench this time (F-119); rules for fitting a graphics card or CPU into the computer desk [to be decided].
- **Evidence:** `test_game_loop.gd` (125).

### M-14 Start screen (status: tested)
- **Rules:** the boot screen reads the save → goes to the base → covers it with the start screen; the protagonist sits on the steps down from the central platform to the right-hand track (changed by me on 2026-12-21 from the platform edge); pressing "Start game": the screen fades out in 0.3 s, the protagonist stands straight up in 1 s (feet do not move), the camera turns around the protagonist to the over-the-shoulder position in 1 s; "Quit" in the base saves first, then quits.
- **Edge cases:** ① as soon as it appears, focus is on "Start game", so it can be used with the keyboard alone; ② halfway through the turn the screen is still there and the protagonist is still sitting; ③ tests use `start_game()` to go straight into the base.
- **Evidence:** `test_game_loop.gd` (125).

### Mechanics not built yet (only sources listed, not expanded, to avoid filling in design for me)
| ID | Mechanic | Status | Source |
|---|---|---|---|
| M-15 | Shooting feel: recoil, spread, ergonomics formula | proposed | .docx 4.1 |
| M-16 | Damage and armour-layer calculation (armour-piercing tens digit / ones digit comparison, multiple plates) | proposed | .docx 3.2.1 |
| M-17 | Gun wear, five proficiency levels | proposed (how much each level adds [to fill in]) | .docx 4.5, 4.6 |
| M-18 | Three carried-weight tiers, weight level | proposed (numbers [to fill in]) | inventory.md items 4–7 |
| M-19 | Death | human decision pending | game-loop.md section 4, .docx 3.3 |
| M-20 | Traders, price changes, barter | proposed | .docx 6.5 |
| M-21 | Tasks give only the final goal | proposed | .docx 8.5, memo.md |

---

## 7. Systems
| ID | System | What it is | Status | Evidence |
|---|---|---|---|---|
| S-1 | Body + brain | The brain fills in an intent every physics frame, the body carries it out; the player and human enemies share `humanoid.tscn`; the drone has its own body | tested | CLAUDE.md 7a; used by almost every test |
| S-2 | Backend FileService | Drives, folders, files, recycle bin, mount list, the "where the software is" table; others can only send "requests" | tested | `test_file_service.gd` (38), `test_file_operations.gd` (105) |
| S-3 | Backend GearService | Holds the gear on the body, base boxes and furniture while changing maps; plain data + unique IDs | tested | `test_game_loop.gd`, `test_save_files.gd` |
| S-4 | GameFlow (host) | Changing maps, save moments, saving on window close | tested | `test_game_loop.gd` |
| S-5 | Tablet system TabletOS | Desktop, window layer, taskbar; the system directly knows the three windows thought pad, backpack and Locke | tested | `test_tablet_os.gd` (30), `test_file_menu.gd` (71) |
| S-6 | Three-layer boundary | Host / system / app; `apps/` and `ui/` may not touch `Input`, `get_tree()` etc., and may not use exclusive windows | tested | `test_layer_boundaries.gd` (48) |
| S-7 | Item data pipeline | Item spreadsheet → `tools/convert_items.py` → `.tres` + translation table; numbers are changed only in the spreadsheet | implemented (the script itself has no automated test; the generated data is used by the backpack tests) | inventory.md |
| S-8 | Collision layers | 1 world, 2 character bodies, 3 hitboxes (`PhysicsLayers`) | tested (`test_human_health.gd` uses the hitbox layer) | health.md |
| S-9 | Noise events | `noise_listeners` group `hear_noise(position, radius)`, unrelated to sound files | tested | `test_drone_brain.gd` (same result with the master audio bus muted) |
| S-10 | UI text | Translation keys + CSV (en / zh_CN) | tested | `test_file_service.gd` (translation table) |

---

## 8. Progression
.docx chapter 9. There is **no progression system at all** in the game now.

| ID | Content | Status | Source |
|---|---|---|---|
| G-1 | Gear comes mainly from picking things up, almost unrelated to progression | proposed | .docx 9.1 |
| G-2 | Weight level: moving under load gains experience | proposed (numbers [to fill in]) | .docx 9.2, inventory.md item 5 |
| G-3 | Health level: taking hits raises the damage that can be taken | proposed | .docx 9.2 |
| G-4 | Finding documents unlocks special skills | proposed | .docx 9.2 |
| G-5 | Five gun proficiency levels | proposed (how much each level adds [to fill in]) | .docx 4.6 |
| G-6 | Progression curve (beginner to late game) | human decision pending (.docx 9.3 only has questions) | .docx 9.3 |

## 9. World
- **Base:** subway station `maps/base/base_map.tscn` (placed in `subway_base_layout`). The protagonist always spawns in the `SouthRight` tunnel; the end of the `SouthLeft` tunnel is the raid exit. The map is split by the `Column_06` wall at z ≈ 5; only the z > 5 half is used. The base is a safe zone (.docx 7.1).
- **Raid map 1:** Assignment 9's `maps/drone_test/drone_test_layout.tscn` (a copy of the subway station), 1 drone patrolling an 11 × 13 m rectangle, 37 lights on one switch, the `SouthLeft` tunnel is the extraction door. The positions and amounts of materials are placeholders [to confirm].
- **Test map:** `maps/test_all/base.tscn` (A3 assets, A6 landing dust and light dust, two boxes, test door), not in the resource loop.
- **Map design principles (.docx 3.2.2):** varied heights and layout, no large empty areas, a few complex large buildings; consider large indoor maps such as malls, factories, labs. Both current maps are subway stations, so this is not shown yet.
- **Map list (.docx 8.2):** table empty [to fill in].
- **Map size and layout principles (.docx 8.1):** only questions [to fill in].

## 10. Narrative
- **Background (.docx 2.1, summary):** AI replaces human work; technology enthusiasts build a system to restrain AI, the "Scarecrow's Gun"; it leads to a virus that infects about sixty percent of the population according to genes, and human society collapses into small strongholds; it controls factories and labs and builds robots and drones to guard electronic production capacity.
- **Narrative method (.docx 2.3):** fragmented (documents, recordings, tablet logs, faction tasks); a main storyline is being considered.
- **In the game now:** no story content. The patrol drone's setting, "a small scout robot assembled by AI", matches 2.1's "the Scarecrow's Gun builds drones to protect facilities" (enemy-ai.md). The read-only story memo format already works (F-44); there is no story text.
- Status: story content proposed; faction testimony and the main storyline human decision pending (A10 brief section 5: decided by me on 2026-12-20 to postpone, "story and factions are not written yet").

## 11. Characters
| ID | Character | Now | Status | Evidence |
|---|---|---|---|---|
| C-1 | Protagonist | 1.6 m tall, commissioned model + tablet animations + sitting on the steps / standing up + walking + running (made by Codex; the version I approved on 2026-12-21 is `xz_anim13.blend`); lives alone in the subway (.docx 7.6 "surviving alone") | implemented (animation part tested) | player-tablet.md, `test_walk_animation.gd` |
| C-2 | Patrol drone (spreadsheet `patrol_UAV`, gun `UAV_9MM_PISTOL`) | Assignment 9's brain, in the raid map | tested | enemy-ai.md |
| C-3 | Human scavenger | Only in the .docx 8.3.1 table; candidate appearance images exist | proposed | .docx 8.3.1, enemy-art.md |
| C-4 | Biological monsters, mechanical enemies (other than the drone) | Candidate appearance images, not decided | human decision pending | enemy-art.md, spreadsheet "traits" |
| C-5 | Base NPCs | .docx 7.6: no NPCs for now | proposed (not doing, see section 13) | .docx 7.6 |
| C-6 | Trader | Make one first; how many and what they sell [to fill in] | proposed | .docx 6.5 |

The spreadsheet's "enemies" sheet gives `patrol_UAV` health 20, armour level 3, armour durability 50, but the drone in the game has no health and cannot be destroyed (and the protagonist cannot fire).

---

## 12. Feature list (one label per feature)

### A. Character and controls
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-01 | WASD walking 1.5 m/s | tested | `test_walk_animation.gd` (31) |
| F-02 | Shift running 6 m/s; no running while holding the tablet one-handed | tested | `test_walk_animation.gd` (31), player-tablet.md |
| F-03 | Jump, landing event `landed` | tested | `test_landing_dust_events.gd` (27) |
| F-04 | Third-person over-the-shoulder camera, two camera arms avoid walls | implemented | `player_controller.gd`, player-tablet.md |
| F-05 | Right-click aim switches to first person | implemented | `player_controller.gd` `_update_view()` |
| F-06 | Protagonist fires (shooting allowed only while aiming) | proposed | .docx 4.1 |
| F-07 | Walk animation (alert gait); walk/run not played in the air; neither hand swings while holding the tablet | tested | `test_walk_animation.gd` (31) |
| F-08 | Run animation `run` (6 m/s, one step every 0.3 s; made by Codex, connected to the gait blend space on 2026-12-21) | tested | `test_walk_animation.gd` (31) |
| F-09 | Raising the tablet while walking | proposed | player-tablet.md section 3 |
| F-10 | Crouch | proposed | enemy-ai.md (added after Assignment 9, numbers decided then) |
| F-11 | Gamepad support, same logic for keyboard/mouse and gamepad, 3 alternate key layouts | proposed | .docx 3.1 (key table empty) |
| F-12 | Protagonist sitting on the steps / standing straight up animation (changed from the platform edge on 2026-12-21) | tested | `test_game_loop.gd` (125) |

### B. Tablet (host layer)
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-13 | Three holds + Tab short / long press switching | tested | `screen_glow_check.gd` (29), `test_tablet_sounds.gd` (18) |
| F-14 | Lights up only when in place, powers off when put away (screen shader) | tested | `screen_glow_check.gd` (29) |
| F-15 | One-handed: the on-screen copy of the tablet slides in at the lower right, the mouse only clicks it | implemented | player-tablet.md flow 3 |
| F-16 | Two-handed: raised to the eyes in first person, the mouse clicks the tablet in the hand | tested | `test_tablet_sounds.gd` (left click hits the screen) |
| F-17 | Two-handed: keyboard and IME go into the tablet | implemented (I tested Chinese input by hand on 2026-11-25) | player-tablet.md flow 4 |
| F-18 | One-handed: only R is passed to the tablet (rotate 90° in the backpack) | implemented | player-tablet.md flow 4 |
| F-19 | Tablet power-on, power-off and key sounds (Assignment 2) | tested | `test_tablet_sounds.gd` (18) |
| F-20 | Tablet error sound | proposed | player-tablet.md (not finished in Assignment 2) |
| F-21 | Only one copy of the tablet system runs in the whole game | implemented | player-tablet.md, .docx 5.8 |
| F-22 | The game does not pause when the tablet is open | implemented | .docx 5.8, 10.4 |
| F-23 | One-handed: A/D moves, view slowly follows | human decision pending | .docx 5.8 "not sure yet whether this needs to be implemented" |

### C. Tablet system and files
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-24 | Window maximise, minimise, close, taskbar, show desktop | tested | `test_tablet_os.gd` (30) |
| F-25 | Multi-instance rules + 15-window limit | tested | `test_tablet_os.gd` (30) |
| F-26 | Computing power decides whether software can be opened and how many | proposed | .docx 5.2, 5.3.3; tablet-os.md section 3 |
| F-27 | Desktop shows files, "This PC" and recycle bin icons, desktop right-click | tested | `test_file_menu.gd` (71) |
| F-28 | Free placement of desktop icons, shortcuts | proposed | .docx 5.2, tablet-os.md section 2 |
| F-29 | Desktop background (now placeholder candidate A) | implemented (which image to use is human decision pending, see section 16) | tablet-os.md |
| F-30 | Protagonist pixel avatar on the taskbar | implemented | tablet-os.md |
| F-31 | Three kinds of drive (tablet / base computer / removable device), mount list, plugging and unplugging drives | tested | `test_file_service.gd` (38) |
| F-32 | This PC: double-click to enter, back, path bar, grid icons | tested | `test_file_service.gd`, `test_tablet_os.gd` |
| F-33 | New, cut / copy / paste, rename, delete, recycle bin, restore, properties | tested | `test_file_operations.gd` (105), `test_file_menu.gd` (71) |
| F-34 | Read-only files, system folder protection, built-in system software can only be copied | tested | `test_file_operations.gd`, `test_file_service.gd` |
| F-35 | The "where the software is" table: a file can be opened whenever a copy of the software exists | tested | `test_file_menu.gd` ("no software can open it") |
| F-36 | Storage capacity limit, HDD / SSD speed | proposed (capacity numbers [to fill in]) | .docx 5.3.2, file-operations.md section 2 |
| F-37 | Installing and uninstalling software (installing needs media) | proposed | .docx 5.2, 5.5.4 |
| F-38 | Tablet docked on the computer desk = base computer | proposed (where the desk is, how to dock [to fill in]) | file-system.md section 4 |
| F-39 | Peripherals read media (optical drive, tape drive, card reader...), cannot be read during a raid | proposed | .docx 5.3.1, 5.4 |
| F-40 | Overall art of the tablet system interface | proposed | tablet-os.md section 2 |

### D. Tablet software
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-41 | Thought pad: typing, right-click clipboard, manual save, asks to save on close, new | tested | `test_mome_window.gd` (70) |
| F-42 | Thought pad red pen, eraser, clear screen; the red-pen layer is saved with the file | tested | `test_mome_window.gd` (70), `test_save_files.gd` |
| F-43 | Font Noto Sans CJK SC (Chinese, Japanese, English, Russian) | implemented | memo.md |
| F-44 | Read-only story memo (translation keys) | tested | `test_mome_window.gd` (read-only) |
| F-45 | Backpack software (see group F) | tested | `test_inventory_app.gd` (86) |
| F-46 | Locke decryption system (see group H) | tested | `test_locke_in_tablet.gd` (28) |
| F-47 | Chat software: trader messages, tasks, categorised favourites | proposed | .docx 5.5.1, 5.6 |
| F-48 | Music player (the player's own music folder + descriptor files) | proposed | .docx 5.7 |
| F-49 | The music player's descriptor file format, whether it can play during a raid, whether it attracts enemies | human decision pending | .docx 5.7 (still questions) |
| F-50 | Mini-game USO (4K falling-note rhythm game, spreadsheet "software" sheet) | proposed | spreadsheet "software" sheet, .docx 5.5.3 |
| F-51 | Area map, compass, sonar detection, frequency radio | proposed | .docx 5.5.2 "confirmed doable" |
| F-52 | GPS surveying instrument | human decision pending | .docx 5.5.2 "needs checking" |

### E. Interaction and world objects
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-53 | F interaction + facing check (±60°) + interaction prompt | tested | `test_keypad_lock_panel.gd` (44), `test_inventory_world.gd` (87) |
| F-54 | Light switch + ceiling lights (the whole map switches together) | tested | `test_light_dust_state.gd` (41) |

### F. Items and backpack
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-55 | Item spreadsheet → `.tres` conversion script | implemented | `tools/convert_items.py`, inventory.md |
| F-56 | Grid container rules (placing, tags, rotate 90°, finding free space) | tested | `test_inventory_grid.gd` (86) |
| F-57 | Four equipment slots, "put on the body" | tested | `test_human_equipment.gd` (34) |
| F-58 | Stacking, merging, Shift split | tested | `test_inventory_grid.gd`, `test_inventory_app.gd` |
| F-59 | Three-column backpack screen, dragging, Ctrl+click, double-click, right-click menu, floating panel, info label | tested | `test_inventory_app.gd` (86) |
| F-60 | Press F to pick up loose items on the ground, press F to open boxes (automatically holds the tablet two-handed) | tested | `test_inventory_world.gd` (87) |
| F-61 | Carried weight (the safe box counts, the tablet does not) | tested | `test_inventory_world.gd` |
| F-62 | Three carried-weight tiers, weight level, level page, weight bar | proposed (me, 2026-12-20: not for now) | inventory.md items 4–7 |
| F-63 | What goes on the left column's "equipment page" | human decision pending | inventory.md section 4 |
| F-64 | The right column can also be a corpse | proposed | inventory.md item 3 |
| F-65 | Item icons generated automatically by photographing the 3D models | proposed | .docx 10.3 |
| F-66 | Weapons, ammo, attachment slots and tags, gunsmith bench, wear, proficiency | proposed (spreadsheet "ammo" sheet has 35 candidates, numbers [to fill in]) | .docx chapter 4, inventory.md |
| F-67 | Concrete data for the chest rig, plates, safe box | proposed (not in the spreadsheet yet, [to fill in]) | .docx 9.1, inventory.md section 4 |
| F-68 | Loot distributed by location, enemies drop what they carry | proposed | .docx 6.3 |

### G. Health
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-69 | Health for 11 body parts, damage passing on, death when head or chest reaches 0 | tested | `test_human_health.gd` (55) |
| F-70 | 15 hitboxes + bullet ray `ShotHit` | tested | `test_human_health.gd` (55) |
| F-71 | Bleeding list + drag a bandage onto a part to stop bleeding | tested | `test_human_health.gd`, `test_inventory_world.gd` |
| F-72 | Debug key K makes one part bleed | implemented (for debugging, only in the test map) | health.md |
| F-73 | Drone bullets connected to `ShotHit` to deal damage | proposed | health.md section 2 item 2 |
| F-74 | Effects of an empty body part (aim sway, more recoil, no running...) | proposed (which segment "arm" and "upper limb" each mean [to confirm]) | health.md section 2 item 3 |
| F-75 | Bleed rate, fractures, stamina, hunger and thirst, radiation and poison gas | human decision pending | .docx 3.4 table empty, health.md |
| F-76 | Concrete maximum health numbers (the numbers now are from the example) | human decision pending | health.md [to confirm] |
| F-77 | Base recovery: health does not drop in the base, furniture adds recovery | proposed | .docx 7.4 |

### H. Locks and Locke
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-78 | Lock panel: camera cut, clicking keys, numeric keypad, door-handle confirm, wrong-code flashing, closing the panel | tested | `test_keypad_lock_panel.gd` (44) |
| F-79 | Door open/close animation, press F to close the door, locks again on closing | tested | `test_keypad_lock_panel.gd` (44) |
| F-80 | At world generation, locks get numbers by kind ("Door lock 01") | tested | `test_locke_in_tablet.gd` (28) |
| F-81 | The lock's FSK signal + solvability check | tested | `test_locke_signal.gd` (8) |
| F-82 | Locke's Fourier calculation | tested | `test_locke_math.gd` (10) |
| F-83 | Locke screen flow: search, help, loading, decrypting, success / failure | tested | `test_locke_flow.gd` (30) |
| F-84 | Locke connected to the tablet (finds locks by range, like Bluetooth) | tested | `test_locke_in_tablet.gd` (28) |
| F-85 | Locke obtained from a USB drive (now preinstalled on the test tablet) | proposed | start of locke.md |
| F-86 | Lock sounds (the click when it won't turn, the unlock click, the beep-beep-beep for a wrong code) | proposed | locke.md "the lock's panel" |
| F-87 | Other unlock systems, each lock picks a difficulty from five levels A–E | proposed | locke.md |
| F-88 | Analysis screen zoom, moving the waveform, saving calculation results | proposed | locke.md "not done yet" |
| F-89 | Doors that can really be walked through (door-leaf collision) | proposed | locke.md (me, 2026-12-20: later) |

### I. Enemies
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-90 | Drone body: fixed-height flight, patrols by Marker3D, looks left and right for 3 s at each point | tested | `test_drone_brain.gd` (51) |
| F-91 | Sight: two zones + distance table + rays + √(exposed fraction) | tested | `test_drone_brain.gd` (51) |
| F-92 | State machine: patrol / suspicious / spotted, after losing the target for 10 s goes to check | tested | `test_drone_brain.gd` (51) |
| F-93 | Hearing: footsteps, landing 10 m | tested | `test_drone_brain.gd` (51) |
| F-94 | Firing: three-round bursts, body part + cone error, fixed seed | tested | `test_drone_brain.gd` (51) |
| F-95 | Drone gunshot (9mm single shot) | implemented | enemy-ai.md "firing" |
| F-96 | Question mark, exclamation mark above the head | implemented (checked by screenshot) | enemy-ai.md |
| F-97 | Noise circles, view-cone wireframe (always shown) | implemented (checked by screenshot) | enemy-ai.md |
| F-98 | F3 debug view | implemented (checked by screenshot) | enemy-ai.md |
| F-99 | CPU budget: 10 brains together average ≤ 2 ms | tested | `cost_drone_brains.gd` (6) |
| F-100 | Audit: the drone can still see while the lock panel is up; a closed door blocks, an open door does not, loose items do not | tested | `test_drone_audit.gd` (14) |
| F-101 | Search, alert, two remembered positions | proposed (how long, how attention is raised [to fill in]) | enemy-ai.md section 2 |
| F-102 | Brighten the ambient light after the lights are turned off | proposed (how much, to be tuned then) | enemy-ai.md |
| F-103 | When crouching is added, set a minimum for the detection distance | proposed | enemy-ai.md |
| F-104 | Human scavengers | proposed | .docx 8.3.1 |
| F-105 | Hearing teammates shout, non-player fights, enemies using safe boxes | proposed | .docx 8.3.2, 6.3 |
| F-106 | Final appearance of the three enemy kinds | human decision pending | enemy-art.md section 4 |
| F-107 | How distant drones save CPU | human decision pending | enemy-ai.md section 3 |

### J. Resource loop, saving, building
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-108 | Boot screen + start screen (sitting, start, quit, keyboard focus) | tested | `test_game_loop.gd` (125) |
| F-109 | Raid exit "F: Deploy" + raid selection screen (Esc cancels) | tested | `test_game_loop.gd` (125) |
| F-110 | Raid map (drone map + schoolbag and materials) | tested (material positions and amounts are placeholders [to confirm]) | `test_game_loop.gd` (125) |
| F-111 | Extraction door + full 10 seconds at the extraction point + ground marker + countdown | tested | `test_game_loop.gd` (125) |
| F-112 | Gear handed to the backend GearService when changing maps, unique IDs unchanged | tested | `test_game_loop.gd`, `test_save_files.gd` |
| F-113 | Four save files, save moments, write .tmp first, corrupt / newer-version handling | tested | `test_save_files.gd` (83), `test_game_loop.gd` |
| F-114 | Closing the window in the base saves first, then quits | implemented | game-loop.md flow 6 |
| F-115 | Warning when saving goes wrong (signal + `SaveNotice` in the lower left) | tested (signal); the on-screen notice itself is not tested | `test_save_files.gd` |
| F-116 | Press B to build: menu, ghost preview, placement conditions, deducting materials (body + boxes) | tested | `test_game_loop.gd` (125) |
| F-117 | Dismantling furniture; returned parts go into a parts crate at the same spot (take-out only, disappears when empty, saved) | tested | `test_game_loop.gd` (125) |
| F-118 | Building recipes use the real numbers from the spreadsheet | proposed (box recipes [to fill in]) | game-loop.md section 3 |
| F-119 | Crafting bench: all crafting done at the matching bench | proposed | .docx 6.6, game-loop.md section 2 item 4 |
| F-120 | Multiplayer: host and client each keep a save; when they differ, ask whose to keep | proposed | file-system.md, A10 brief 3.9 |
| F-121 | Multiple raid maps, map unlock conditions | human decision pending | .docx 8.2 table empty |
| F-122 | Number, positions and conditions of extraction points (key, time, payment) | human decision pending (only one Locke door this time) | .docx 3.3 still a question |
| F-123 | Raid preparation: flow for choosing the destination, loadout, bringing supplies | proposed (only map choice) | .docx 7.5 |
| F-124 | Death: the tablet is not lost, items in the safe box are kept | proposed | .docx 3.3, 9.1 |
| F-125 | After death, whether everything else is lost, where to respawn | human decision pending | game-loop.md section 4 |
| F-126 | Building only in the base | implemented (whether this is the final rule [to confirm]) | game-loop.md flow 2, section 4 |
| F-127 | Traders, currency, economy loop | proposed (how many traders, what they sell [to fill in]) | .docx 6.4, 6.5 |
| F-128 | Task system (delivery, kills, transporting valuables, installation) | proposed | .docx 8.5 |
| F-129 | Exploration elements: key doors, safes, password computers | proposed | .docx 8.4 |

### K. Presentation, audio, other
| ID | Feature | Status | Evidence |
|---|---|---|---|
| F-130 | Landing dust (Assignment 6; only in the test map) | tested | `test_landing_dust_config.gd` (157), `test_landing_dust_events.gd` (27) |
| F-131 | Light dust (Assignment 6; only in the test map) | tested | `test_light_dust_config.gd` (110), `test_light_dust_state.gd` (41) |
| F-132 | Assignment 3 assets: chair, two computer desks, two boxes, tablet | tested | `a3_asset_check.gd` (55) |
| F-133 | V key toggles vsync (debug) | implemented | `debug/vsync/` |
| F-134 | Looping start-menu music, stops after pressing Start | human decision pending (style [to fill in]) | CONCEPT, game-loop.md section 2 item 2 |
| F-135 | No music in raids, only sound effects; footsteps by floor material | proposed | .docx 11.2 |
| F-136 | HUD (.docx: not thought through, for now only shows stamina) | human decision pending | .docx 10.1 |
| F-137 | Art for the menus, build menu, raid selection screen (default buttons now) | proposed | game-loop.md section 3 |
| F-138 | Windows desktop export preset (excludes `tests/`) | implemented (export succeeded, package listing and scene node counts checked, the exported build starts; not in the automated tests; I played a whole round of the exported build myself on 2026-12-21) | TEST-REPORT section 8, `export-logs/` |

**Total:** tested 60, implemented 20, proposed 45, human decision pending 13 (138 items in all; counting method in Appendix B).

---

## 13. Non-goals
| Not doing | Source |
|---|---|
| Big world / open world | .docx 1.6 |
| PvP | .docx 1.6 |
| Pausing in-game | .docx 10.4 |
| Base NPCs (for now) | .docx 7.1, 7.6 |
| Helmet slot (head hits do no extra damage, armour covers the whole body) | .docx 9.1 |
| Not this time (Assignment 10): bullet damage, death, crafting bench, carried weight, faction testimony and tasks | A10 brief sections 1, 5; game-loop.md |
| Reading any media during a raid | .docx 5.1, 5.4 |
| Drone close-range zone (directly below is a blind spot) | enemy-ai.md |

## 14. Technical
- **Engine:** Godot 4.7.2.stable, GDScript, Forward+, Jolt Physics, Windows D3D12. 1 unit = 1 metre, protagonist 1.6 m, origin at the feet.
- **Main scene:** `res://game/boot/boot.tscn`. Autoloads: `GameFlow` (`game/game_flow.tscn`), `GearService`, `FileService`.
- **Input actions:** `move_forward/back/left/right`, `sprint`, `jump`, `aim`, `tablet`, `interact`, `inventory_rotate`, `build`, `toggle_debug_view` (`project.godot`).
- **Collision layers:** 1 world, 2 character bodies, 3 hitboxes (`world/physics_layers.gd`). A new Area3D must not be on layer 1, or it blocks bullets.
- **Architecture rules (CLAUDE.md):** no hard-coded data (definition Resource + instance), query points / central calculations / signals split three ways, state changes only through fixed functions, presentation does not decide state (muting does not change the game), backend + raid two layers, body + brain, every app can be lifted out on its own, three-layer boundary.
- **Saves:** exported build: `save\` under the folder where the exe is (decided by me on 2026-12-21, so it moves with the game folder wherever it goes); running in the editor: `user://save/` (Windows: `%APPDATA%\Godot\app_userdata\project_survival_shooting\save\`), JSON, numbers converted back to integers on reading.
- **Tests:** `./scripts/run-test.sh <test> 60` (`--fixed-fps 60`, headless); the wrapper script points `APPDATA` to `scratch-appdata/` and compares the real save folder before and after.
- **Export:** `export_presets.cfg` ("Windows Desktop", F-138); when adding nodes inside an instance, the instance must have "Editable Children" turned on, or they are lost on export (TEST-REPORT section 8); Assignment 9's exercise projects `teach/starter|solution` (in the Assignment 9 folder) are copies of the whole project.
- **Human judgement and automated tests kept apart:** picture, feel and fun can only be judged by a human; tests only prove the few things the assertions say.

## 15. Risks
Only those already in the records are listed, nothing made up.

| ID | Risk | Source | How it is handled now |
|---|---|---|---|
| R-1 | Obstacles with a top at about 1.87–2.0 m get the drone stuck so it never arrives | enemy-ai.md "known problems" | Decided by me on 2026-12-15 not to fix; check again when adding new obstacles |
| R-2 | Only about 1 cm between the drone and the side of a column; route changes easily get it stuck | enemy-ai.md | Patrol points placed by me by hand |
| R-3 | Feet slide when running (the walk animation borrowed and played 4× faster) | player-tablet.md | Solved on 2026-12-21: `run` connected (F-08); only a little slide remains in the moment of speeding up or slowing down |
| R-4 | Locke preinstalled, test tablet number hard-coded; must be changed back for the real game | locke.md, file-system.md | `test_file_service.gd`, `test_file_menu.gd` to be changed together then |
| R-5 | Building recipe amounts are all 0 (2026-12-21), raid-map materials are placeholder numbers | game-loop.md section 3 | Waiting for the spreadsheet |
| R-6 | Landing dust's `visibility_aabb` too small since r1 | CLAUDE.md Assignment 6 upload record | [to confirm] whether it still exists |
| R-7 | Adding 10 drones in one frame gives a 99th percentile of about 2.9–3.1 ms (gunshots playing in the same frame) | enemy-ai.md | In the game a scene has only 1; printed only, not asserted |
| R-8 | Tests included in the exported package | A10 brief section 6 prediction 7 | Checked on 2026-12-21: 0 files from `tests/` in the listing |
| R-9 | `.translation` errors on the first import of a fresh clone (second is clean) | A10 brief section 6 | On record |
| R-10 | The test protagonist is placed directly at positions, so it cannot prove "can walk there" or that the picture is right | `test_game_loop.gd` file header | I play it myself (on 2026-12-21 I said I had played it and saw no problems apart from the animation) |

**Scope reminder (Zelda's CORE > 40%):** I have not yet marked which features are CORE, so this ratio cannot be calculated [to fill in].

## 16. Open questions
Listed by source; all are my design, Claude does not answer them for me.

**Blank or still a question in the .docx:**
1. Target players (1.2) [to fill in]
2. Number, positions and conditions of extraction points (3.3) [to fill in]
3. Concrete effects of an injured body part (3.2.1) [to fill in]
4. Survival stats table: what bleeding, fractures, stamina, hunger and thirst, radiation and poison gas do, how to reduce them, how to recover (3.4) [to fill in]
5. Key binding table (3.1) [to fill in]
6. How much each gun proficiency level adds (4.6) [to fill in]
7. Contents of the three tables for peripherals, storage and media (5.3.1, 5.3.2, 5.4) [to fill in]
8. Where music comes from, whether it can play during a raid, whether it attracts enemies; descriptor file format (5.7) [to fill in]
9. Currency sinks (6.4) [to fill in]; how many traders, what they sell and buy, whether there are reputation levels (6.5) [to fill in]
10. What facilities can be built, what materials they need, what functions they bring (7.2) [to fill in]; how repairs work back at base, what they consume (second half of 7.4) [to fill in]
11. Raid preparation flow and screen (7.5) [to fill in]
12. Sizes in the map design principles (8.1), map list (8.2) [to fill in]
13. Enemy kinds table other than the scavenger (8.3.1) [to fill in]
14. Progression curve (9.3) [to fill in]
15. HUD (10.1), tablet interface layout (10.2), backpack and trade interface layout (10.3) [to fill in]
16. Main art colour palette (11.1 still a question) [to fill in]
17. Milestone completion criteria, estimated time (12.2) [to fill in]; "do later" list (12.3) [to fill in]
18. Appendix B references, Appendix C numbers and formulas [to fill in]
19. Main powers / factions (2.2 only names the Scarecrow's Gun and scattered survivors; GDD 2.2 factions [to fill in])

**"Things not decided yet" in the game-map:**
20. After death, whether everything apart from the tablet and the safe box is lost, where to respawn [to confirm] (game-loop.md)
21. Whether building is only in the base [to confirm] (game-loop.md)
22. Positions and amounts of materials in the raid map [to confirm] (game-loop.md)
23. Recipe materials and amounts for the small box and large box [to fill in] (game-loop.md)
24. Maximum health; hand counted as forearm, foot as lower leg, neck as head, hip as abdomen [to confirm] (health.md)
25. How enemy body parts are divided (health.md) [to fill in]
26. Weight level numbers (inventory.md) [to fill in]
27. Contents of the item "description" column and "max stack" column (inventory.md) [to fill in]
28. Data for the chest rig, belt pouch, safe box; tags for the USB drive (inventory.md) [to fill in]
29. Which slots the left column's equipment page has; whether worn gear can be dragged to the left column; the safe box placed below the backpack in the middle column; whether to open the backpack when there is no room (inventory.md) [to confirm]
30. Death rule "anything in the safe-box slot is not lost / not dropped" (an idea Claude wrote into the spreadsheet) [to confirm]
31. How long searching lasts, how long alert lasts, how attention is raised during alert, whether more people are sent (enemy-ai.md) [to fill in]
32. How distant drones save CPU (enemy-ai.md)
33. Appearance, art style, size and mechanics of the three enemy kinds (enemy-art.md) [to fill in]
34. What to use as the desktop background (tablet-os.md) [to fill in]
35. How a save recognises the same world, compares old and new, how each player's things are recognised (file-system.md) [to confirm]
36. In multiplayer, whether one computer desk can take several tablets (file-system.md) [to confirm]
37. Volume labels of USB drives and optical discs (file-system.md) [to fill in]; where the computer desk is in the base, how the tablet and USB drive are plugged in (file-system.md) [to fill in]
38. How big each kind of drive is (file-operations.md) [to fill in]; how players make read-only files, where deleted read-only files can be found again (file-operations.md) [to fill in]
39. Where each lock's data lives (now in the inspector; consider a table when there are more locks) (locke.md)
40. Start-menu music style (CONCEPT) [to fill in]; when boss battle music stops (CONCEPT) [to fill in]; whether there is background music back at base (CONCEPT) [to confirm]

---

## Appendix A: test list (2026-12-21, `after-pack/summary.tsv`, the whole suite run twice before repacking, runs 1 and 2 identical)
| Test | Passed | Failed | Features covered |
|---|---|---|---|
| `a3_asset_check.gd` | 55 | 0 | F-132 |
| `cost_drone_brains.gd` | 6 | 0 | F-99 |
| `screen_glow_check.gd` | 29 | 0 | F-13, F-14 |
| `test_drone_audit.gd` | 14 | 0 | F-100 |
| `test_drone_brain.gd` | 51 | 0 | F-90–F-94, S-9 |
| `test_file_menu.gd` | 71 | 0 | F-27, F-33, F-35 |
| `test_file_operations.gd` | 105 | 0 | F-33, F-34 |
| `test_file_service.gd` | 38 | 0 | F-31, F-32, F-34, S-10 |
| `test_game_loop.gd` | 125 | 0 | F-12, F-108–F-113, F-116, F-117 |
| `test_human_equipment.gd` | 34 | 0 | F-57 |
| `test_human_health.gd` | 55 | 0 | F-69–F-71 |
| `test_inventory_app.gd` | 86 | 0 | F-58, F-59 |
| `test_inventory_grid.gd` | 86 | 0 | F-56, F-58 |
| `test_inventory_world.gd` | 87 | 0 | F-53, F-60, F-61, F-71 |
| `test_keypad_lock_panel.gd` | 44 (including one summary line) | 0 | F-13, F-53, F-78, F-79 |
| `test_landing_dust_config.gd` | 157 | 0 | F-130 |
| `test_landing_dust_events.gd` | 27 | 0 | F-03, F-130 |
| `test_layer_boundaries.gd` | 48 | 0 | S-6 |
| `test_light_dust_config.gd` | 110 | 0 | F-131 |
| `test_light_dust_state.gd` | 41 | 0 | F-54, F-131 |
| `test_locke_flow.gd` | 30 | 0 | F-83 |
| `test_locke_in_tablet.gd` | 28 (including one summary line) | 0 | F-80, F-84 |
| `test_locke_math.gd` | 10 | 0 | F-82 |
| `test_locke_signal.gd` | 8 | 0 | F-81 |
| `test_mome_window.gd` | 70 | 0 | F-41, F-42, F-44 |
| `test_save_files.gd` | 83 | 0 | F-112, F-113, F-115 |
| `test_tablet_os.gd` | 30 | 0 | F-24, F-25, F-32 |
| `test_tablet_sounds.gd` | 18 | 0 | F-13, F-16, F-19 |
| `test_walk_animation.gd` | 31 | 0 | F-01, F-02, F-07, F-08 |
| Assignment 9 exercise starter E1 / E2 / E3 | 5 / 9 / 5 | 2 / 1 / 1 (left on purpose, should fail) | Teaching project, not a game feature |
| Assignment 9 exercise solution E1 / E2 / E3 | 7 / 10 / 6 | 0 | Teaching project |

`tests/cost_effects.gd` (Assignment 6's particle cost script) has been moved into the working project and has exit code 0 in this summary; it only prints timing numbers (see PERFORMANCE.md section 3.2) and has no pass / fail checks, so it is not counted toward any tested item.

## Appendix B: feature IDs by status
Counting method: each row of section 12 counts as one item (F-01–F-138); for rows with a note in brackets (for example "tested (material positions are placeholders [to confirm])"), the label before the bracket counts. The mechanics in section 6 and the S / G / C IDs in sections 7–11 are the same things seen from another angle and are not counted separately.
- **tested:** F-01, 02, 03, 07, 08, 12, 13, 14, 16, 19, 24, 25, 27, 31, 32, 33, 34, 35, 41, 42, 44, 45, 46, 53, 54, 56, 57, 58, 59, 60, 61, 69, 70, 71, 78, 79, 80, 81, 82, 83, 84, 90, 91, 92, 93, 94, 99, 100, 108, 109, 110, 111, 112, 113, 115, 116, 117, 130, 131, 132
- **implemented:** F-04, 05, 15, 17, 18, 21, 22, 29, 30, 43, 55, 72, 95, 96, 97, 98, 114, 126, 133, 138
- **proposed:** F-06, 09, 10, 11, 20, 26, 28, 36, 37, 38, 39, 40, 47, 48, 50, 51, 62, 64, 65, 66, 67, 68, 73, 74, 77, 85, 86, 87, 88, 89, 101, 102, 103, 104, 105, 118, 119, 120, 123, 124, 127, 128, 129, 135, 137
- **human decision pending:** F-23, 49, 52, 63, 75, 76, 106, 107, 121, 122, 125, 134, 136

## Appendix C: places where the .docx and the current game disagree (listed for me; Claude did not change the .docx)
1. **Pillars:** .docx 1.4 has four; CONCEPT has three ("small and complex maps" is street-fighting design in .docx 3.2.2, not a pillar; the .docx's pillar 3 "finding new things as progression" and pillar 4 "loadout freedom" are not in CONCEPT).
2. **Drive letters:** .docx 5.2 says "the tablet is drive C, the computer is drive D, USB drives etc. are drives E, F, G"; the game follows Linux, with no drive letters; the tablet's own storage is the root (decided by me on 2026-11-24/25, CLAUDE.md rule 7b).
3. **Health:** the .docx 3.4 table says "Health: total health; death when it reaches zero"; the game has 11 body parts, no total health, death only when the head or chest reaches 0 (me, 2026-12-17, health.md).
4. **Carried weight:** .docx 6.2 second paragraph "above the full limit you cannot walk... both legs lose a little health"; the game-map decided "however heavy, you can still walk; never completely unable to walk", and health loss is not done this round (me, 2026-12-18, inventory.md item 4; the game-map says the old sentence in the second paragraph of 6.2 has not been changed).
5. **Enemy AI states:** .docx 8.3.2 has normal / questioning / alert / spotted / engaging; the game has patrol / suspicious / spotted (firing happens inside spotted, no separate "engaging"), search and alert come later; the game-map also sets the order "search → alert → patrol", and the .docx has no "search".
6. **Enemy kinds:** the .docx 8.3.1 table has only "human scavenger"; the only enemy in the game is the patrol drone (spreadsheet "enemies" sheet `patrol_UAV`), which the .docx does not mention.
7. **Extraction:** extraction points in .docx 3.3 are still a question; the game has decided "Locke door + automatic extraction after a full 10 seconds behind the door".
8. **Building:** .docx 6.6 says all crafting is at crafting benches, and the game starts with a basic crafting bench and a basic computer desk; this time the game builds directly with B, with no crafting bench (a temporary approach decided by me on 2026-12-20), and the game does not start with those two either.
9. **Software names:** in .docx 5.5.2 the starting memo app is called "Forget-Me-Not", the starting messaging app "Grenade", and Locke "Locke Unlock System"; in the spreadsheet and the game they are "thought pad" `MOME_APP` and "Locke Decryption System" `LOCKE_UNLOCK_APP`, and there is no "Grenade"; the spreadsheet also has the USO rhythm game, which the .docx does not mention. (By the rules the spreadsheet wins; this is only a reminder.)
10. **How Locke is obtained:** .docx 5.5.2 lists it under "collectible software"; the game now preinstalls it (for testing, to be moved onto a USB drive later).
11. **Built-in system software:** .docx 5.5.1 has backpack, tasks, chat, music player; in the game the backpack is built in, tasks, chat and music player do not exist, and the thought pad is preinstalled on the test tablet but not on newly created tablets.
12. **HUD:** .docx 10.1 "only shows stamina"; the game has no stamina; the screen shows interaction prompts, the extraction countdown and save warnings.
13. **Shooting:** .docx 4.1 "shooting is allowed only while aiming"; the game can aim, but the protagonist cannot fire at all.
14. **MVP (.docx 12.1):** guns, in-raid tasks, death drops, traders, computer peripherals and media, pure-entertainment mini-games are all missing; following my decision on 2026-12-20, the Assignment 10 loop first builds "pick up materials → extract → build".
15. **Start screen:** CONCEPT says the protagonist "sits on a bench"; in the game the protagonist first sat on the edge of the central platform with legs hanging toward the tracks (decided by me on 2026-12-20 from storyboard panels 1 and 2); on 2026-12-21, after looking at it, I changed it to sitting on the steps down from the platform to the tracks and standing straight up. This item is CONCEPT versus the game, not the .docx.
16. **Reference games:** .docx 1.2 has Escape from Tarkov, Metal Gear, Monster Hunter; the Assignment 8 pitch used Subnautica, Abiotic Factor, MGS (CLAUDE.md memory). Only a reminder; it does not affect the game.

## Revision history
- 2026-12-21: version 1, drafted by Claude from the .docx, the spreadsheet, all 12 game-map files, the A10 brief, CONCEPT and summary.tsv. To be settled after I review it; translated into English in one pass once final.
- 2026-12-21 (night): updated by Claude for that evening's changes: F-08 running → tested, F-12 changed to sitting on the steps, F-138 export → implemented; M-01, M-13, M-14, technical, risks R-3 / R-8, Appendix A (switched to after-export), Appendix B, Appendix C item 15 changed with them. Totals became tested 60, implemented 20, proposed 45, pending 13.
- 2026-12-21 (morning): updated by Claude for the changes before repacking: M-13 and F-117 (material amounts all 0, parts crate, graphics card / CPU [to be decided]), F-07 (not played in the air, neither hand swings while holding the tablet), C-1, R-5, evidence numbers switched to `after-pack` (`test_game_loop` 125, `test_walk_animation` 31). Status totals unchanged.
