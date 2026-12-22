# CAPTURE — The Little Flame Witch, Played From Launch

Agent-written (Claude Code), 2026-12-12, run 7. How the gameplay in this film was captured, what each take shows,
and what the film does not show. Zhefan has not reviewed it.

## Revision

(Agent-written, revised in the same run after the chase take was added.)

- **Game source shown: `57df00642`** (branch `zhefan-z/assignment-10`, HEAD when the captures were made). Its game
  folder, `walker-magic-zhefan/`, is git tree `2cedd9e162d1a23ef0f74f16fd7e491f57d611af`, the same tree as at
  `8a47dbc89`, the last commit that touched the game folder (the export preset). The game's code last changed in
  `6a37a5646` (revision 6). The GDD film (`../claude-liam-walker-magic-zhefan-a10-gdd/`) names the same revision.
- **build_id** (`coverage.json`): `f7f69e504543aad6f51caad64c80d045bed8267965a65347f1d4ab2149167492`. Method, as in
  the A9 film: for the 662 files of `git archive 57df00642 walker-magic-zhefan`, one line `<sha256>  <path>` per
  file, sorted with `LC_ALL=C sort` by path; the build_id is the SHA-256 of that manifest.
- **Engine:** Godot 4.7.2-stable (`ed1daf0bf`), the console binary
  `E:/7270/godot/Godot_v4.7.2/Godot_v4.7.2-stable_win64_console.exe`, Forward+ (Vulkan), RTX 5060 Laptop GPU.
  The captures run the project with this binary, **not the exported `walker-magic.exe`**; Zhefan played the export
  (`PLAYTEST-2026-12-12.md`, third session).

## The isolated copy

`git archive HEAD walker-magic-zhefan` (HEAD = `57df00642`) was unpacked to `E:/7270/scratch-film-a10/copy/`,
outside the repository. The driver (`capture-src/capture_driver.gd`) was copied in as `res://capture_driver.gd` and
the copy imported once headless. Compared with the archive, the copy differs only in the driver, its generated
`.uid`, the `.godot/` cache, and 46 `.import` files Godot rewrote on import. Nothing in the game's scripts, scenes or
assets was changed, and the repository's game folder was never written to.

## The save: a scratch folder, never Zhefan's

`capture-src/capture.sh` exports `APPDATA=E:/7270/scratch-appdata` before starting Godot, so `user://` is
`E:/7270/scratch-appdata/Godot/app_userdata/walker-magic/`. The driver refuses to run unless that is so
(`Fight.backstop_on()`, from `tests/save_fight.gd`). The session take deletes the scratch `best_time.json` first, so
the title shows no best time; it ends with `{"version":1,"best_ticks":608}` in the scratch folder. The relaunch take
reads that file.

The real folder, `C:/Users/lenovo/AppData/Roaming/Godot/app_userdata/walker-magic/`, was hashed after the captures
(96 files) and compared with the list taken at the end of this run's start rerun
(`logs/a10-run7/start/real-userdir-after.txt`): **identical**. Every gameplay label in the film says "APPDATA →
scratch folder · Zhefan's real save untouched".

## The driver

`capture-src/capture_driver.gd` is a `SceneTree` script. It starts the project's main scene,
`application/run/main_scene` (the title), exactly as a launch does, and plays through Godot's normal input path:
key events, mouse motion and left-button events with `Input.parse_input_event` (and `Input.warp_mouse`, so the OS
cursor moves during casts). It reads only what the A10 test contract allows (positions, HP, the great wolf's
read-only getters, the HUD's visible text, the current scene, the focus owner, the story scene's lines, the save file
at the scratch path), to choose its next input. It never ticks the tree, calls a decision, a damage function, a save
function or a button's `pressed` handler, and never moves anything. It logs every input with its frame
(`<take>-inputs.jsonl`), one row per frame (`<take>-ticks.jsonl`) and named moments (`<take>-marks.jsonl`), and
judges its own take at the end (`TAKE <take>: OK | …` in `<take>-result.txt`).

## Recording

