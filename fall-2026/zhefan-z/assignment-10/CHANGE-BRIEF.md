# CHANGE-BRIEF — Assignment 10: finishing The Little Flame Witch

Zhefan Zhang (zhefan-z) · 2026-12-12 · game `walker-magic-zhefan`, from Assignment 9 at `b0bc5a2f`

**Authorship.** Every decision here is mine: the export target and downloading the templates, what is saved, the 3D gallery, which pitch items to finish (including the HD-2D cave as a backdrop and the story scenes), no tag. claude.ai drafted the text, the save rules (from Module 15's corrected rules), the test contract and the predictions from those decisions; I accepted them. Dated revisions go below.

**Versioning.** No `a10` tag: the course repository is shared, and per-student tags are not used (the instructor, 2026-10-09), as in Assignments 3–9. The submitted commit SHA on branch `zhefan-z/assignment-10` identifies the version; the clean-clone check clones that branch and checks out that commit.

## 1. The element: the great wolf's behaviour tree, finished

**Technique unchanged** from Assignment 9: a behaviour tree written from scratch (`features/ai/bt/`) that is the great wolf's whole decision-making. It already runs in real play: level 1's CLEARED screen leads, with Enter, to the boss room. Finishing it means it keeps doing its job with the new systems live around it:

- **the title menu and the pause menu:** the tree must not tick while the game is paused, and a wind-up paused halfway must resume with the same remaining ticks;
- **persistence:** defeating the wolf records the fight's time; the tree must not know about saving;
- **the restart and the end screen:** R after the wolf falls, and the new end screen, must start a fresh fight with a fresh tree;
- **the wolves' run cycle** (pitch item, below): an animation change only; the tree's decisions must not change.

**Scenes it works in:** `game/boss_room.tscn` (both sides of the rock), reached from level 1 and from the title menu's Continue/Start flow. The `teach/` greybox projects keep their own tree and stay as they are.

**The Module 14 minimum for a behaviour-tree character**, checked in the first run: at least three behaviours with tree priorities (Die, Stagger, Attack, Hit chase, Sight chase, Patrol: yes); **hysteresis where a boundary could flicker** (the 160 px lunge range: to be inspected; if a player standing at 160 px can make it switch between Pause/Chase and Telegraph tick by tick, I will add a margin, for example enter at 160 px and leave at 176 px); a **read-only state property** that tests read instead of internals (to be confirmed).

## 2. The test contract

Tests read only: the great wolf's read-only state and its HP; positions of the wolf and the player; the player's HP; the HUD's visible text; which scene is current; the focus owner in a menu; the save file's contents at the path the test set. Tests move the player only through `Input.parse_input_event` and fire only through mouse events. They never call the tree's tick, a decision function, the save code's internal functions, or a menu button's `pressed` handler directly; a menu is driven by key events (`ui_up`, `ui_down`, `ui_accept`, `ui_cancel`, Esc). Frame-counted tests run at a pinned rate (`60`, and the boss rules also at `30` and `144`); audio tests keep their earlier modes.

## 3. Save rules (written before any code)

**What:** the best time to defeat the great wolf, from entering the boss room to the wolf's DEAD tick.

- **Path:** `user://best_time.json` by default; the path is a property the save code reads, so a test can inject its own. On Windows `user://` is `%APPDATA%\Godot\app_userdata\<project name>\`.
- **Format:** JSON, `{"version": 1, "best_ticks": <int>}` — whole physics ticks at 60 Hz, so no float rounding; the HUD shows it as seconds with two decimals.
- **Reading, in this order:** read the file; parse it; read `version` **before any other field**.
  - **Missing file:** no best time yet; no warning; playable.
  - **Corrupt** (not JSON, not an object, `version` missing or not an integer, `best_ticks` missing, not an integer, or not positive): warn once on the HUD and in the log; treat as no best time; playable. The corrupt file is kept, renamed `best_time.corrupt.json`, the first time a new best is saved.
  - **Newer version** (`version` > 1): warn; show no best time; **never overwrite it**, whatever else happens this session; playable.
  - **Valid:** the whole file is validated before the live best time changes.
- **Writing:** only when a fight's time beats the best (or there was none) and the file is not a newer version: write `best_time.json.tmp`, then rename it over `best_time.json`.
- **Unwritable** (the folder or file cannot be written): warn; keep the new best in memory for this session; playable.
- **Tests:** a test-mode session saves nothing unless the test sets a path; tests set paths inside a scratch folder; one test asserts the real save folder is unchanged. **Backstop on Windows:** every test run with `APPDATA` pointed at `../scratch-appdata`; whether Godot honours that override on this machine is checked first and recorded, before relying on it.

## 4. The front door

- **Title screen** (the new main scene): Start, 3D Gallery, Quit — `Button`s with `accessibility_name`, focus on Start set when the scene starts (`grab_focus.call_deferred()`), the best time shown if there is one.
- **Pause menu** on Esc during play: Resume, Restart, Title, Quit, keyboard only, focus on Resume when it opens; Esc again resumes.
- **End screen** after the great wolf falls: the fight's time, the best time and whether it is new; Enter returns to the title.
- **Title screen art:** my generated witch portrait over the cave, labelled generated in the credits.
- **Story scenes:** three short, skippable scenes with my generated portraits in a dialogue box: the opening (the witch, curious), before the great wolf (the wolf snarling, the witch determined), and after it falls (the wolf calm, the witch victorious). One or two lines each; any key advances, Esc skips. The tree does not tick while a scene is open.
- **3D Gallery:** the Assignment 3 prop room (rock, crystal, chest) with the mage as before, now walkable, with the rock's box collider stopping her: this is where the Assignment 3 Blender assets and a 3D collision live in the finished game. Esc returns to the title.

## 4b. The HD-2D cave (my game's look)

Both rooms get a **real 3D cave behind the 2D gameplay**, the boss room first, then level 1 with the same cave pieces once the boss room passes my look check; the fallback my Assignment 8 pitch named for the 2D-to-3D risk: the gameplay layer (bodies, collision, the tree, every test) does not change; a 3D scene is rendered behind it.

- **What:** low-poly cave walls and floor built in Godot from primitives, with my Assignment 3 rock, crystal and chest (`.glb`) placed in it; a cold cave light and warm fire lights; depth of field and fog; a 3D camera that follows the player's x so the cave moves with parallax behind the pixel sprites.
- **Must not change:** every test's result; the 2D scene's node paths; gameplay. Visual only.
- **Evidence:** every suite unchanged; frame time measured with and without the backdrop on the RTX 5060 Laptop GPU; my look check in play (readable at normal speed with the sound off, sprites not lost against the cave).
- **Level 1:** the same backdrop, reusing the boss room's cave pieces. Level 1 is what Assignment 7's pin and most earlier tests load, so its node paths and every tick of every test must stay the same; its Assignment 7 torch lights, embers and colour grade stay in front of the backdrop, and I check again that the mage and the wolf stay readable against it (Assignment 7 measured the robe-to-cave contrast at 3.07). If time runs short, level 1 keeps its 2D background and the ledger says so.

## 5. Export

- **Target:** Windows Desktop. **Renderer:** Forward+ (Vulkan), the one I built on. **No renderer change**, so no earlier feature is put at risk; decals, compute shaders, particle trails and SDF collision all stay supported on Forward+.
- **Preset:** `export_presets.cfg` committed, excluding `tests/`, `teach/`, `youtube/`, `logs/` and `*.md`; no credentials (`.godot/export_credentials.cfg` never committed).
- **Templates:** installed by me on 2026-12-12 through the editor's Export Template Manager (Official Releases mirror), **Windows x86_64 only**, not the full set (about 1.3 GB); they live in the editor's template folder, not the repository.
- **State I expect to claim:** **export-ready**: a release export to `build/windows/`, launched and played by me, its SHA-256 recorded; the package kept out of git.

## 6. The pitch ledger (my Assignment 8 "will exist" list, with my predictions)

| Will exist (A8) | Predicted |
|---|---|
| The two to three 3D cave levels and the HD-2D camera | **Changed**: two levels (level 1 and the boss room), gameplay in 2D; both rooms have a real 3D cave behind the 2D gameplay, with a following camera, depth of field and lights (section 4b) |
| The sprites placed in 3D | **Changed**: in both rooms the sprites stand in front of the 3D cave rather than inside it; in the 3D Gallery the mage is a billboard inside the A3 prop room |
| The look (GDD section 10) | **Changed**: depth of field, fog and fire lights in the 3D cave behind both rooms; the cave lights, embers and lunge afterimage (A7) and the red/gold telegraph and stagger flash (A9); hit-stop, camera shake and a boss title card dropped |
| The four story scenes in the game | **Changed**: three scenes (opening, before and after the great wolf); the campfire scene is dropped with the campfire |
| The heal spell | **Dropped** (time) |
| The great-wolf boss | **Delivered** (A9, now finished) |
| Spikes and a rolling boulder | **Dropped** (time) |
| The chest-and-campfire rest point | **Dropped** (time); the chest appears in the 3D Gallery |
| A title and an end screen | **Delivered** (this assignment) |
| The Windows export | **Delivered** if the release export runs (this assignment) |
| A test report for the slice | **Delivered** (`TEST-REPORT.md`) |

**Also finishing (my A9 known limitation):** a **run cycle for both wolves**, keyed on the Assignment 7 cutout rig (front and rear pivots), so no new art. This changes the small wolf's animation, which Assignment 7's pin compares tick by tick. **Why it may change:** both wolves visibly slide on one frame, which I saw in my Assignment 9 playtest. **What must not change:** every wolf's state, position, HP and timing. The re-pin is its own commit, after I have watched it in play, as in Assignment 7.

## 7. Predictions

- **The gap my Assignment 9 tests do not cover (the audit will probe it):** the player hides behind the rock right after hitting the wolf. The wolf chases on the hit (R8) without line of sight, reaches the rock, and is within 160 px but not "visible", so the attack branch never fires; I predict it stands at or on the player for the rest of the 180 ticks without attacking or patrolling. Nobody specified what a hit-chase should do when it arrives without sight. A second probe: a player standing exactly at the 160 px boundary.
- **Where the existing tests' runs will save once persistence exists:** test-mode sessions save nothing, by rule. But I predict that `test_boss_rules.gd` (R7 kills the wolf) and `test_boss_entry.gd` would record a best time through game code if that rule were missing; the real-folder test and the `APPDATA` backstop are there to catch it.
- **Files a fresh-clone import will create that are not committed:** `.godot/` in each of the three projects (ignored), and `.uid` files for any new script or resource that was not imported before committing; the clean-clone check will list them with `git status --short`.
- **Without templates:** `--export-release` fails with a "no export template found" error naming the 4.7.2 template path; `--export-pack` succeeds, because it needs no templates.

**Predicted failure cases, and the checks:**

1. A boss test records a best time into the real `user://` (hash the real save folder before and after the whole suite).
2. On Windows, renaming the temporary file over an existing save fails, leaving only `best_time.json.tmp` (a round-trip test that saves twice and reads back).
3. After returning from the pause menu or a game, no menu button has focus, so the keyboard does nothing (a test reads the focus owner after each scene start and after resume).
4. Pausing during a wind-up changes its length (a test pauses for 30 ticks mid-telegraph and asserts 45 unpaused telegraph ticks).
5. The export pack ships `tests/`, `teach/`, `youtube/` or logs (the pack listing).
6. The run cycle changes more than the animation in the small wolf's pin (a diff of the pin's fields).
7. Adding the backdrop to level 1 changes a node path or a tick in Assignment 7's pin (the pin and every earlier suite rerun after it).
8. The 3D backdrop makes the pixel sprites hard to read, or costs enough frame time to matter (my look check; frame time with and without it).
9. A story scene left open lets the tree tick, or input during it moves the player (a test opens a scene and asserts the wolf's state and the player's position do not change).


