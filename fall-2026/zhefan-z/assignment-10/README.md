# The Little Flame Witch (walker-magic) — Assignment 10: the finished game

Zhefan Zhang (zhefan-z) · CSYE 7270 Fall 2026 · *written 2026-12-12 by Claude Code (agent) from the records; the
Assignment 9 README is kept unchanged below the divider.*

- **Project:** walker-magic (folder `walker-magic-zhefan`), the game Zhefan has built since Assignment 2.
- **Starting point:** Assignment 9 at `b0bc5a2f` (copied as `00e171313`).
- **Engine and renderer:** Godot 4.7.2-stable (official build `ed1daf0bf`), **Forward+** (Vulkan), unchanged; Windows
  desktop. 640 × 360 viewport in a 1280 × 720 window.
- **Credits:** `SOURCES.md` (every asset, model, tool and person), `LICENSE` (MIT for Zhefan's own parts; what is not theirs
  keeps its own terms). The portraits are generated (Gemini) and labelled so in the title's credits line; the sprites are generated too
  (`SOURCES.md`).

## What Assignment 10 finished

- **The front door:** a title screen (Start, 3D Gallery, Quit, the best time), a pause menu (Resume, Restart, Title,
  Quit), an end screen with the fight's time and the best, three skippable story scenes with Zhefan's portraits and a
  tips card before the great wolf; keyboard only.
- **The great wolf's behaviour tree, finished:** read-only state for tests, a 60/72 px chase-stop hysteresis, pause-safe
  wind-ups, the rock that blocks its sight even from inside and stops its body; the rock is a hiding place (she is
  drawn behind it, it stops her fireballs, so hiding is only defence).
- **Persistence:** the best fight time, `{"version": 1, "best_ticks": N}` at `user://best_time.json`, with the missing,
  corrupt, newer-version and unwritable cases handled (CHANGE-BRIEF section 3).
- **The HD-2D cave:** a real 3D cave behind the 2D gameplay in the boss room, level 1 and the title, with the A3 rock,
  crystal and chest in it, depth of field, fog, light shafts and fire lights.
- **Feel:** a dash (Shift), "INTERRUPT!" and "ARMOURED" feedback, two cooldown bars above the witch, both wolves' run
  cycle, the boss-room fireball interval doubled.
- **3D Gallery:** the A3 prop room, walkable, with the rock's box collider stopping her.
- **The Windows export:** preset "Windows Desktop", release exported and launched.

## Run it

From a clone (Windows, Git Bash). The course repository has long file names: set `git config --global core.longpaths
true` before cloning.

```bash
git clone --branch zhefan-z/assignment-10 <course-repository-url> csye-7270-course
cd csye-7270-course/fall-2026/zhefan-z/assignment-10
<godot> --headless --path walker-magic-zhefan --import     # once: a fresh copy has no .godot cache
<godot> --path walker-magic-zhefan                         # the game, from the title screen
```

`scripts/run-test.sh` line 6 holds the path to Godot on Zhefan's machine; change it to yours.