```
bash capture-src/capture.sh E:/7270/scratch-film-a10/copy/walker-magic-zhefan E:/7270/scratch-film-a10/work session relaunch chase
```

Each take runs windowed with Movie Maker (`--write-movie f.png --fixed-fps 60`). Movie Maker writes the root
viewport, the game's logical 640×360 canvas (stretch mode `viewport`, integer scale), and the game's own audio
(`f.wav`). The script encodes the frames ×6 nearest-neighbour to 3840×2160 H.264 at 60 fps
(`capture/<take>.mp4`); the WAV is kept as `capture/<take>.wav`. Media stays out of git (`.gitignore`).

| Take | Frames | File | SHA-256 |
|---|---|---|---|
| session | 4319 (71.983 s) | `capture/session.mp4` | `62ce667d8f4ea9593ba1837a77c6b3f0f50e22dadbeec75f48acfbd9e7c46938` |
| session audio | 71.983 s, 48 kHz stereo | `capture/session.wav` | `7d67f0f06cbb51d8a51e59722efd5935c7d4d680c8350cb7a2fe46b4309cddd7` |
| relaunch | 920 (15.333 s) | `capture/relaunch.mp4` | `511bc0e89af4f2efb72c2e0368c87ea555b95a083a50d61b7794a68fb78d7e8f` |
| relaunch audio | 15.333 s | `capture/relaunch.wav` | `01a2f6cba12f7f86b34d5bd0b04b4f7a1c1be0dd2bfd7298d8f087af41f46f72` |
| chase | 2256 (37.600 s) | `capture/chase.mp4` | `91e804ca44a320978c3d355970d5fabfdef10d1921b2c26c7ed995b8dc556103` |
| chase audio | 37.600 s | `capture/chase.wav` | `9cd205738e84e04583db71df9ea3cd1a66cc233bcfaae2e9d1dcdf10b036b5b3` |

All three are 3840×2160 at 60 fps. Before the windowed run, every take was rehearsed headless on the same copy
(`--headless`, same driver): all OK, with the same frame counts. The three windowed takes were then recorded in one
run with the final driver. **Two recordings:** a first windowed recording of session and relaunch was made before
the chase take was written; it was re-recorded so all three come from one driver. The session and relaunch marks of
the two recordings are identical frame for frame and their WAVs are byte-identical; only the H.264 files differ
(first recording: session `dc00f36a…`, relaunch `c85e36db…`, kept outside the repository). The film uses the second.

During each windowed take the driver moves the OS cursor (`Input.warp_mouse`) for casts; the recording is of the
game's viewport only, so the OS cursor is not in the frames; the game's own aim reticle, drawn in the canvas, is.

## What each take shows (from `<take>-marks.jsonl`)

**session** — `TAKE session: OK | frames 4242` (then Quit; the recording ends on frame 4318):

| Frame | Moment |
|---|---|
| 3 | title, focus on Start, no best time |
| 153 / 203 / 248 | Down (focus 3D Gallery), Up (Start), Enter |
| 253, 414 | the opening scene's two lines (X on 403 and 564) |
| 577 | level 1 |
| 758–980 | Esc: pause menu, focus Resume; Down, Down, Up, Up; Enter resumes |
| 1111 | Space over the pit (x 501.5) |
| 1187–1266 | casts at the small wolf; it goes down on 1266 |
| 1585 | CLEARED (HP 5); Enter on 1675 |
| 1682 | the tips card; X on 2012 |
| 2027, 2188 | the before scene's two lines |
| 2349–2777 | she walks right past the rock toward the wolf; it sees her already in range (TELEGRAPH on 2500, she at x 331, wolf at x 479, no chase) and she walks on into the lunge: HP 5 → 3 (2546) → 1 (2656) → 0, "Out of HP" (2777) |
| 2850 | the boss room reloads: HP 5, wolf HP 10, no tips card |
| 2942 / 3182 | F3 on / off |
| 3004, 3041 | red wind-up; the hit on 3041 staggers it (wolf HP 9), INTERRUPT! |
| 3082–3160 | gold wind-up; her hit on 3084 (HP 8, ARMOURED); back behind the rock from 3100; a cast at the rock's edge (x 328, frame 3112) lands on 3129 (HP 7); the lunge from x 474.5 stops at x 392 against the rock; she is not hit |
| 3192, 3200 | red, stagger (HP 6) |
| 3241–3310 | gold; step toward the wolf on 3283, Shift on 3284; she moves 344 → 412 through the wolf at x 392 as its lunge starts (3286); HP stays 5 |
| 3351, 3372, 3413 | red, stagger, gold |
| 3458 | the great wolf falls: Time 10.13 s, Best 10.13 s, NEW BEST (608 ticks) |
| 3518, 3679 | the after scene's two lines |
| 3844 | end screen: Time 10.13 s / Best 10.13 s / NEW BEST, focus on Back to title |
| 4092 | title: "Best time 10.13 s", focus on Start |
| 4314 | focus on Quit; Enter: "Goodbye." and the program exits |

