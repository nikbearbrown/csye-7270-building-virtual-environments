# The Little Flame Witch — Game Design Document

**Version 2.0 · 2026-11-21** · Zhefan Zhang (zhefan-z) · CSYE 7270 final project

Updated from my Assignment 4 GDD (submitted on Canvas as a PDF, 2026-10-15; a copy is in `pitch/A4-GDD.pdf`) to the final project's size: a vertical slice of two to three short levels instead of five chapters, a simpler story, and no save system. The sections follow the course GDD tool's sixteen sections plus art and sound, as Assignment 8 asks. claude.ai drafted the text from my answers and my Assignment 4 GDD; every decision in it is mine. **Built** marks what exists in my game today (`zhefan-z/assignment-7`, `840b501`); everything else is a plan, written as "will".

## Vision (the game in brief)

**The Little Flame Witch** is an HD-2D cave action game: the player aims fireballs with the mouse to fight through a cold cave. **The goal** is to reach the bottom of the cave and defeat the great wolf that guards it. A run is two to three short levels; falling into a pit or losing all HP sends the witch back to the start of the level or the last campfire, and beating the great wolf ends the game.

*This game is a short action run for players who like aiming and reading enemies, that delivers the feeling of a small fire in a big dark through mouse-aimed fireballs against wolves that warn before they strike.*

## 1. Design pillars

1. **Your fire is the only warmth.** The cave is cold and low-saturation; only fire and what fire makes safe are warm on screen.
2. **Every failure is fair.** Every danger warns before it strikes, and the heavier the penalty, the easier the challenge.
3. **Readable at a glance, even muted.** The player always knows where she is, what hit her and whether her shot landed.
4. **Small witch, big threat.** She is fragile but capable; the final enemy is far bigger than her.

## 2. Core gameplay loop

- **Moment to moment:** move, jump, aim and fire; read a wolf's growl and decide whether to shoot it early (cancelling its lunge) or step out of reach.
- **In one sitting:** clear a level → reach the campfire and its chest → the next level → the great wolf.
- **What brings the player back:** a run is short, so the reason to replay is a cleaner run: fewer hits, more lunges cancelled.

## 3. Player experience goals

- The player should feel **small but capable** when an early fireball cancels a wolf's lunge mid-growl.
- The player should feel **safe and warm** when she reaches a campfire after a fight.
- The player should feel **tension** when the great wolf's entrance fills the screen.
- The player should feel **relief** when the great wolf is beaten and the cave falls quiet.

## 4. Core mechanics

| Action | Input | What it does | At the edges | Status |
|---|---|---|---|---|
| Move | A / D or the arrow keys | Runs left and right | Stops at walls | **Built** |
| Jump | Space, W or Up | Jumps over pits, rocks and wolves | From the ground, or within 0.08 s of running off an edge; a press up to 0.10 s before landing still counts; no double jump | **Built** |
| Aim | Mouse | A crosshair shows where the fireball goes | — | **Built** |
| Cast | Left mouse | Fires a fireball toward the cursor | Stopped by walls; a hit during a wolf's growl cancels its lunge | **Built** |
| Heal | A key still to be chosen | Restores HP | Only after it is found in the first chest | Will |
| Interact | E | Opens a chest, rests at a campfire | Only when standing beside it | Will |
| Lose and restart | — (R restarts after a clear) | A pit or 0 HP shows the reason on the HUD, then the level reloads | Back to the level start; the last campfire once campfires exist | **Built** (restart at level start) |

## 5. Systems

- **Wolves:** a state machine (patrol, growl, lunge, recover) with a phase table in frames: growl 31 ticks, lunge 22, recover 36. A hit during the growl cancels the lunge. **Built**, pinned and edge-tested in Assignment 7.
- **The great wolf:** the same state machine scaled up, with more HP, a longer, clearer warning and its own entrance. Will.
- **Hazards:** spikes and a rolling boulder that warn before they hurt. Will.
- **Health:** 5 HP shown as hearts in the HUD; the hurt tint, a blink and 1.0 s of invulnerability after a hit (**Built**); the heal spell refills it (will).
- **Campfire:** a rest point and the restart point for the rest of the level; no saving. Will.
- **Camera and light:** an HD-2D camera following the witch; the fireball is a moving light. Will.

## 6. Progression