## Revision 2026-12-12 — after the first run's inspection (`HANDOFF.md`)

What the inspection found, and my decisions. The original sections above stay as written; where this revision differs, it wins.

- **Read-only state.** The great wolf has no read-only state property: `state`, `hp` and `armoured` are plain variables, and the Assignment 9 tests read the blackboard and the clip and set `hp` as a fixture. **Decision:** add read-only getters (`ai_state`, `ai_hp`, `ai_armoured`) that new tests read. The Assignment 9 tests stay as they are.
- **Hysteresis.** The 160 px lunge boundary cannot flicker: once a wind-up starts, the attack branch is committed for 109 ticks. The **60 px chase-stop distance** has no margin, so the chase speed can switch on and off every tick (the behind-the-rock case). **Decision:** the chase stops inside 60 px and starts again only beyond 72 px. This changes no Assignment 9 rule, and the A9 rules test must still pass unchanged.
- **Pause.** Already correct: in a scratch probe at 30, 60 and 144 fps, pausing during a wind-up froze the tree's tick count and the clip, and the wind-up still got its 45 unpaused ticks. **Decision:** keep it, and make that probe a committed test.
- **The fight's time** is counted in the boss room's own physics callback (`Engine.get_physics_frames()` keeps counting while paused), from the room's start to the wolf's `defeated` signal; the tree knows nothing about it.
- **Saving is opt-in.** A session saves only if its save path is set, and only the title screen's game start sets the real path; any scene a test loads directly has no path and saves nothing. That also covers `test_boss_entry`, which loads the boss room with test mode off. **Backstop:** every test run sets `APPDATA` to `E:/7270/scratch-appdata` (outside the repository). Verified on this machine in the first run: `user://` is `C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic/`, and with `APPDATA` overridden it moved to the scratch folder and the real folder stayed unchanged. **Also found:** Godot writes its own log files into the real folder on every headless run, even with no save code (10 during the baseline), so the "real folder unchanged" check holds only with the backstop on, and the test says so.
- **`project.godot` may change** for this assignment (the title screen as the main scene, menu input actions, the export), with every earlier suite rerun after each change.
- **Menu input.** Esc, Enter and Space are each bound to a game action and to a default `ui_*` action. **Decision:** menus move focus with the arrow keys or W/S, activate with Enter, and go back with Esc; **Space must never activate a menu button**, so a jump press cannot click one.
- **3D Gallery.** The A3 rock has no collider and the mage is a `Sprite3D`, and two earlier suites read the A3 scene. **Decision:** a new gallery scene instances the A3 prop room, adds a box collider to the rock and a walkable body for the mage in the new scene only; the A3 scene and its suites stay unchanged.
- **Run cycle, corrected prediction.** My prediction 6 was wrong: the Assignment 7 pin records no animation, so a run cycle cannot show in it and nothing needs re-pinning. What does change are two Assignment 7 suites that assert which clips show the rig (`test_clip_lunge`, `test_anim_structure`), and possibly the A9 boss structure test once the great wolf gets a rig (it is one sprite today). **Decision:** the small wolf's run cycle is a gallop keyed on its existing rig (cut from the lunge pose, no new art); the great wolf gets the same rig nodes. Those assertions change in their own commit, **after my look check in play**, with every old and new expected value listed in the commit and in `TEST-REPORT.md`; no assertion about states, positions, HP or timing changes.