**relaunch** — a new Godot process, the same scratch APPDATA: `TAKE relaunch: OK | frames 843`:

| Frame | Moment |
|---|---|
| 4 | title: "Best time 10.13 s", focus on Start |
| 219 / 266 | focus 3D Gallery; Enter: the gallery |
| 446–596 | D held: she stops against the rock's box collider at x −1.95 |
| 656–716 | A |
| 776 / 783 | Esc: the title, focus on Start |
| 915 | focus on Quit; Enter; the program exits |

**chase** — a third Godot process, the same scratch APPDATA: `TAKE chase: OK | frames 2179` (then Quit; the
recording ends on frame 2255). Level 1 is the same route as the session, without the pause tour, and is not used in
the film.

| Frame | Moment |
|---|---|
| 3 | title, focus on Start (best time 10.13 s from the session take) |
| 48 / 118 / 126 | the opening; Esc; it closes |
| 874 | CLEARED; Enter |
| 921 / 971 | the tips card; Esc |
| 980 / 1030 / 1039 | the before scene; Esc; it closes |
| 1054 | F3 on; hidden behind the rock (x 60 → 291), the leaf reads Patrol |
| 1273 | out from the rock (she at ~335) with the wolf at x 540.5, beyond 160 px |
| 1300 / 1324 / 1348 | seeded pause, Chase (165 px/s), Telegraph at wolf x 494 (159 px); she goes back behind the rock |
| 1393 / 1417 / 1458 | Lunge; Recover at wolf x 392, stopped by the rock; Patrol |
| 1655 / 1681 / 1705 | out again; pause; Chase |
| 1683 / 1714 | her click; the fireball hits (wolf HP 9); she goes back behind the rock |
| 1714–1894 | the hit chase runs on to the rock and stops at wolf x 392.8, 101.8 px from her, inside lunge range: no wind-up |
| 1894 | Patrol again, 180 ticks after the hit |
| 1954 / 1979 / 1986 | F3 off; Esc: paused, focus Resume |
| 2071 / 2119 | Down, Down: focus Title; Enter: the title, focus on Start |
| 2251 | focus on Quit; Enter; the program exits |

The fight is a scripted route, not a person's play. Its 10.13 s (608 ticks) is one scripted run, not a measure of
how a player does.

## Not shown (implemented, not in any take)

So this film is **not a complete walkthrough** (`coverage.json` "scope"):

- M / N mute (`game/controls.gd`);
- R after a clear, in level 1 or the boss room (`game/session_input.gd`, `game/boss_room.gd`);
- the pause menu's Restart and Quit buttons (focus moves over Restart in the session take; neither is pressed);
- the small wolf's growl cancel (A7; tested by `test_wolf` and the A7 pin).

## Sound

Game audio is muted in every gameplay beat except **B08**, which plays capture frames 1090–1599 with Movie Maker's
own recording of the game's sound (the generated music loop and effects from Assignment 2), with no narration over
it; its label says "GAME AUDIO ON" (`capture-src/mix_audio.py`).