There is no levelling and no equipment. The witch changes in one way: the **heal spell**, found in the chest beside the campfire at the end of level 1. Difficulty rises by level: more wolves, then spikes and the boulder, then the great wolf.

## 7. World and environment

One cold cave under a mountain, told in **two to three short levels**; the exact number will depend on progress, and the last level is always the great wolf's den.

1. **Cave mouth:** first wolves, easy pits; ends at the campfire and the chest with the heal spell.
2. **Deeper tunnels** (if there are three levels): more wolves, spikes and the rolling boulder.
3. **The den:** the great wolf.

The world's one rule: warmth comes only from fire, so lit places are safe places.

## 8. Narrative

A simple story, told in four short, skippable scenes with portraits: the witch goes down into the cave with the only flame she has; she rests at a campfire after the first fight; the great wolf tells her to turn back; after the fight it lets her pass. There is no larger plot in the final project. (Assignment 4 had a longer story about a Great Hearth; I cut it to fit a short slice.)

## 9. Characters

- **The Little Flame Witch (player):** white twin tails with red ribbons, red eyes, a blue witch hat, a staff tipped with a red crystal (drawn as a red orb in the portraits). Pixel sprite in play (**Built**), generated portraits in dialogue (concept).
- **Wolves (enemies):** grey cave wolves that growl before they lunge. **Built**.
- **The great wolf (boss):** the same kind of wolf, much larger, with glowing eyes; it speaks before and after the fight. Will; a generated concept portrait exists.

## 10. Art direction

- **Style:** HD-2D: 2D pixel sprites standing in a lit, low-poly 3D cave, seen from a tilted camera.
- **Palette:** a cold blue-grey cave; warm colour only on fire and what fire makes safe (from Assignment 2).
- **References** (games I played; techniques only, no assets): Octopath Traveler's depth of field and lighting; Hollow Knight's atmosphere and boss entrances.
- **The look, planned:** tilt-shift depth of field; bloom; volumetric fog and light shafts; the fireball as a moving light; dust, drips, glowing moss and glinting crystals; my Assignment 3 rock, crystal and chest in the level; sprites lit by the scene; hit-stop, camera shake, impact flash and sparks; a boss title card; a lit title screen.
- **The art itself:** the pixel sprites (Assignment 2, Built), the four-frame run cycle and wolf lunge rig (Assignment 7, Built), the 3D props (Assignment 3, Built), the cave lights and embers (Assignment 7, Built), and generated concept portraits for the dialogue (Gemini 4, concept).

## 11. Sound and music

- **Music:** a cave theme generated with Lyria in Assignment 2, cut into a seamless loop (**Built**). A boss theme and a quieter campfire theme will be added.
- **Sound effects:** cast, wolf defeated, hurt, fail and clear, generated with Stable Audio Open 1.0 in Assignment 2 (**Built**). The great wolf's growl, the boulder's rumble and a campfire crackle will be added.
- **What they do for the player:** each event has its own sound, so hurt and fail never sound alike, and the game reads with the eyes off the screen. Sound follows game state; it never decides it.

## 12. Feature list

| Must | Should | Could |
|---|---|---|
| The 3D cave with sprites placed in 3D and the HD-2D camera | The heal spell, the chest and the campfire | A third level |
| Move, jump, aim and cast in 3D | Spikes and the rolling boulder | Volumetric fog and light shafts |
| Wolves with growl, lunge and the growl cancel | The four story scenes with portraits | Dust, drips, moss and crystal glints |
| Two levels from title screen to end screen | Depth of field, bloom, the fireball as a light | Hit-stop, camera shake, impact flash |
| The great wolf boss | Sprites lit by the scene | The boss title card and a lit title screen |
| HP, fail and restart | | |
| The Windows build and a test report a stranger can rerun | | |

**Smallest playable version:** one 3D cave room where the witch runs, jumps and fires at one wolf, with my existing behaviour pin passing against it.

## 13. Out of scope

- No multiplayer.
- No save system: the levels are short, and a campfire is only a rest and restart point.
- No levelling, equipment or shops.
- No web export: Windows desktop only.
- None of Assignment 4's later chapters, extra spells or extra bosses.

## 14. Technical requirements