## Revision 2 (2026-12-12, after run 2's report)

- **My prediction 1 did not hold.** After a hit, the wolf does not stand by me behind the rock: it chases, walks into the rock, and attacks (wind-up at tick 96 from 143 px; from hiding, tick 70 from 118.5 px). The reason Claude Code gave: the rock blocks nothing, so the wolf walks into it; its eye ends up inside the rock box, and a sight ray that starts inside a shape ignores that shape by default, so it sees through the rock. This is the audit's finding against the A9 code, kept as recorded.
- **Decision: fix it.** The rock must block the wolf's sight even when the wolf's eye is inside it. The fix is the smallest one that does this (for example `hit_from_inside` on the sight query), in its own commit, with a regression test driven by input only. The rock still blocks only sight (no body collision); that stays a known limit. Every A9 suite must keep its count; if any assertion would change, stop and ask me. The audit is rerun after the fix and its output kept beside the first one, so the before and after are both on record.
- **The hysteresis premise was wrong.** The wolf never stood 60-72 px away behind the rock. A 60-72 px chase happens only while I blink after a hit. The hysteresis stays (it stops the chase from switching on and off each tick), and `test_boss_hysteresis` sets `player.invulnerable = 30.0` at the start to reach that band. I accept this as a **test fixture** (setting up the scene, not reading internals); the test header and TEST-REPORT say so and why.
- **Claude Code's readings of section 3, accepted:** a `version` below 1 counts as corrupt; `5.0` counts as a whole number because Godot reads every JSON number as a decimal; a time equal to the best is not a new best; paused ticks are not counted. The last one was read from the scene file only, so it gets a test once the pause menu exists (Esc during a timed fight).
- **Rename on Windows (Godot 4.7.2):** renaming the tmp file over an existing save works and leaves no tmp; over a read-only file it fails, keeps the old content, and the save code removes the tmp. My predicted failure case 2 (only the tmp left) did not happen. Whether the replace is one step is not known.

