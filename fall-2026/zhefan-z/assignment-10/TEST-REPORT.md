# TEST-REPORT — Assignment 10: finishing The Little Flame Witch

Written 2026-12-12 by Claude Code (agent) from the committed logs, `HANDOFF.md` and Zhefan's committed records only.
Every number is copied from the log or record cited next to it. Zhefan's play checks are theirs, from `PLAYTEST-*.md`
and the dated revisions of `CHANGE-BRIEF.md`; nothing here says they did or saw something those files do not say.
The Assignment 9 report is kept unchanged below the divider at the end.

- **Revision:** branch `zhefan-z/assignment-10`. The game's code last changed in `6a37a5646` (revision 6); `49e38a7f9`
  rewrote four tests; `8a47dbc89` added the export preset. Later commits change documents and records only. The
  submitted SHA is the commit this report is in or a later documents-only commit.
- **Engine:** Godot 4.7.2-stable, official build `ed1daf0bf` (first line of every log).
- **Renderer:** Forward+, the default: `walker-magic-zhefan/project.godot` sets no rendering method, and no A10 commit
  set one. The exported game reports `Vulkan 1.4.351 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 5060
  Laptop GPU` (`logs/a10-run6/export/launch_stdout.log`).
- **OS:** Windows 11 Home (Godot reports `Windows 10.0.26300`); AMD Ryzen 9 8945HX; commands in Git Bash.
- **Date:** 2026-12-12.
- **Wrapper:** `scripts/run-test.sh`, headless with `--fixed-fps <rate>`; a run fails on a non-zero exit or any
  `SHADER ERROR`, `SCRIPT ERROR`, `Failed loading resource`, `Failed to load resource` or `Parse Error` line. Every
  run sets `APPDATA=E:/7270/scratch-appdata` (the save backstop, `CLAUDE.md`, Save tests).
- **Full rerun:** `bash scripts/run-all.sh <folder>` runs every suite at its rates, the audits, the six teach checks and
  hashes the real save folder before and after (`SUMMARY.txt` in each folder).
- **Shaders:** `git log 00e171313..HEAD -- walker-magic-zhefan/shaders` is empty; `git diff --stat` of that folder
  printed nothing after every session.

## Update, 2026-12-12 evening: the exported game played, the AI checked by a person