- **Engine:** Godot 4.7.2-stable, GDScript, Forward+ (Vulkan).
- **Export target:** Windows desktop (.exe in a zip).
- **Frame rate target:** 60 fps at 1080p on my RTX 5060 Laptop GPU, measured with Godot's profiler, not claimed.
- **From greybox to finished:** rooms will be blocked out with boxes first; then low-poly pieces built in Blender from basic shapes (my Assignment 3 rules: metres, origin at the base, exported as .glb); sprites shown as camera-facing Sprite3D billboards.
- **Verification:** behaviour pinned before every change, edge tests at phase boundaries, headless checks through my test wrapper, human checks for what they cannot see.

## 15. Risks

- **Moving the 2D game into 3D** could break the movement, collision and state machines that already work. I will test it on one room first, judged by whether my Assignment 7 pin still passes; if it does not, I keep the 2D gameplay layer and make the 3D cave the backdrop.
- **Scope:** three levels may not fit. The plan already allows two.
- **Cost of the look:** volumetric fog and depth of field may miss 60 fps; each is measured, and the costliest is dropped first.

## 16. Open questions

- 2D gameplay with a 3D backdrop, or 3D bodies held to a plane? I will find out with the one-room test.
- Two levels or three? I will decide after the first level is playable.
- Will the pixel sprites read well under depth of field and coloured light? I will check it in captures from the first room.

---

## Assignment 10 update (2026-12-12): what exists now

*Added 2026-12-12 by Claude Code (agent) at Zhefan's request; everything above this line is the Assignment 8 GDD
(version 2.0, 2026-11-21) and is kept as written. This section follows Walker's GDD prompt (`prompts/zelda-gdd.md` in
github.com/nikbearbrown/walker, read at commit `a596b23b1533c090ea9a862512c2da0e95340e0e`, 2026-11-21; that file says
it was superseded on 2026-09-18 by Walker's `gdd/` skill and is kept as the earlier prose version): stable IDs, and each
item labelled by what the evidence shows. It records the design as built; it changes none of Zhefan's decisions.*

**Labels.** **Proposed**: in the design, not built. **Implemented**: in the game's code and scenes, with no automated
check of its own. **Tested**: implemented and checked by a committed test through the real game loop (input only for
the A10 tests). **Human-checked**: Zhefan played it and recorded the check (PLAYTEST files). **Human decision pending**:
built or not, it waits on a decision or a play check by Zhefan. **Dropped**: decided against (the reason is given).
Tests are under `walker-magic-zhefan/tests/`; the counts and rates are in `TEST-REPORT.md`.

**Game revision.** Branch `zhefan-z/assignment-10`; the game's state is the commit this section is committed in.
Engine Godot 4.7.2-stable, Forward+, Windows desktop; physics 60 ticks per second.

### A10.1 Vision and pillars

Unchanged (sections Vision and 1). Two design facts changed since version 2.0: the game is two levels (level 1 and the
boss room), and the 3D cave is a backdrop behind 2D gameplay, the fallback named in section 15 (Zhefan's decision,
CHANGE-BRIEF section 4b).

### A10.2 Player-experience goals

| ID | Goal (section 3) | Status | Evidence |
|---|---|---|---|
| G1 | Small but capable: an early fireball cancels a lunge | Tested; human-checked | the small wolf: `test_wolf`, `test_pin_behaviour`; the great wolf's red interrupt: `test_boss_rules` (R3), `test_move_feedback` ("INTERRUPT!"); PLAYTEST-2026-12-09 |
| G2 | Safe and warm at a campfire | Dropped | the campfire was dropped (CHANGE-BRIEF section 6) |
| G3 | Tension at the great wolf's entrance | Implemented; human decision pending | the before scene (`test_story_scenes`); the boss title card was dropped (section 6); whether the entrance creates tension is a play judgement not recorded |
| G4 | Relief when the great wolf is beaten | Implemented; human-checked in part | the fall's burst and shake (run 5, PLAYTEST-2026-12-12 second session), the after scene, the end screen (`test_end_screen`) |

### A10.3 Mechanics