## Revision 3 (2026-12-12): the rock stops the great wolf

- The rock stops the great wolf's body, including its lunge; the player and small wolf pass through. It is a layer only the great wolf collides with; "the rock does not stop the player" stays a known limit.
- The A9 assertions this changes are approved, exactly six, each rewritten to the new behaviour and never deleted: the four R8 checks, `test_boss_entry`'s `rock-is-a-sight-blocker-only` (layer 32 -> 96), and the walk_in lunge distance (more than 150 px -> stopped by the rock at 45.75 px, the player still loses 2 HP). They go in their own commit, with old and new values in the message and in HANDOFF.
- `test_boss_hysteresis` moves to the open floor, so the wolf's eye does not start inside the rock.
- `test_boss_rock_sight` asserts the rule: no wind-up while I stay hidden; patrol after the hit chase ends.
- The lunge-passes-the-rock variant was measured and not taken: it failed the seeded-pause check at 144 fps, unexplained. It is recorded in HANDOFF as a finding.

## Revision 4 (2026-12-12, after my playtest)
- In the boss room only, the mage's fireball interval is doubled.
  Level 1 keeps its interval, so Assignment 6 and 7 tests and the
  pin stay as they are. Boss-room tests whose expected times or
  casts change are rewritten in their own commit with old and new
  values; each fight must still be winnable by input alone.