**Export** (needs the Godot 4.7.2 Windows export templates, installed through the editor's Export Template Manager):

```bash
mkdir -p build/windows
<godot> --headless --path walker-magic-zhefan --export-release "Windows Desktop" ../build/windows/walker-magic.exe
./build/windows/walker-magic.exe
```

`build/` is ignored by git; the package is not committed.

## Controls

| Key | Action |
|---|---|
| A / D or Left / Right | move |
| Space, W or Up | jump |
| mouse | aim |
| left click | cast a fireball |
| **Shift** | **dash** (0.10 s, about 60 px, cannot be hurt while it lasts; 2 s cooldown) |
| Esc | pause menu; again to resume; in a story scene, skip |
| any key | advance a story scene or the tips card |
| Up / Down or W / S, Enter, Esc | menus (Space never activates a menu button) |
| Enter | on level 1's CLEARED screen, enter the boss room |
| R | restart after a clear or after the great wolf falls |
| F3 | the great wolf's AI debug view |
| M / N | mute music / sound effects |

## Checks

From this folder in Git Bash. Every run sets `APPDATA` to a scratch folder so no test can touch the real save folder:

```bash
export APPDATA=E:/7270/scratch-appdata          # any folder outside the repository
```

| Command (`./scripts/run-test.sh <file> <rate> [timeout]`) | Time mode |
|---|---|
| `test_a3_assets`, `test_audio`, `test_cast`, `test_flow`, `test_player`, `test_sound_triggers`, `test_wolf`, `test_materials`, `test_fireball_impact_config`, `test_fireball_trail_config` | 60 |
| `test_clip_run`, `test_clip_lunge`, `test_clip_flicker`, `test_anim_structure` | 60 |
| `test_hurt_tint`, `test_fireball_impact`, `test_fireball_trail` | 30, 60, 144 |
| `test_pin_behaviour`, `test_afterimage`, `test_state_transitions` | 30, 60, 144 |
| `test_anim_edges` (timeout 300) | 30, 60, 144 |
| `test_boss_structure`, `test_boss_entry` | 60 |
| `test_boss_rules`, `test_boss_debug`, `test_boss_pause`, `test_boss_hysteresis`, `test_boss_rock_sight`, `test_boss_cooldown`, `test_rock_hiding` | 30, 60, 144 |
| `test_dash`, `test_move_feedback`, `test_tips_card` | 30, 60, 144 |
| `test_save_roundtrip`, `test_save_missing`, `test_save_corrupt`, `test_save_newer`, `test_save_unwritable`, `test_save_pause_time`, `test_save_isolation` | 60 |
| `test_title_menu`, `test_pause_menu`, `test_story_scenes`, `test_end_screen`, `test_gallery`, `test_session` | 60 |
| `../audit/audit_hide_after_hit.gd` | 60 |
| `../audit/audit_hide_and_shoot.gd` | 30, 60, 144 |
| `cost_effects.gd 60 300`; `COST_RUN=<1..3> cost_boss.gd 60 300` | 60 (cost) |

```bash
./scripts/run-test.sh test_boss_rules.gd 60                               # one suite at one rate
bash scripts/run-all.sh logs/my-run                                         # everything, with SUMMARY.txt
GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_sequence.gd 60      # must pass (ex2_selector, ex3_condition too)
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh ex1_sequence.gd 60      # must fail on an assertion
```

Final counts: 46 suites, 80 test runs, 0 failures (`TEST-REPORT.md` section 2).

## State claimed

**Export-ready.** The evidence: the release export to `build/windows/` (`walker-magic.exe` 109,127,680 bytes, SHA-256
`82ad37c2…afeb3`; `walker-magic.pck` 6,191,668 bytes, `8a170403…1dbc`), launched by Claude Code with exit 0 on Forward+;
the pack listing shows nothing from `tests/`, `teach/`, `youtube/`, logs or documents (`TEST-REPORT.md` section 5).
**Played by Zhefan** (the update below). **The clean clone:** run after this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note.

**Update, 2026-12-12 evening** (added after run 6, from `PLAYTEST-2026-12-12.md`, third session): **Zhefan has
played the exported game**: a full session by keyboard from the title to the end screen, the pause menu, quitting and
relaunching with the best time on the title, dying and starting again, the 3D Gallery, the tips card, the dash and
both feedback texts, with the sound on and off. Zhefan also checked the great wolf by hand (the edge of its sight;
coming out while it still chased): "it reacted as I expected". **State claimed: export-ready, verified by Zhefan's
play.** The films: below. The ledger's Windows export: delivered and played.

## The pitch ledger

| Will exist (A8 pitch) | Outcome |
|---|---|
| Two to three 3D cave levels and the HD-2D camera | **Changed**: two levels, 2D gameplay with a real 3D cave behind (FRICTIONAL A10, "The HD-2D cave") |
| The sprites placed in 3D | **Changed**: in front of the cave; inside the 3D Gallery (same entry) |
| The look | **Changed**: DOF, fog, shafts, lights, embers, sparks, camera shake; hit-stop and title card dropped (FRICTIONAL A10, "The look") |
| The four story scenes | **Changed**: three, plus a tips card (FRICTIONAL A10, "Story scenes") |
| The heal spell | **Dropped** (time) |
| The great-wolf boss | **Delivered** (`test_boss_*`, playtests) |
| Spikes and a rolling boulder | **Dropped** (time) |
| The chest-and-campfire rest point | **Dropped** (time); the chest is in the 3D Gallery |
| A title and an end screen | **Delivered** (`test_title_menu`, `test_end_screen`, `test_session`) |
| The Windows export | **Delivered** (release exported and launched by Claude Code; played by Zhefan, `PLAYTEST-2026-12-12.md`, third session) |
| A test report for the slice | **Delivered** (`TEST-REPORT.md`) |

**4 delivered, 4 changed, 3 dropped.** Against the brief's predictions (section 6): the camera shake was predicted
dropped and is built; hit-stop and the boss title card stay dropped; the run cycle is delivered; the dash, the
read-the-move feedback, the cooldown bars and the tips card are added, not in the pitch.

## Films

Two films, narrated by Liam (AI voice, Kokoro `am_onyx`), made by Claude Code with Brutalist's `godot-walkthrough` and
`godot-gdd` workflows and the Walker modifier; native 3840 × 2160 at 30 fps, H.264 with AAC stereo; the outro is
spoken. Both show game source **`57df00642`**: gameplay is scripted-input capture, labelled on screen with that
revision, and replays and held frames are labelled. Zhefan watched both final exports in full, opened both links in a
private window, and listened to film 2's Verdict at normal speed (`HANDOFF.md`, run 8). The MP4s are not in git.

| | Walkthrough: *The Little Flame Witch, Played From Launch* | GDD: *The Little Flame Witch: Why It Is Built This Way* |
|---|---|---|
| Link | https://drive.google.com/file/d/1AvSvpwNFQT6uH3NsqBl5T6zf4u44OL7i/view?usp=sharing | https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing |
| File | `claude-liam-walker-magic-zhefan-a10-walkthrough.mp4` | `claude-liam-walker-magic-zhefan-a10-gdd.mp4` |
| Duration | 8:44.7 (524.733 s) | 11:07.7 (667.700 s) |
| Bytes | 165,670,609 | 85,266,482 |
| SHA-256 | `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5` | `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76` |
| Records | `youtube/claude-liam-walker-magic-zhefan-a10-walkthrough/` | `youtube/claude-liam-walker-magic-zhefan-a10-gdd/` |

## Known limitations

- The rock stops the great wolf and her fireballs, not her body (she can stand behind it).
- Revision 6 was played by Zhefan in the exported game (the tips card, both bars, a dash through a lunge, both
  feedback texts); whether the dash makes the game easy again (`GDD.md` D1) is not answered in their words.
- Not measured: the exported game's frame time, 1080p (`PERFORMANCE.md`).

---

*Assignment 9's README follows, unchanged (divider added 2026-12-12).*

# walker-magic — Assignment 9: a behaviour tree for the great wolf

Zhefan Zhang (zhefan-z) · CSYE 7270 Fall 2026

- **Project:** walker-magic (folder `walker-magic-zhefan`), the game I have built since Assignment 2; working title *The Little Flame Witch*.
- **Starting point:** Assignment 7 at `840b501` (copied unchanged as `0f67e4f6`).
- **Engine:** Godot 4.7.2-stable, Forward+ (Vulkan), Windows desktop.

## What this assignment added

- **A behaviour tree written from scratch** (`walker-magic-zhefan/features/ai/bt/`): a Sequence that remembers its running child, a Selector that tries its children from the top every tick and resets the branch it leaves, condition and action leaves, a blackboard.
- **The great wolf** (`features/boss/`), whose whole decision-making is that tree, in a new **boss room** (`game/boss_room.tscn`) reached from level 1's CLEARED screen with **Enter**. It patrols, chases when it sees you far away or is hit, winds up (red), lunges, recovers, and staggers when hit during the wind-up; after one stagger its next wind-up is armoured (gold) and has to be dodged. Two scenarios: the open floor, and behind the rock that blocks its sight.
- **A debug view**, toggled with **F3**: the active path, the current leaf, the 160 px range circle, the line-of-sight ray (red when blocked) and ARMOURED.
- **Tests** through the real loop at 30, 60 and 144 fps, six mutations each caught, and a cost measurement (`TEST-REPORT.md`).
- **The teaching package** in `teach/`: a standalone `starter/` and `solution/`, three exercise checks, `TUTORIAL.md`, `DEBUGGING.md`, `REPORT.md`, a tryout record, a walkthrough record, and an MIT licence.

## Run it

```bash
# the game, from level 1 (Enter on the CLEARED screen goes to the boss room)
<godot> --path walker-magic-zhefan
# straight into the boss room
<godot> --path walker-magic-zhefan res://game/boss_room.tscn
```

A fresh copy has no `.godot` cache: import once first (`<godot> --headless --path walker-magic-zhefan --import`). On Windows, set `git config --global core.longpaths true` before cloning the course repository.

**Controls:** A/D or the arrow keys move; Space, W or Up jump; the mouse aims; left click casts; **F3** toggles the AI debug view; R restarts after a clear or after the great wolf falls (when the player is defeated, the room reloads by itself after 1.2 s); Enter on the CLEARED screen enters the boss room.

## Checks

From this folder in Git Bash (`CLAUDE.md`, Project context, has the full list and rates):

```bash
./scripts/run-test.sh test_boss_rules.gd 60          # also 30 and 144
GODOT_PROJECT=teach/solution ./scripts/run-test.sh ex1_sequence.gd 60   # must pass
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh ex1_sequence.gd 60   # must fail on an assertion
```

`scripts/run-test.sh` line 6 holds the path to Godot on my machine; change it to yours.

## The film

Narrated by Liam (AI voice), made with Brutalist's godot-walkthrough workflow: Explain, Show, Try.

- **Link:** https://drive.google.com/file/d/1r3ABCyqOkBJFEyfasC1HupXJYuYKlIWC/view?usp=sharing
- **File:** `claude-liam-walker-magic-zhefan-walkthrough.mp4` — 10:23 (623.47 s), 3840×2160, 30 fps, 46,210,924 bytes
- **SHA-256:** `852346b5b842d17d16505c01881235a607db8ec0adc2fdf8c948da260c70a93f`
- **Game source shown:** `35bd9807` (the game's last change is `e07a93c3`). Gameplay is real capture from scripted input, labelled on screen with the revision; replays and held frames are labelled.
- **Records:** `youtube/claude-liam-walker-magic-zhefan-walkthrough/` (beat sheet, script, prompts, coverage, capture and fact-check records, gate reports). The MP4 is not in git.
- The film says the cost was not re-measured after the chase and the armour; it was re-measured afterwards on the final game (`TEST-REPORT.md`, last section).

## Known limitations

- A still player far away, casting on every cooldown, kills the great wolf during its gold wind-up, before its lunge (the numbers, not the tree; balancing is for the final project).
- Both wolves slide on one run frame; a run cycle is planned for the final project.
- The rock blocks only sight; the player and fireballs pass through it.
- The film's outro is silent: the toolkit copy has no outro jingle asset.