| ID | Mechanic | Input | Rules (units) | Status | Evidence |
|---|---|---|---|---|---|
| M1 | Move | A / D, arrows | 110 px/s; ground accel 900 px/s² | Tested | `test_player`, `test_pin_behaviour` |
| M2 | Jump | Space, W, Up | apex 60 px; coyote 0.08 s; buffer 0.10 s | Tested | `test_player`, `test_state_transitions` |
| M3 | Aim and cast | mouse, left click | fireball 260 px/s; cooldown 0.35 s in level 1, 0.70 s in the boss room (revision 4) | Tested; human-checked | `test_cast`, `test_boss_cooldown`; PLAYTEST-2026-12-12 (first session asked for the longer interval) |
| M4 | Dash (new, revision 6, `6a37a5646`) | Shift | 6 ticks (0.10 s), 60 px, the way she moves or else faces; no gravity during it; cannot be hurt during it; 120 ticks (2.0 s) cooldown; none while paused, in a story scene or a menu | Tested; played by Zhefan in the exported game, a dash through a lunge (`PLAYTEST-2026-12-12.md`, third session); whether it makes the game easy again is D1, still open | `test_dash` at 30, 60, 144 |
| M5 | Hide behind the rock (revision 5) | move | she is drawn behind the rock, which turns half transparent while she overlaps it; the rock stops her fireballs and the great wolf's body, not her | Tested; human-checked | `test_rock_hiding`, `test_boss_rock_sight`; PLAYTEST-2026-12-12 second session |
| M6 | Heal | — | — | Dropped | time (CHANGE-BRIEF section 6) |
| M7 | Interact (chest, campfire) | — | — | Dropped | time; the chest appears in the 3D Gallery |
| M8 | Lose and restart | R; automatic reload | pit or 0 HP reloads the room after 1.2 s; R after a clear or the wolf's fall | Tested | `test_flow`, `test_boss_entry` |

Edge cases of M4, each checked by `test_dash`: a dash into the great wolf's lunge costs no HP and passes through it; a
dash started at the wind-up's first tick is over before the lunge arrives and costs 2 HP; Shift on a story scene closes
or advances it like any key and never dashes; Shift with the pause menu open does nothing then or after resuming.

### A10.4 Systems