- The player can see when the next fireball is ready (a small cue on
  the staff or the HUD), readable with the sound off.
- The boss room's rock looks like a rock, made from my Assignment 3
  rock, matching its collider exactly; gameplay unchanged.
- The 3D Gallery stays, with one line on entry saying it shows the
  game's 3D assets from Assignment 3 with real 3D collision.
- The HD-2D cave backdrop (section 4b) is how my 3D assets reach the
  levels.

## Revision 5 (2026-12-12, after my look check of run 4)
- The rock is a hiding place. The witch can walk behind it; she is
  drawn behind it and the rock turns half transparent while she
  overlaps it, so she stays visible. The great wolf is too big to
  follow (revision 3). Fireballs are stopped by the rock, so hiding
  is only defence: to attack, she has to come out. The doubled
  interval stays.
- The run cycle looked like the body's front and back halves
  twitching. Try once more with the body in one piece: the whole
  wolf bobs with its stride, leans forward a little, squashes and
  stretches. If that still looks wrong to me, the run cycle is
  dropped and the ledger says so.
- The look is still too plain, and level 1 has no backdrop yet. My
  aim since Assignment 8: look lavish by simple means, in the
  effects and the backdrop, in the HD-2D spirit (Octopath
  Traveler's light and depth; the glowing particles and foreground
  silhouettes of games like Ori and Hollow Knight). Gameplay,
  timing and every test result stay as they are; readability with
  the sound off comes first; frame time is measured.

Revision 5, addendum (2026-12-12): the run cycle alternates the lunge's gathered and stretched poses, reaching about half as far and at a slower rhythm than the lunge.

## Revision 6 (2026-12-12, after my look check)
The game reads well but plays thin. Two small additions for control
feel, chosen because they add a new key or are visual only, so no
earlier test presses or reads them:
- **Dash** on Shift, in both rooms: a very short burst (about
  0.10 s, about 60 px) in the direction she faces or moves,
  invulnerable only while it lasts, so passing through the great
  wolf's lunge needs exact timing; a long cooldown (about 2.0 s), so it cannot be spammed
  and the game does not get easy again; the Assignment 7 afterimage
  reused as its trail. No dash while paused, in a story scene or in a
  menu.
- **Read-the-move feedback**, visual only: a fireball that hits
  during the red wind-up and staggers the wolf shows "INTERRUPT!";
  one that hits the gold armour shows "ARMOURED". Short floating
  text, readable with the sound off.
- **Two cooldown bars**, side by side above the witch's head in both
  rooms: one for the fireball, one for the dash, each with a small
  icon (a flame, a dash arrow), filling as the cooldown recovers and
  glowing briefly when full. The fireball bar keeps the run 4 cue's
  meaning (ready exactly when a click would cast), so
  test_boss_cooldown still reads what it read.
- **A tips card before the great wolf's dialogue**: when she enters
  the boss room, before the before-scene, one short skippable card
  teaches both: "Shift: dash. You cannot be hurt while dashing; dash
  through its lunge." and "Hit it during the red warning to
  interrupt it. Gold means armoured: dodge instead." Same keys as
  the story scenes; the tree does not tick while it is open.
The tips card adds a step before the before-scene, so the story and
session tests' key sequences may need one more key press: that is
the only earlier change allowed, in its own commit with old and new
values.
Not in my A8 pitch: the ledger lists them as added.