*Added after run 6 by Claude Code (agent) from `PLAYTEST-2026-12-12.md`, third session (Zhefan's record, written up
by claude.ai from Zhefan's words). The rows below that say "pending" for these items were true when written; this
update supersedes them.*

- **Export: played by Zhefan.** Zhefan played `build/windows/walker-magic.exe` (the run-6 release export, SHA-256
  `82ad37c2…afeb3`) by double-clicking it, sound on: a full session by keyboard from the title to the end screen,
  pausing, resuming and quitting; quitting, relaunching and seeing the best time on the title. **State: export-ready,
  verified by a person** (the run-6 evidence in section 5, plus this play).
- **The human check of the AI: done.** Zhefan's words: "standing at the edge of its sight, it reacted as I expected;
  hiding behind the rock after a hit and coming out while it was still chasing, it reacted as I expected."
- **Revision 6 played:** the tips card, both cooldown bars readable, a dash through a lunge, INTERRUPT! and ARMOURED;
  with the sound off, the warnings and the lunge still readable.
- **The whole game, layer by layer, and where Zhefan saw each in the exported game** (third session):

  | Layer | Where it shows | Seen by Zhefan |
  |---|---|---|
  | Generated art and sound (A2: Gemini sprites, Lyria music, Stable Audio effects) | every scene | "the music, sound effects … animations" |
  | The A3 Blender props (rock, crystal, chest) | the 3D cave behind both rooms and the title; the 3D Gallery | "the 3D cave behind the play"; "the 3D Gallery's rock stopping me" |
  | 3D collision | the 3D Gallery's box collider on the rock | "the 3D Gallery's rock stopping me" |
  | Shader and material (A5) | the hurt tint on the witch | "the hurt flash" |
  | Particles (A6) | the fireball's trail and impact | "fireball particles" |
  | Animation wired to actions (A7) | the witch's clips, the wolves' lunge and run cycle, the torch flicker, the embers | "animations, torches and embers" |
  | The behaviour tree (A9) | the great wolf | the full fight, dying on purpose, the AI checks above |
  | The front door, persistence, revision 6 (A10) | title, pause menu, story scenes, tips card, end screen, best time, dash, bars, feedback | all named in the session |

- **Pitch ledger:** the Windows export is **delivered and played by Zhefan**; the counts stay 4 delivered, 4 changed,
  3 dropped.
- **The clean clone:** run after this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note. The films: made in run 7 and
  published (section 1, Films).
- **A design observation from Zhefan's play, Zhefan's words:** "If you hide behind the rock and wait for the cooldowns,
  the best time gets longer. To get a good time you have to combine the skills (dash, interrupt, reading the armour),
  not just hide." Supporting evidence, measured by scripts, not by a person: the run-5 audit `audit_hide_and_shoot` (900 ticks, `logs/a10-run5/after-hiding-rewrites/`): standing at the far
  side or behind the rock never wins (wolf HP 10 after 21 casts at 30 fps and 22 at 60 and 144, the logs' `casts` field), and standing on the open floor
  clicking does not win either (wolf HP 2, player HP 1 at 60). The input-only fights that do win peek out and step back
  behind the rock: `tests/save_fight.gd`'s "fast" fight falls on tick 631 (10.52 s) and its "slow" one on 775 (12.92 s);
  the same "fast" fight fell on 451 (7.52 s) before revision 5, when fireballs still crossed the rock (HANDOFF runs 4
  and 5).

## 1. The Use It checks

| Check | State | Evidence |
|---|---|---|
| **Clean clone** | Run after this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note | — |
| **Teaching package** (`teach/`) | Unchanged since A9; behaves as in A9 | `git log 00e171313..HEAD -- teach` is empty. Solution `ex1` 4/0, `ex2` 4/0, `ex3` 3/0; starter `ex1` 4/3, `ex2` 4/3, `ex3` 3/1, each on assertions with no `SCRIPT ERROR` (`logs/a10-run6/after-rewrites/SUMMARY.txt`) |
| **Renderer unchanged** | Forward+ throughout | header above; export preset `export_presets.cfg` (no renderer override); launch log |
| **The AI element's tests at their time modes** | 0 failures at 30, 60 and 144 | section 2 |
| **The audits, before and after each fix** | Kept side by side | section 4 |
| **Zhefan's play against the great wolf** | Done for A9 and runs 3 and 5, and with revision 6 in the exported game | `PLAYTEST-2026-12-09.md` (two sessions), `PLAYTEST-2026-12-12.md` (three sessions) |
| **Persistence tests** | 7 suites, 0 failures | section 2 |
| **Quit and relaunch** | Done by Zhefan | `PLAYTEST-2026-12-12.md`, first session: "quit and relaunch showing my best time" among the checks where they found no problems |
| **The whole game** | Title to end screen by input only: `test_session` 9/0 | section 2; played by Zhefan in the editor's window (both 2026-12-12 sessions) |
| **The menu by keyboard** | `test_title_menu` 13/0, `test_pause_menu` 11/0, `test_end_screen` 7/0, `test_story_scenes` 10/0, `test_tips_card` 7/0 ×3 | section 2 |
| **Export** | **Release exported and launched by Claude Code; played by Zhefan** (`PLAYTEST-2026-12-12.md`, third session) | section 5 |
| **Frame budget** | Measured; inside budget | `PERFORMANCE.md` |
| **Pitch ledger** | 11 items: 4 delivered, 4 changed, 3 dropped; 4 additions | section 7 |
| **Human playtests by others** | None in A10; A9's tryout by Zhefan's roommate (exercise 1, `teach/TRYOUT-2026-12-09.md`) | — |
| **Films** | **Made (run 7); watched in full by Zhefan** (`HANDOFF.md`, run 8); game source `57df00642` | Walkthrough: https://drive.google.com/file/d/1AvSvpwNFQT6uH3NsqBl5T6zf4u44OL7i/view?usp=sharing — `claude-liam-walker-magic-zhefan-a10-walkthrough.mp4`, 524.733 s, 165,670,609 bytes, SHA-256 `49a7770bd8d163708493c3d5e918ba0e2932e22de65b7904a46a16573d117fd5`. GDD: https://drive.google.com/file/d/1fMRTd4MkZHs4bJi0tluq_VrRnNg5cT71/view?usp=sharing — `claude-liam-walker-magic-zhefan-a10-gdd.mp4`, 667.700 s, 85,266,482 bytes, SHA-256 `ba74f8d53c6e01be88f46205b030df9e8971fa9f35eb45b3a70806520aff0f76` |

## 2. Every suite, final counts

From `logs/a10-run6/after-rewrites/SUMMARY.txt` (90 runs: 80 test runs, 4 audit runs, 6 teach runs), confirmed by
the run-6 end rerun (`logs/a10-run6/end/SUMMARY.txt`). Each line is `WALKER TESTS: <checks> checks / <failures>
failures` from the suite's log; 0 wrapper error lines in every run. The real save folder (96 files) was byte-identical
before and after.

| Suite | Rates | Checks / failures | Since |
|---|---|---|---|
| a3_assets | 60 | 22 / 0 | A3 |
| audio | 60 | 13 / 0 | A2 |
| cast | 60 | 11 / 0 | A2 |
| flow | 60 | 14 / 0 | A2 |
| player | 60 | 11 / 0 | A2 |
| sound_triggers | 60 | 11 / 0 | A2 |
| wolf | 60 | 13 / 0 | A2 |
| materials | 60 | 32 / 0 | A5 |
| fireball_impact_config | 60 | 54 / 0 | A6 |
| fireball_trail_config | 60 | 32 / 0 | A6 |
| hurt_tint | 30, 60, 144 | 17 / 0 | A5 |
| fireball_impact | 30, 60, 144 | 14 / 0 | A6 |
| fireball_trail | 30, 60, 144 | 20 / 0 | A6 |
| clip_run | 60 | 17 / 0 | A7 |
| clip_lunge | 60 | 18 / 0 | A7 (one assertion rewritten, `9e53dad52`) |
| clip_flicker | 60 | 12 / 0 | A7 |
| anim_structure | 60 | 11 / 0 | A7 |
| pin_behaviour | 30, 60, 144 | 16 / 0 | A7 (the small wolves' pin, unchanged) |
| anim_edges | 30, 60, 144 | 25 / 0 | A7 |
| afterimage | 30, 60, 144 | 6 / 0 | A7 |
| state_transitions | 30, 60, 144 | 17 / 0 | A7 |
| boss_rules | 30, 60, 144 | 36 / 0 | A9 (six assertions rewritten `e89ff9546`, expectations `a97dc9b69`) |
| boss_debug | 30, 60, 144 | 20 / 0 | A9 |
| boss_structure | 60 | 12 / 0 | A9 |
| boss_entry | 60 | 12 / 0 | A9 (one assertion rewritten, `e89ff9546`) |
| boss_hysteresis | 30, 60, 144 | 7 / 0 | A10 run 2 |
| boss_pause | 30, 60, 144 | 8 / 0 | A10 run 2 |
| boss_rock_sight | 30, 60, 144 | 12 / 0 | A10 run 3 |
| save_missing | 60 | 5 / 0 | A10 run 2 |
| save_corrupt | 60 | 15 / 0 | A10 run 2 |
| save_newer | 60 | 10 / 0 | A10 run 2 |
| save_roundtrip | 60 | 7 / 0 | A10 run 2 |
| save_unwritable | 60 | 7 / 0 | A10 run 2 |
| save_isolation | 60 | 7 / 0 | A10 run 2 (asserts the real save folder unchanged) |
| save_pause_time | 60 | 5 / 0 | A10 run 3 |
| title_menu | 60 | 13 / 0 | A10 run 3 |
| pause_menu | 60 | 11 / 0 | A10 run 3 |
| story_scenes | 60 | 10 / 0 | A10 run 3 (key sequence rewritten, `49e38a7f9`) |
| end_screen | 60 | 7 / 0 | A10 run 3 (key sequence rewritten, `49e38a7f9`) |
| gallery | 60 | 6 / 0 | A10 run 3 (5 → 6 checks, `45e4b4352`) |
| session | 60 | 9 / 0 | A10 run 3 (key sequence rewritten, `49e38a7f9`) |
| boss_cooldown | 30, 60, 144 | 9 / 0 | A10 run 4 (one assertion rewritten, `49e38a7f9`) |
| rock_hiding | 30, 60, 144 | 11 / 0 | A10 run 5 |
| dash | 30, 60, 144 | 14 / 0 | A10 run 6 |
| move_feedback | 30, 60, 144 | 4 / 0 | A10 run 6 |
| tips_card | 30, 60, 144 | 7 / 0 | A10 run 6 |

Commands: `APPDATA=E:/7270/scratch-appdata ./scripts/run-test.sh test_<suite>.gd <rate>` from this folder (the A7
edge suites with a 300 s timeout, `CLAUDE.md`). The A10 tests drive the game only through `Input.parse_input_event`
and mouse events and read only what the test contract allows (`CHANGE-BRIEF.md` section 2). One accepted exception:
`test_boss_hysteresis` sets `player.invulnerable = 30.0` as a fixture to reach the 60–72 px band (revision 2).

**Mutations** (each planted, run, caught, restored; logs beside each run):

| Run | Mutation | Caught by |
|---|---|---|
| 2 | `CHASE_RESTART := 60.0` (no hysteresis) | `test_boss_hysteresis` 7 / 5 |
| 2 | the great wolf `PROCESS_MODE_ALWAYS` (ticks while paused) | `test_boss_pause` 8 / 4 |
| 2 | a newer save version treated as valid | `test_save_newer` 10 / 8 |
| 2 | the boss room sets the default save path itself | `test_save_isolation` 6 / 2 (a stray file appeared in the scratch `user://` only) |
| 2 | one hash in the real-folder manifest changed | `test_save_isolation` 7 / 1 |
| 3 | the rock without its body layer | `test_boss_rock_sight` 12 / 8 |
| 3 | Space back in `ui_accept` | `test_title_menu`, `test_pause_menu` 11 / 2, `test_end_screen` 7 / 1 |
| 3 | a story scene unpauses on its closing tick | `test_story_scenes` 10 / 1 |
| 3 | the gallery's rock collider disabled | `test_gallery` 5 / 2 |
| 4 | the boss room does not set the longer interval | `test_boss_cooldown` 9 / 2 |
| 6 | the dash does not protect | `test_dash` 14 / 1 (HP 5 → 3) |
| 6 | no ARMOURED text | `test_move_feedback` 4 / 2 |
| 6 | no tips card | `test_tips_card` 7 / 4 |

Logs: `logs/a10-run2/mutation-*.log`, `logs/a10-run3/mutation-rock-without-layer-7_60fps.log`,
`logs/a10-run3/front-door-mutations/`, `logs/a10-run4/mutations/`, `logs/a10-run6/mutations/`.

**Assertions changed in A10, each approved by Zhefan before it was committed, old and new values in the commit and
in HANDOFF:** six A9 boss assertions for the rock that stops the wolf (`e89ff9546`); boss-room expectations for the
doubled interval (`cb9e651ab`) and for the rock stopping fireballs (`a97dc9b69`); `test_clip_lunge`'s patrol
visibility for the run cycle (`9e53dad52`); four key sequences or checks for revision 6's tips card and fireball bar
(`49e38a7f9`). Two of those four (`test_end_screen` and the level-1 cue in `test_boss_cooldown`) were approved after
Claude Code stopped on them: revision 6 named only the story and session tests (HANDOFF, run 6).

## 3. Predictions and failure cases (`CHANGE-BRIEF.md` section 7)

| Prediction or failure case | What happened | Evidence |
|---|---|---|
| **P1** Hiding behind the rock after a hit: the wolf stands at or on her for the rest of the 180 ticks without attacking | **Did not hold** on the A9 code: it walked into the rock, saw through it from inside and attacked (wind-up at tick 96 from 143 px; from hiding, tick 70 from 118.5 px). After the fix (revision 3, the rock stops its body and blocks sight from inside) the prediction's behaviour holds: CHASE for 180 ticks, then PATROL, no attack | section 4 |
| **P1b** Standing exactly at 160 px | It winds up at tick 0 and the branch is committed for 109 ticks, so the boundary cannot flicker; the 60 px chase-stop distance could, and got the 60/72 px hysteresis | audit `at_160` (HANDOFF run 2); `test_boss_hysteresis` |
| **P2** Without the test-mode rule, the boss tests would save through game code | Saving is opt-in (only the title's Start sets the path). The mutation where the room sets the path itself wrote a stray file into the scratch `user://`, caught by `test_save_isolation`; the backstop kept the real folder unchanged | mutation `room-sets-default-path` |
| **P3** Files a fresh-clone import creates | Run after this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note | — |
| **P4** Without templates: release fails naming the 4.7.2 template path; pack succeeds | **Held.** `--export-release` exit 1: "Cannot export project with preset "Windows Desktop" due to configuration errors", naming `.../export_templates/4.7.2.stable/windows_debug_x86_64.exe` and `windows_release_x86_64.exe` (message in Chinese, the editor's locale); `--export-pack` exit 0, 6,191,668 bytes | `logs/a10-run6/export/no_templates_release.log`, `no_templates_pack.log` (run with `APPDATA` pointed at an empty folder) |
| **F1** A boss test records a best time into the real `user://` | Did not happen: the real folder byte-identical before and after every full rerun (86 → 88 → 96 files over the runs; the new files are Godot's own logs and shader caches, appearing between runs) | `test_save_isolation`; each `SUMMARY.txt` |
| **F2** On Windows, renaming the tmp over an existing save leaves only the tmp | Did not happen: the rename over an existing file works and leaves no tmp; over a read-only file it fails, the old content stays and the code removes the tmp. Whether the replace is atomic is not known | `test_save_roundtrip`, `test_save_unwritable`; HANDOFF run 2 |
| **F3** No menu button has focus after returning | Did not happen: focus on Start after every scene start and after returning from a game or the end screen; on Resume when the pause menu opens | `test_title_menu`, `test_pause_menu`, `test_end_screen`, `test_session` |
| **F4** Pausing during a wind-up changes its length | Did not happen: paused mid-telegraph, the wind-up still gets its 45 unpaused ticks at 30, 60 and 144; paused ticks do not count in the fight's time | `test_boss_pause`, `test_save_pause_time` |
| **F5** The pack ships `tests/`, `teach/`, `youtube/` or logs | Those never shipped; the first pack shipped other unwanted files (17 `previews/` scenes, two `showcase3d` experiment scenes, the audio and sprite edit-log JSONs). Fixed in the preset; the third pack is clean | section 5 |
| **F6** The run cycle changes more than the animation in the small wolf's pin | **Prediction wrong**: the A7 pin records no animation, so nothing needed re-pinning; `test_pin_behaviour` 16/0 at every rate throughout. What changed was one `test_clip_lunge` assertion (which node shows during patrol), approved after Zhefan's look check | revision 1; `9e53dad52` |
| **F7** The level-1 backdrop changes a node path or a tick of the A7 pin | Did not happen: every suite equal line for line before and after `b0ebc6eb9` | HANDOFF run 5 |
| **F8** The backdrop makes sprites hard to read or costs too much | Frame time: the backdrop costs about 0.35 ms GPU per frame at 640 × 360 (`PERFORMANCE.md`). Contrast (my pixel method, not A7's): mage 2.62 → 2.64 against the cave, the gold telegraph 2.58–2.59, the fireball 9.58 → 7.62 (HANDOFF runs 4 and 5). Zhefan found no readability problems in their second session | `PERFORMANCE.md`; `PLAYTEST-2026-12-12.md` |
| **F9** A story scene left open lets the tree tick or moves the player | Did not happen: with a scene open, holding D for 90 frames and moving the mouse move nobody, and the room tick stays 0; the same for the tips card at 30, 60, 144 | `test_story_scenes`, `test_tips_card` |

## 4. Inspect-and-revise cycles

Each started from an observation, went into a dated revision of `CHANGE-BRIEF.md` written from Zhefan's decision, and
ended with every suite rerun.

1. **A9 playtest → the chase** (A9, kept for the record): far away they could hit the wolf freely, and both wolves slid
   on one frame (`PLAYTEST-2026-12-09.md`). Chase: `f305e33d1`, `91e99346e`. The run cycle was deferred to A10.
2. **Run 1's inspection → revision 1** (`2023fc6a7`): no read-only state, a chase-stop boundary with no margin, the
   saving rules. Built in run 2 (`0959c0344`, `e868a4379`).
3. **The audit and the rock.** Run 2's audit (`audit/audit_hide_after_hit.gd`) showed P1 did not hold. Revision 2
   (`326b8c5eb`): fix the sight. The sight fix alone (`logs/a10-run3/fix-check/`) still let the wolf attack (wind-ups
   at 116 and 90), and an A9 assertion would change, so Claude Code stopped. Revision 3 (`cf593463b`): the rock stops
   the great wolf's body. Built `fc0919d74`; six A9 assertions rewritten with approval `e89ff9546`.

   | Audit `hide_after_hit` (60 fps) | Result | Log |
   |---|---|---|
   | before (A9 code) | TELEGRAPH at 96 (hide after hit), at 70 (hit from hiding); player ends at 1 HP | `logs/a10-run2/audit_hide_after_hit_before-hysteresis_60fps.log` |
   | sight from inside only | TELEGRAPH at 116 and 90 | `logs/a10-run3/fix-check/` |
   | rock stops the wolf (final) | CHASE 180 ticks, then PATROL; no attack | `logs/a10-run3/audit_hide_after_hit_rock-stops-wolf_60fps.log` |

   A variant where the lunge passes the rock was measured and not taken: it failed the seeded-pause check at 144 fps,
   unexplained (`logs/a10-run3/experiment-lunge-passes-rock/`).
4. **First A10 playtest → revision 4** (`e70b6a762`, `83c66cfaf`): the A3 assets missing from the levels, the gallery
   unclear, the rock looking like a door, too easy. Interval doubled in the boss room (`8cfb1847a`, `cb9e651ab`), the
   gallery line (`45e4b4352`), the cave backdrop and the rock from `rock.glb` (`99576a30e`).

   | Audit `hide_and_shoot`, DEAD tick at 60 | Run 4 before | Run 4 after the interval | Run 5 after the hiding rock |
   |---|---|---|---|
   | far side (player 60) | 258 | 438 | never: wolf HP 10, 22 casts stopped by the rock |
   | behind the rock (265) | 211 | 391 | never: wolf HP 10 |
   | open floor (360) | 203 | 405 | not won: wolf HP 2, player HP 1 |

   Logs: `logs/a10-run4/audit-before/`, `logs/a10-run4/after-interval/`, `logs/a10-run5/after-hiding-rewrites/`.
5. **Zhefan's look check of run 4 → revision 5** (`4938d3b79`, addendum `d61abd7af`): the rock as a hiding place
   (`bfa1a413e`, `a97dc9b69`), the run cycle redone from the lunge's poses (`72d0cfe97`), the look in all three scenes
   (`8ee902143`, `b0ebc6eb9`, `7fb24ffc5`).
6. **Second A10 playtest → approval and revision 6** (`6626d938b`, `9e53dad52`, `da826aab7`): hiding, the look, level
   1's cave, the title and the run cycle found fine; the game "reads well but plays thin". Dash, feedback text, two
   bars, tips card (`6a37a5646`, `49e38a7f9`). **Not yet played.**

## 5. Export

- **Preset** `walker-magic-zhefan/export_presets.cfg` (`8a47dbc89`): one preset, "Windows Desktop", release, no
  credentials, codesign off, `.pck` beside the `.exe`. Exclude filter: `tests/*, teach/*, youtube/*, logs/*,
  screenshots/*, audit/*, *.md, previews/*, showcase3d/hint_experiment.tscn, showcase3d/material_compare.tscn,
  *edit-log.json`. `build/` is in `.gitignore`. Templates: installed by Zhefan (Windows x86_64); copied read-only into
  the scratch `APPDATA` so every export ran with the backstop on.
- **Pack listing** (`tools/pck_list.py`, pack format 4; `logs/a10-run6/export/pack_{1,2,3}_listing.txt`):

  | Pack | Files | Verdict |
  |---|---|---|
  | 1 | 266 | **Wrong**: shipped `previews/` (17), two `showcase3d` experiment scenes, edit-log JSONs |
  | 2 | 238 | `assets/sprites/edit-log.json` still shipped |
  | 3 | 237 (6,169,352 bytes of content) | **Right**: nothing from `tests/`, `teach/`, `youtube/`, `logs/`, `screenshots/`, `audit/`, no `.md` |

  Must ship, present in pack 3: every game scene (`game/` main, level 1, boss room, title, gallery; `features/`,
  `effects/`, `ui/`, `showcase3d/prop_room`); `chest.glb`, `crystal.glb`, `rock.glb` (imported); the six portraits;
  the music loop and five sound effects; the five shaders in `shaders/`. `design/`, `docs/`, `tools/` and `youtube/`
  carry `.gdignore` and are never imported.
- **Release** (`--export-release "Windows Desktop"`, exit 0, `logs/a10-run6/export/export_release.log`; its `.pck`
  lists the same 237 files):

  | File | Bytes | SHA-256 |
  |---|---|---|
  | `build/windows/walker-magic.exe` | 109,127,680 | `82ad37c2864f2bbfbfbf366b3d8296f71c24963a6a0dc3267c5feb05f29afeb3` |
  | `build/windows/walker-magic.pck` | 6,191,668 | `8a1704035109e6ab6057a23263b20d27862e6a9e8b331611838a55a5ce721dbc` |

- **Launch** by Claude Code: `APPDATA=E:/7270/scratch-appdata timeout 120 ./build/windows/walker-magic.exe --quit-after
  300`, a window, exit 0 after 4 s, Forward+ on the RTX 5060, no errors (`launch_stdout.log`, `launch_godot.log`).
- **State claimed: export-ready, verified by Zhefan's play** of this release (`PLAYTEST-2026-12-12.md`, third session;
  the update at the top).

## 6. Frame budget

See `PERFORMANCE.md`. Final game: mean frame 0.65–0.69 ms with the backdrop at 640 × 360 in a window (about 0.35 ms
of it GPU); the great wolf's tree 38–40 µs per agent per frame against the room without wolves (budget 50); the A6
effects 29.1 and 19.7 µs of their own. Not measured: the exported game, 1080p.

## 7. The pitch ledger

The A8 pitch's "will exist" list (`pitch-a8/PROJECT-BRIEF.md`), against the prediction in `CHANGE-BRIEF.md` section 6.
Changed items point to their entry in `FRICTIONAL.md` (A10 section).

| Will exist (A8) | Outcome | Evidence | Against the prediction |
|---|---|---|---|
| Two to three 3D cave levels and the HD-2D camera | **Changed**: two levels, 2D gameplay, a real 3D cave behind both rooms and the title, a following 3D camera, depth of field, fog, lights | `99576a30e`, `8ee902143`, `b0ebc6eb9`, `7fb24ffc5`; FRICTIONAL "The HD-2D cave" | As predicted; the title got the cave too |
| The sprites placed in 3D | **Changed**: in front of the cave; in the gallery the mage walks among the A3 props | `test_gallery`; FRICTIONAL "The HD-2D cave" | As predicted (the gallery mage is a walkable body, not only a billboard) |
| The look (GDD section 10) | **Changed**: DOF, fog, shafts, fire lights, crystals, embers, fireball light, impact sparks, **camera shake**, the fall's burst; A7 and A9 effects kept; hit-stop and the boss title card dropped | run 5 commits; FRICTIONAL "The look" | **Differs**: camera shake was predicted dropped and is built |
| The four story scenes | **Changed**: three scenes, plus a tips card | `test_story_scenes`, `test_tips_card`; FRICTIONAL "Story scenes" | As predicted, plus the tips card |
| The heal spell | **Dropped** (time) | — | As predicted |
| The great-wolf boss | **Delivered** | `test_boss_*`; PLAYTEST files | As predicted, with the rock as a hiding place added |
| Spikes and a rolling boulder | **Dropped** (time) | — | As predicted |
| The chest-and-campfire rest point | **Dropped** (time); the chest is in the 3D Gallery | `test_gallery` | As predicted |
| A title and an end screen | **Delivered** | `test_title_menu`, `test_end_screen`, `test_session` | As predicted |
| The Windows export | **Delivered** by the brief's own condition ("if the release export runs"): exported and launched by Claude Code, exit 0; played by Zhefan (third session) | section 5 | As predicted; played by Zhefan |
| A test report for the slice | **Delivered** | this file | As predicted |

**Counts:** 4 delivered, 4 changed, 3 dropped (11 items).
**Not in the pitch, added:** the wolves' run cycle (A9's known limitation, delivered `72d0cfe97`), the dash, the
read-the-move feedback with the two cooldown bars, and the tips card (revision 6).

## 8. Still pending, or unverified

- **The clean clone:** run after this commit from a fresh GitHub clone; the results are in the PR description and the Canvas note. Done since this section was written: Zhefan's play of the
  exported `.exe` and the films (the update at the top; section 1).
- **Revision 6, played by Zhefan** in the exported game: the tips card, both bars ("readable"), a dash through a lunge,
  "INTERRUPT!" and "ARMOURED" (third session). The controls hint is not named in their record. In the screenshots
  (`screenshots/feel_*.png`) the 10 px bars' dark outline is hard to see against the cave.
- **Human AI check: done** in the third session: "standing at the edge of its sight, it reacted as I expected; hiding
  behind the rock after a hit and coming out while it was still chasing, it reacted as I expected."
- **Not measured:** the exported game's frame time; 1080p; GPU particle cost on the final game; why Effect A's CPU
  price rose from 8.2 to 29.1 µs; why the cost load sees no CHASE.
- **Not known:** whether Godot's rename over an existing save is atomic.

---

*Assignment 9's TEST-REPORT follows, unchanged (divider added 2026-12-12). Its file paths and counts describe the A9
game; the A10 counts above supersede them.*

# TEST-REPORT — Assignment 9: a behaviour tree for the great wolf

Written by Claude Code (agent) from the committed logs and records only. Every number below is copied from the log or
record cited next to it. The Assignment 7 report this file replaces is still in git history at `0f67e4f6`.

- **Source revision:** the game and the tests were last changed in `e07a93c3`; `teach/starter` and `teach/solution`
  were last changed in `acc2af21`. Every later commit changes documents and records only.
- **Engine:** Godot 4.7.2-stable, official build `ed1daf0bf`. Every log's first line reads
  `Godot Engine v4.7.2.stable.official.ed1daf0bf`.
- **Renderer:** Forward+, the default, because `walker-magic-zhefan/project.godot` sets none under `[rendering]`.
  The checks run headless, so they draw nothing; the cost logs record `"renderer":""`.
- **Machine:** Windows, recorded in the cost logs as `"os":"Windows 10.0.26300"` and
  `"cpu":"AMD Ryzen 9 8945HX with Radeon Graphics"`, `"logical_cores":32`. Commands run in Git Bash.
- **Wrapper:** every check runs through `scripts/run-test.sh`, headless with `--fixed-fps` unless noted. A run fails
  on a non-zero exit or on any `SHADER ERROR`, `SCRIPT ERROR`, `Failed loading resource`, `Failed to load resource`
  or `Parse Error` line.
- **Shaders:** after every session, `git diff --stat walker-magic-zhefan/shaders/` printed nothing.
- **Human checks** are Zhefan Zhang's, from `PLAYTEST-2026-12-09.md`, `teach/TRYOUT-2026-12-09.md` and, for the
  walkthrough, my record `teach/WALKTHROUGH-2026-12-09.md`.

## Baseline: 35 runs before and after

There are 21 suites and 35 runs. Every run reports 0 failures, both before the change (the logs as committed in
`acb4804a`) and after it (`logs/walker-magic-zhefan_test_*.log`, from the full run committed in `e07a93c3`). No
count changed:

| Suite | Rates | Checks, before = after |
|---|---|---|
| a3_assets | 60 | 22 |
| audio | 60 | 13 |
| cast | 60 | 11 |
| flow | 60 | 14 |
| player | 60 | 11 |
| sound_triggers | 60 | 11 |
| wolf | 60 | 13 |
| materials | 60 | 32 |
| fireball_impact_config | 60 | 54 |
| fireball_trail_config | 60 | 32 |
| clip_run | 60 | 17 |
| clip_lunge | 60 | 18 |
| clip_flicker | 60 | 12 |
| anim_structure | 60 | 11 |
| hurt_tint | 30, 60, 144 | 17 |
| fireball_impact | 30, 60, 144 | 14 |
| fireball_trail | 30, 60, 144 | 20 |
| pin_behaviour | 30, 60, 144 | 16 |
| anim_edges | 30, 60, 144 | 25 |
| afterimage | 30, 60, 144 | 6 |
| state_transitions | 30, 60, 144 | 17 |

The 13 suites from before Assignment 7 have the same counts in `logs/baseline-before/`. The small wolves' pin
(`test_pin_behaviour`) still passes 16 / 0 at every rate: the change did not move them.

## Technique behaviour: rules R1–R8

`walker-magic-zhefan/tests/test_boss_rules.gd` drives the real game loop. Input comes from `Input.parse_input_event`,
the fireball is cast at a chosen tick, and the generator is seeded. The test never calls the tree's tick.

The result is `WALKER TESTS: 36 checks / 0 failures` at 30, 60 and 144 fps
(`logs/walker-magic-zhefan_test_boss_rules_{30,60,144}fps.log`). The 36 PASS lines, observed values included, are
identical at all three rates, so every tick count is the same at every rate.

| Rule | Assertions | Observed (60 fps log; the same at 30 and 144) |
|---|---|---|
| R1 TELEGRAPH within one tick of the player coming within 160 px and in sight | 3: walk-in within one tick; in range at start, first tick; within 160 behind the rock, no telegraph | walk_in `PATROL@0 x83, TELEGRAPH@83 x45`; behind_rock `PATROL@0 x240` |
| R2 TELEGRAPH lasts 45 ticks, LUNGE the next tick for 24 | 2 | `{"run":["TELEGRAPH",83,45]}`, then `LUNGE@128 x24` |
| R3 (revised) a hit during TELEGRAPH staggers on the hit tick, and that cycle's LUNGE never starts; the next TELEGRAPH is gold and cannot be staggered; afterwards the next can be | 8: stagger on the hit tick; that cycle's lunge never starts; a full 45-tick telegraph after the stagger; first telegraph red and staggered; the next gold and armoured; a hit in it costs 1 HP and does not stagger; a still caster in range is lunged; after the armoured cycle, staggerable again | hit_telegraph `TELEGRAPH@0 x20, STAGGER@20 x40, IDLE@60 x1, TELEGRAPH@61 x45, LUNGE@106 x24`. Armoured: `"clip":"telegraph_armoured"`, `"eye_g":0.8`, `"line_g":0.8`. Hits inside it: `"hits_in_it":[68,92]`, then `"after":"LUNGE"`. Still caster: `{"lunge":["LUNGE",106,24],"player_hurt_tick":116,"wolf_hp":5}` |
| R4 a hit during LUNGE costs HP and does not cancel it | 2 | hit_lunge `TELEGRAPH@0 x45, LUNGE@45 x24, RECOVER@69 x40` |
| R5 RECOVER 40 ticks after LUNGE, and STAGGER 40 | 2 | `RECOVER@152 x40`; `{"run":["STAGGER",20,40]}` |
| R6 (revised) visible beyond range: a seeded pause, then a fast chase; not visible and not hit: patrol | 4 | approach `IDLE@0 x24, CHASE@24 x4, TELEGRAPH@28`; `{"chase_ticks":21,"measured_px_per_s":165.0,"player_run_px_per_s":110.0}` |
| R7 each fireball costs 1 HP; dead at 0, whatever the state | 4 | ten_hits ends `TELEGRAPH@242 x5, DEAD@247 x113`; kill_in_telegraph `DEAD@20`; kill_in_lunge `LUNGE@45 x4, DEAD@49` |
| R8 a hit while patrolling, pausing or chasing starts a chase at once, without line of sight, until R1 or 180 ticks | 8 | provoked_expires `PATROL@0 x38, CHASE@38 x180, PATROL@218`; hit_while_chasing `CHASE@38 x266` (the clock restarts); hit_in_pause `IDLE@40 x7, CHASE@47`; far_shooter reaches R1 alive (`"wolf_hp_then":4`) |
| Unnumbered | 3: every event on its tick; the lunge moves and costs the player 2 HP; the seeded pause gives the same run twice | |

**Other suites:**

| Suite | Result | Log |
|---|---|---|
| `test_boss_structure.gd` | 12 / 0 at 60. Covers the tree as the brief gives it, in priority order; the brief's numbers (`"Telegraph":45`, `"Lunge":24`, `"Recover":40`, `"Stagger":40`, `"hp":10`, `"range":160.0`); one AnimationPlayer on the physics callback; no boss script writing a keyed property; the armoured clip being the telegraph in gold | `logs/walker-magic-zhefan_test_boss_structure_60fps.log` |
| `test_boss_entry.gd` | 12 / 0 at 60. Enter on the CLEARED screen loads the boss room | `logs/walker-magic-zhefan_test_boss_entry_60fps.log` |

The entry log also ends with Godot's exit warnings: `4 ObjectDB instances were leaked` and
`2 resources still in use`. They are not among the wrapper's failure patterns.

**Mutations:** each was planted, run, and then reverted. All exited with failures on assertions; none had a `SCRIPT ERROR`.

| Mutation | Failures | Which | Log |
|---|---|---|---|
| The Sequence forgets its running child | 7 of 21 at 60 | R2 lunge length, R4 ×2, R5 ×2, R7 kill in lunge, the lunge's damage | `logs/mutation-a9-sequence-forgets-running-child_60fps.log` |
| The Selector does not reset the branch it leaves | 1 of 21 at 60 | R3: `{"run":["TELEGRAPH",61,25],"tick_after":"LUNGE"}` | `logs/mutation-a9-selector-no-reset_60fps.log` |
| Line of sight ignores the rock | 3 of 21 at 60 | R1 ×2, R6 behind the rock | `logs/mutation-a9-sight-ignores-rock_60fps.log` |
| The tree is ticked on `_process` | 5 of 21 at 60 | R3 stagger on the hit tick, R5 stagger length, R7 ×3 | `logs/mutation-a9-tree-on-process-clock_60fps.log` |
| No chase after a hit | 8 of 31 at each rate | all eight R8 assertions | `logs/mutation-a9-no-chase-after-hit_{30,60,144}fps.log` |
| The armour is never set | 4 of 36 at each rate | the four armour assertions of R3 | `logs/mutation-a9-armour-never-set_{30,60,144}fps.log` |

The totals differ because each mutation ran against the rules test as it stood then: 21 checks after B3, 31 after
the chase, 36 after the armour. Two failures the brief predicted did not happen. The ray never hits the boss's own
collider: R1 passes in scenario 1. The off debug view shows nothing: in `test_boss_debug`,
`off-by-default-hidden-and-idle` gives `{"ticks_shown_or_working":0}`, and the cost runs had `"debug_view_on":false`.

## Price

`walker-magic-zhefan/tests/cost_boss.gd` uses the Assignment 6 method: 60 warm-up frames, 300 timed frames, three
fresh processes with the cases in rotated order, `--fixed-fps 60` and the debug view off. In the loaded case 4 great
wolves see the player, and each tree ticked 300 times (`"tree_ticks_each":[300,300,300,300]`).

Logs: `logs/walker-magic-zhefan_cost_boss_60fps_run{1,2,3}.log`.

| Run | Empty scene, µs/frame | Room without wolves | Room with 4 wolves | Per agent vs the empty scene | Per agent vs the room without wolves (2 SE) |
|---|---|---|---|---|---|
| 1 | 3.81 | 201.69 | 331.45 | 81.91 | **32.44** (2.48) |
| 2 | 4.49 | 207.95 | 328.34 | 80.96 | **30.10** (2.60) |
| 3 | 4.01 | 204.80 | 326.85 | 80.71 | **30.51** (2.69) |

**Budget: 50 µs (0.05 ms) per agent per frame, on the AMD Ryzen 9 8945HX.** The figure judged against it is the
comparison with the room without wolves: about 30–32 µs per agent, within budget in all three runs.

That is the wolves' own price: the same room, with and without its four wolves, divided by four. The comparison with
the empty scene, 81 µs, also charges the agents for the room itself, which costs about 202–208 µs a frame with no
wolf in it. So that number is an upper bound, not the agents' cost. Judging against the room without wolves follows
Assignment 6, which compared an effect against the same scene with the effect off. Zhefan chose it on 2026-12-08.

The brief's text names the empty-scene baseline. Even the room-without-wolves figure includes each wolf's sprite,
clips and physics, so the tree alone costs less.

These runs were made at `fb91e367`, before the chase (`91e99346`) and the armour (`e07a93c3`); their states seen are
`LUNGE, TELEGRAPH, PATROL, RECOVER, IDLE, APPROACH`. They were not repeated after those changes (see Open).

## Exercise checks

There is one check per exercise, the same file in `teach/starter/tests/` and `teach/solution/tests/`. Each runs
through the real loop, at 60 fps.

| Check | Assertions | Starter | Solution |
|---|---|---|---|
| `ex1_sequence.gd` | stops at a failing condition; telegraph when in range; telegraph never restarts; telegraph, then lunge, then recover | `4 checks / 3 failures`, exit 1 (`logs/starter_ex1_sequence_60fps.log`) | `4 checks / 0 failures` (`logs/solution_ex1_sequence_60fps.log`) |
| `ex2_selector.gd` | nobody in sight: patrols; in range, the attack comes first; one branch acts per tick; a hit during the telegraph staggers | `4 / 3` (`logs/starter_ex2_selector_60fps.log`) | `4 / 0` (`logs/solution_ex2_selector_60fps.log`) |
| `ex3_condition.gd` | in range and in sight: telegraphs; beyond 160: no telegraph; behind the rock: no telegraph | `3 / 1` (`logs/starter_ex3_condition_60fps.log`) | `3 / 0` (`logs/solution_ex3_condition_60fps.log`) |

Every starter failure is on an assertion; the starter logs contain no `SCRIPT ERROR`.

**Each check isolates its exercise.** These runs show it:
- The starter with only the ex1 solution: ex1 4 / 0, ex2 4 / 3, ex3 3 / 1 (`logs/starter-plus-ex1_*.log`).
- The starter with the ex1 and ex2 solutions: ex1 4 / 0, ex2 4 / 0, ex3 3 / 1 (`logs/starter-plus-ex2_*.log`).

**Wrong answers.** These are the brief's typical wrong answers, each imported fresh with 0 error lines
(`logs/teach-wrong-answers/`). Each prints the brief's message:

| Wrong answer | Result | Message | Log |
|---|---|---|---|
| ex1: restart from child 0 every tick | 2 failures | `TELEGRAPH restarted every tick: your Sequence forgets which child was RUNNING` | `logs/wrong-ex1_ex1_sequence_60fps.log` |
| ex2: tick every child | 1 failure | `the boss patrolled and telegraphed in one tick: your Selector must stop at the first child that does not fail` | `logs/wrong-ex2_ex2_selector_60fps.log` |
| ex3: distance only | 1 failure | `the boss telegraphed through the rock: check line of sight, not only distance` | `logs/wrong-ex3_ex3_condition_60fps.log` |

## Debug visualization

Automated: `test_boss_debug.gd`, `20 checks / 0 failures` at 30, 60 and 144 fps
(`logs/walker-magic-zhefan_test_boss_debug_{30,60,144}fps.log`, PASS lines identical across rates). It checks:
- the view is off by default and does no work;
- F3 turns it on (`"on_from_tick":2`) and off again;
- the leaf shown at chosen ticks (Telegraph, Stagger, Lunge, Recover, Patrol, Pause, Chase);
- `every-tick-the-leaf-matches-the-state` gives `{"count":0,"mismatches":[]}`;
- `shows-the-armour-flag` gives `"ticks_showing_armoured":130`, `"wrong":[]`;
- the ray is red behind the rock and green in the open;
- `range-circle-is-160-px` gives `{"radius":160.0}`.

**HUMAN CHECK** (`PLAYTEST-2026-12-09.md`, 2026-12-09): "shows the right leaf over the boss, and ARMOURED during
the gold wind-up." The playtest records nothing by eye about the circle or the ray; only the test covers them.

## In play (HUMAN CHECK)

From `PLAYTEST-2026-12-09.md`, Zhefan's notes:

- **2026-12-08, first playtest:** from far away, the great wolf could be hit again and again, because it reacted only
  inside 160 px. Both wolves slide on one run frame.
- **2026-12-09, second playtest, sound off, several fights:**
  - the chase "comes after me; clear";
  - the red wind-up and the stagger with its flash are clear at normal speed;
  - the gold wind-up can be told apart and jumped away from;
  - behind the rock, the boss goes back to patrolling;
  - the defeat screen appears, and R restarts the fight.

  No change was needed.

## Fresh-clone walkthrough (HUMAN CHECK)

This record is mine (the agent's), not a human's, from `teach/WALKTHROUGH-2026-12-09.md`. I made two runs from a
local clone of this branch at `E:/7270/walk-a9`.

**Run 1:**
- The Windows checkout printed `Filename too long` errors and left out 26,241 files.
- The rest worked once `core.longpaths` was set.
- On the starter, the checks gave `4 / 3`, `4 / 3` and `3 / 1`. With each solution file pasted in, they gave `4 / 0`,
  `4 / 0` and `3 / 0`.
- Six tutorial changes followed: the long-path step, the `GODOT=` line, "among its FAIL lines", the full stub paths,
  the logs note and the F5 description.

**Run 2:**
- The same results.
- The challenge was measured in the clone: without the reset, the next wind-up after the stagger was `TELEGRAPH@62 x24`;
  with it, `TELEGRAPH@62 x45`.
- Five more changes followed, recorded in that file. They are committed in `0f14aed6` and listed in `638b1b56`.
- Not verified end to end: a fresh clone after `git config --global core.longpaths true`.

## Tryout (HUMAN CHECK)

From `teach/TRYOUT-2026-12-09.md`, Zhefan's record:
- **Who:** Zhefan's roommate, who programs but is not in this course.
- **What:** exercise 1, from the tryout package, using only the tutorial.
- **Result:** passed (`4 checks / 0 failures`, from `4 checks / 3 failures`) in about 30 minutes, with no help.
- **Where they were slow:** GDScript syntax, and what the tree nodes return.

They explained all five ideas back. Their explanation of objective 4, which no check covers, matches the challenge.

## Inspect-and-revise cycles

1. **Far-side shooting, then the chase.**
   - **Found:** in the 2026-12-08 playtest, the boss could be hit from far away and never reacted.
   - **Revised:** CHANGE-BRIEF revision 2026-12-08 (`f305e33d`): R6 revised and R8 added.
   - **Built and tested:** `91e99346`. R6 and R8 assertions pass at 30, 60 and 144. Removing the chase fails all 8
     R8 assertions at each rate.
2. **The stagger lock, then the armour.**
   - **Found:** while writing the R8 test, its far-side scenario expected a lunge and never saw one. A player casting
     on every 21-tick cooldown staggers every 45-tick wind-up.
   - **Revised:** CHANGE-BRIEF revision "the stagger lock" (`fb8f6ff4`): R3 revised.
   - **Built and tested:** `e07a93c3`. The still caster is now lunged (`"lunge":["LUNGE",106,24]`). Never setting the
     armour fails 4 assertions at each rate.
3. **The tryout, then three tutorial changes.**
   - **Found:** the roommate found section 3's sentence and note contradictory, was afraid of editing the path, and
     found the `{...}` confusing.
   - **Revised:** `4f1ef0cd`. Section 3's sentence, rewritten by Zhefan; a before/after example for the `GODOT=` line;
     a new part, "How to read a check's output". Its example matches the starter's real ex1 line
     (`{"first_in_range_tick":45,"first_telegraph_tick":-1}`, `logs/starter_ex1_sequence_60fps.log`).

## Open

- **The far-side damage gap.** A still player starting 440 px away (`"start_distance":439.25`), casting on every
  cooldown, kills the boss during its armoured wind-up: far_shooter shows `STAGGER@170 x40, IDLE@210 x1,
  TELEGRAPH@211 x31, DEAD@242`. At 45 ticks, that wind-up would end, and the lunge start, at tick 256.

  The committed check asks only that the wolf reach R1 alive (`"wolf_hp_then":4`), and it passes. A stronger check
  ("the still caster is lunged") was tried and not kept; how much HP would close the gap is not in a kept log. Zhefan
  chose to leave the numbers (10 HP, the A2 damage) for the final project's balancing (`DEBUGGING.md` #8).
- **The one-frame run.** Both wolves slide across the floor on one run frame (playtest 2026-12-08). It is deferred to
  the final project (CHANGE-BRIEF revision 2026-12-08); a run cycle would change the small wolf, which this
  assignment keeps fixed.
- **The price was not re-measured after the chase and the armour.** The three cost runs are from `fb91e367`.

## Price, re-measured 2026-12-12 on the final game

The price was re-measured at `4f69a95f`, on the same machine (`"cpu":"AMD Ryzen 9 8945HX with Radeon Graphics"`,
`"os":"Windows 10.0.26300"`, Godot 4.7.2). The game source is unchanged since `e07a93c3`, so the chase and the armour
are in. The method:

- `walker-magic-zhefan/tests/cost_boss.gd`, unchanged since `91e99346`; since `fb91e367` only a header comment changed (its list of states);
- three cases: an empty-scene control, the room without wolves, and the room with 4 great wolves;
- 60 warm-up and 300 timed frames per case;
- three fresh processes (`COST_RUN=1, 2, 3`, the case order rotated), `--fixed-fps 60`, debug view off.

Logs: `logs/cost-boss-final_run{1,2,3}.log`. The earlier logs, `logs/walker-magic-zhefan_cost_boss_60fps_run{1,2,3}.log`,
are kept as they were.

| Run | Empty scene, µs/frame | Room without wolves | Room with 4 wolves | Per agent vs the empty scene | Per agent vs the room without wolves (2 SE) | `fb91e367`: vs the empty scene | `fb91e367`: vs the room without wolves (2 SE) |
|---|---|---|---|---|---|---|---|
| 1 | 3.69 | 203.43 | 352.94 | 87.31 | **37.38** (2.47) | 81.91 | 32.44 (2.48) |
| 2 | 5.07 | 215.18 | 361.97 | 89.23 | **36.70** (2.67) | 80.96 | 30.10 (2.60) |
| 3 | 4.36 | 221.47 | 346.29 | 85.48 | **31.21** (2.88) | 80.71 | 30.51 (2.69) |

**Verdict: within the 50 µs (0.05 ms) budget per agent per frame in all three runs.** The budget figure is the
comparison with the room without wolves, as in the earlier Price section: 31.21–37.38 µs. It is higher than at
`fb91e367` (30.10–32.44) by about 1 to 7 µs per run. The comparison with the empty scene, 85.48–89.23 µs, also charges
the room to the wolves and remains an upper bound, over 50 as before.

The three new runs disagree with each other by more than their 2 SE: 31.21 against 36.70 and 37.38. The room without
wolves alone also drifted between processes, from 203.43 to 221.47 µs/frame. So part of the rise may be the
machine's state, not the new branches. These runs do not separate the two.

**What the wolves did during the timed frames.** In every run, `"load":{"as_claimed":true,...}`:

- `"wolves":4`, `"tree_ticks_each":[300,300,300,300]` and `"debug_view_on":false`;
- `"states_seen":["LUNGE","TELEGRAPH","RECOVER","IDLE","PATROL","CHASE"]`. CHASE is the chase branch, and IDLE is the
  seeded pause before it.

At `fb91e367` the states were `LUNGE, TELEGRAPH, PATROL, RECOVER, IDLE, APPROACH`; APPROACH is the branch the chase
replaced.

The armour: its flag is written to the blackboard and read by "Hit while telegraphing?" on every tick
(`great_wolf.gd:173`, `great_wolf_tree.gd:48`), so that cost is in these figures. But the test casts no fireball, so
no STAGGER, no armoured (gold) telegraph and no hit-triggered chase happened in the timed frames. Exercising them
would need a change to `cost_boss.gd`, which this re-measure kept unchanged.

The film (game source `35bd9807`) was made before this re-measure and says the cost was not re-measured; this section
supersedes that.

**Nothing else changed.** The full suite was run once more at `4f69a95f`, through `scripts/run-test.sh`: the 35
baseline runs and every boss suite at its rates (boss_rules and boss_debug at 30, 60 and 144; boss_structure and
boss_entry at 60). All 43 runs exited 0 with 0 failures. The counts are the same as above, and boss_rules is 36 and
boss_debug 20 at every rate.

Against the committed logs, the only differences are Godot's exit-warning counts (`ObjectDB instances were leaked`,
`resources still in use`) and the timing figure in `test_fireball_impact_config`'s `cpu-price` observation. No check
line changed. The re-run's logs and a one-line-per-run summary are in `logs/recheck-2026-12-12/`. The committed
`logs/walker-magic-zhefan_test_*.log` were left as committed.