| ID | System | Status | Evidence |
|---|---|---|---|
| S1 | Small wolves: patrol, growl, lunge, recover; growl cancel | Tested (A7 pin) | `test_pin_behaviour`, `test_anim_edges` |
| S2 | The great wolf: a behaviour tree (A9), with chase-stop hysteresis 60/72 px, pause-safe wind-up, the rock blocking its sight from inside | Tested; human-checked | `test_boss_rules`, `test_boss_hysteresis`, `test_boss_pause`, `test_boss_rock_sight`; PLAYTEST-2026-12-09 |
| S3 | Health: 5 hearts, hurt tint, blink, 1.0 s invulnerability | Tested | `test_hurt_tint`, `test_player` |
| S4 | Best time (persistence): `{"version":1,"best_ticks":N}` at `user://best_time.json`; missing, corrupt, newer and unwritable cases | Tested; human-checked (quit and relaunch, PLAYTEST-2026-12-12 first session) | `test_save_*` |
| S5 | Read-the-move feedback (new, revision 6): "INTERRUPT!" on a stagger, "ARMOURED" on a gold-armour hit, 45 ticks | Tested; both texts seen in play by Zhefan (`PLAYTEST-2026-12-12.md`, third session; D2) | `test_move_feedback` at 30, 60, 144 |
| S6 | Two cooldown bars above the witch (revision 6; the fireball bar keeps run 4's ready-cue meaning) | Tested; both bars readable in Zhefan's play (`PLAYTEST-2026-12-12.md`, third session; D2) | `test_dash`, `test_boss_cooldown` |
| S7 | Hazards: spikes, rolling boulder | Dropped | time |
| S8 | Campfire rest point | Dropped | time |

### A10.5 World, narrative, characters

| ID | Item | Status | Evidence |
|---|---|---|---|
| W1 | Level 1 (cave mouth) | Tested | the A7 pin and every A2-A7 suite |
| W2 | The boss room (the den), the rock as a hiding place | Tested; human-checked | `test_boss_entry`, `test_rock_hiding` |
| W3 | The 3D Gallery: the A3 rock, crystal and chest, the mage walkable, the rock's box collider | Tested; human-checked | `test_gallery`; PLAYTEST-2026-12-12 first session |
| N1 | Three story scenes (opening, before, after) with the A8 portraits | Tested; human-checked | `test_story_scenes`, `test_session`; PLAYTEST-2026-12-12 first session |
| N2 | The tips card before the before scene (revision 6) | Tested; seen in play by Zhefan (`PLAYTEST-2026-12-12.md`, third session; D2) | `test_tips_card` at 30, 60, 144 |
| N3 | The campfire scene | Dropped | with the campfire |
| C1-C3 | The witch, the wolves, the great wolf | Implemented | sprites (A2), the wolves' run cycle (A10, below), portraits (A8 art, generated) |

### A10.6 Art direction and sound

| ID | Item | Status | Evidence |
|---|---|---|---|
| A1 | HD-2D cave backdrop (a real 3D cave behind the 2D layer) in the boss room, level 1 and the title | Implemented; human-checked | every suite unchanged after it (HANDOFF runs 4, 5); PLAYTEST-2026-12-12 second session |
| A2 | Depth of field, fog, light shafts, fire lights, crystal glints | Implemented; human-checked | run 5 (`8ee902143`, `b0ebc6eb9`, `7fb24ffc5`) |
| A3 | Fireball light, impact sparks, a short camera shake on a hit and on the fall, the fall's burst | Implemented; human-checked | run 5; PLAYTEST-2026-12-12 second session |
| A4 | Both wolves' run cycle, from the lunge's two poses | Tested (structure); human-checked | `test_clip_lunge`, `test_boss_structure`; PLAYTEST-2026-12-12 second session (`72d0cfe97`, `9e53dad52`) |
| A5 | The dash trail (the A7 afterimage method, for the witch) | Implemented; human decision pending (Zhefan's record names the dash, not its trail: `PLAYTEST-2026-12-12.md`, third session) | `features/player/dash_afterimage.gd`; screenshot `screenshots/feel_dash_trail.png` |
| A6 | Hit-stop, a boss title card | Dropped | CHANGE-BRIEF section 6 |
| A7 | Sprites lit by the scene | Changed | the sprites stand in front of the 3D cave, not inside it (section 6) |
| SND1 | Music and five sound effects (A2) | Tested | `test_audio`, `test_sound_triggers` |
| SND2 | Boss theme, growl, boulder rumble, campfire crackle | Proposed (not built) | none |

Asset sources and licences are in `SOURCES.md`. Generated assets: the portraits (Gemini, labelled generated in the
credits), the A2 sprites (Gemini), the music (Lyria), the sound effects (Stable Audio Open 1.0).

### A10.7 Features (section 12), with what happened

| Feature (section 12) | Tier | Status |
|---|---|---|
| The 3D cave with sprites placed in 3D and the HD-2D camera | Must | Changed: a 3D cave behind 2D gameplay, with a following camera (A1) |
| Move, jump, aim and cast in 3D | Must | Changed: in 2D, in front of the 3D cave (M1-M3) |
| Wolves with growl, lunge and the growl cancel | Must | Tested (S1) |
| Two levels from title screen to end screen | Must | Tested (`test_session`: title, opening, level 1, boss room, end screen, by input) |
| The great wolf boss | Must | Tested; human-checked (S2) |
| HP, fail and restart | Must | Tested (S3, M8) |
| The Windows build and a test report a stranger can rerun | Must | Export: see `TEST-REPORT.md` (release export made by Claude Code; played by Zhefan: A10.9's evening update, `PLAYTEST-2026-12-12.md`, third session). Report: `TEST-REPORT.md`. The clean-clone rerun: pending |
| The heal spell, the chest and the campfire | Should | Dropped (time); the chest is in the 3D Gallery |
| Spikes and the rolling boulder | Should | Dropped (time) |
| The four story scenes with portraits | Should | Changed: three scenes (N1), plus the tips card (N2) |
| Depth of field, bloom, the fireball as a light | Should | Implemented (A2, A3) |
| Sprites lit by the scene | Should | Changed (A7) |
| A third level | Could | Dropped |
| Volumetric fog and light shafts | Could | Implemented (A2) |
| Dust, drips, moss and crystal glints | Could | Implemented in part: dust and embers, crystal glints (run 5); no drips or moss |
| Hit-stop, camera shake, impact flash | Could | Camera shake and impact sparks implemented; hit-stop dropped |
| The boss title card and a lit title screen | Could | Lit title screen implemented (run 5); title card dropped |
| Dash, read-the-move feedback, cooldown bars, tips card | — | Added in revision 6, not in the A8 pitch (M4, S5, S6, N2) |

### A10.8 Out of scope, technical, risks (sections 13-15), revisited

- **Save system:** section 13 said none; Zhefan decided to save one thing, the best fight time (CHANGE-BRIEF section 3,
  S4). Still no saving of progress.
- **Technical:** Godot 4.7.2, GDScript, Forward+; the Windows export preset is committed (`export_presets.cfg`).
  Frame time: `PERFORMANCE.md` (measured at 640 x 360 from scripted runs, not at 1080p in the exported game; the 1080p
  target of section 14 is not measured).
- **Risk "moving the 2D game into 3D":** resolved by the fallback: 2D gameplay, 3D backdrop. Every earlier suite kept its
  count through runs 4 and 5 (HANDOFF).
- **Risk "cost of the look":** measured, `PERFORMANCE.md`.

### A10.8b Design reason: the rock, the cooldowns and the best time (human decision, Zhefan's)

*Added 2026-12-12 evening from Zhefan's words after playing the exported game (`PLAYTEST-2026-12-12.md`, third
session). Label: **human decision** (Zhefan's), with automated evidence beside it, not in place of it.*

> "If you hide behind the rock and wait for the cooldowns, the best time gets longer. To get a good time you have to
> combine the skills (dash, interrupt, reading the armour), not just hide."

The rock (M5) is safe: the great wolf cannot follow and its lunge stops at the rock. But it stops her fireballs too, and
the boss-room interval is doubled (M3), so hiding only buys time. The best time (S4) is what rewards risk: a fast
time needs the interrupt (G1, S5), reading the gold armour (S5) and the dash through a lunge (M4). The game was not
changed for this; it describes why the existing rules fit together.

Supporting evidence, scripted, not a person's play: the run-5 audit `audit_hide_and_shoot` (900 ticks, `logs/a10-run5/after-hiding-rewrites/`): standing at the far
  side or behind the rock never wins (wolf HP 10 after 21 casts at 30 fps and 22 at 60 and 144, the logs' `casts` field), and standing on the open floor
  clicking does not win either (wolf HP 2, player HP 1 at 60). The input-only fights that do win peek out and step back
  behind the rock: `tests/save_fight.gd`'s "fast" fight falls on tick 631 (10.52 s) and its "slow" one on 775 (12.92 s);
  the same "fast" fight fell on 451 (7.52 s) before revision 5, when fireballs still crossed the rock (HANDOFF runs 4
  and 5).

### A10.9 Open questions and pending human decisions

- *Update 2026-12-12 evening (PLAYTEST-2026-12-12.md, third session): D2, D3 and D4 are done by Zhefan's play of the
  exported game (bars readable, both texts seen, the warnings readable with the sound off; the full session; the edge
  of sight and coming out during a chase, "it reacted as I expected"). D1 is not answered in those words; A10.8b
  records how Zhefan sees the skills and the best time.*
- **D1.** Does the dash make the game easy again? Built to the numbers in revision 6; not yet played (pending).
- **D2.** Are "INTERRUPT!" and "ARMOURED", the two bars and the tips card readable at normal speed with the sound off?
  Screenshots exist (`screenshots/feel_*`); done by Zhefan's play: bars readable, both texts and the tips card seen, the warnings readable with the sound off (`PLAYTEST-2026-12-12.md`, third session).
- **D3.** The exported game: launch, a full session, the menus, quit Done by Zhefan: a full session by keyboard from the title to the end screen, pausing, resuming, quitting and relaunching (`PLAYTEST-2026-12-12.md`, third session).
- **D4.** The great wolf at the edge of its sight, and reappearing while it searches: checked by Zhefan in the exported game, "it reacted as I expected" (`PLAYTEST-2026-12-12.md`, third session)
  (CHANGE-BRIEF section 1's AI element; the automated rules are in `test_boss_rules`).
- **D5.** The far-side damage gap noted in A9 (a still player far away killed the wolf during its gold wind-up): since
  revision 5 the rock stops her fireballs, and the audit (`audit_hide_and_shoot`, HANDOFF run 5) measured that a
  player standing at the far side or behind the rock never wins (wolf HP 10 after 21-22 casts at 30, 60, 144);
  `test_boss_rules`' far-shooter check asserts it. Closed by the rock, as measured; whether the fight is now too hard
  from the open floor is a play judgement (the run-5 audit's open-floor clicker did not win either: wolf HP 2-3).
