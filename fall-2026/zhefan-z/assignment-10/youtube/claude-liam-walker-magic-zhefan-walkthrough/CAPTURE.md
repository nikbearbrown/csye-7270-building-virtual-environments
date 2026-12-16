# CAPTURE — how the gameplay in the film was recorded

Agent-written (Claude Code), 2026-12-09, for prompt-9 Part B. Every gameplay frame in the film comes from the four
captures below. They are **scripted input, not a human playtest**, and every segment in the film says so on screen.

## Engine and source

- **Engine:** Godot 4.7.2-stable, official build `ed1daf0bf`, the console binary named on `scripts/run-test.sh:6`;
  Windows 11; renderer Forward+ (the default: `project.godot` sets none).
- **Source revision shown:** `35bd9807` (HEAD at capture time). The game folder's git tree there,
  `72566dc528a11465c9d94928c5c62c90dc55d354`, is identical to the one at `e07a93c3`, the last commit that changed
  `walker-magic-zhefan/` (`git rev-parse 35bd9807:./walker-magic-zhefan e07a93c3:./walker-magic-zhefan`).
- **build_id** (`coverage.json`): `7e64e3c22fcb6a11855756011881f7032b0fc7a7cdf719339e265dc1052ee32b`. Method: for
  the 547 files of `git archive 35bd9807 walker-magic-zhefan`, one line `<sha256>  <path>` per file, sorted with
  `LC_ALL=C sort` by path; the build_id is the SHA-256 of that manifest.

## The isolated copy

`git archive HEAD walker-magic-zhefan` was unpacked into a scratch folder outside the repository. The driver
(`capture-src/capture_driver.gd`) was copied in as `res://capture_driver.gd`, and the copy was imported once headless
(`--headless --import`). Compared with the snapshot, the copy differs only in the driver, its generated `.uid`, and
the 40 `.import` files Godot rewrote on import. Nothing in the game's scripts, scenes or assets was changed, and the
repository's game folder was never written to.

## The driver

`capture-src/capture_driver.gd` instantiates the real boss room, `res://game/boss_room.tscn` (the scene Enter loads
from level 1's Cleared screen), and plays one take through Godot's normal input path. It sends key events, mouse
motion and left-button events with `Input.parse_input_event`, as `tests/test_boss_rules.gd` does. It never ticks the
tree, calls a decision, transition or damage function, or moves anything after the first tick.

**Fixtures before the first tick** (the same ones the rules test uses): the player's and the wolf's start x, the
wolf's `rng_seed` (9), and `room.test_mode = true`, so a defeat or restart does not reload the scene under the take.
The capture starts in the boss room scene, not by playing level 1 and pressing Enter.

**The cursor.** In a real window the player aims with `get_global_mouse_position()`, which follows the OS cursor
rather than parsed events. So for each cast the driver also moves the OS cursor to the aim point with
`Input.warp_mouse`, and puts it back where it was when the take ends. Zhefan approved this on 2026-12-09, along
with the agent starting the windowed Movie Maker runs (CLAUDE.md otherwise says Zhefan starts them).

**Each take judges itself.** Every tick a sampler at physics priority 1000 logs the wolf's state, HP, x, armour
and clip, what the debug view shows (`visible`, the leaf, whether the ray is blocked), and the player's x, y and HP
(`capture-src/<take>-ticks.jsonl`). Every input is logged with its tick (`capture-src/<take>-inputs.jsonl`). At the
end the driver checks the take shows what it is for, and quits 1 if not, or if any input was late. Reaching the end
of the take is not success by itself. Each take was rehearsed headless first. The cast tick of
`sight-chase-lunge-hit` (`LUNGE_HIT_CAST = 74`) was chosen from a rehearsal's tick log, so the fireball lands during
the LUNGE.

## Recording

`capture-src/capture.sh` runs each take windowed:

```bash
"$GODOT" --path "$project" --script res://capture_driver.gd --write-movie "$win_d/f.png" --fixed-fps 60 \
	--resolution 3840x2160 -- "$t" "$win_d"
ffmpeg -framerate 60 -i "$d/f%08d.png" -vf "scale=3840:2160:flags=neighbor" -c:v libx264 -preset slow -crf 10 \
	-pix_fmt yuv420p -r 60 "capture/$t.mp4"
```

- Movie Maker is offline rendering: `--fixed-fps 60` gives one frame per physics tick. **It is not evidence of
  real-time frame rate.** Capture frame k shows the state after tick k − 1.
- **Resolution, disclosed.** Movie Maker writes the root viewport, which is the game's logical **640×360** canvas
  (stretch mode `viewport`, integer scale). The 3840×2160 window was clamped to the screen (stretch scale 4). Each
  capture is that 640×360 canvas scaled ×6 with nearest-neighbour to 3840×2160, which is what the game itself shows
  at that size. It is not a native 4K render, and every gameplay segment's label says so.
- **Audio.** Movie Maker also wrote the game's audio (`f.wav`); the film does not use it. Game audio is muted, and
  Liam's narration is the only sound in the body of the film.

| Take | Ticks | Frames | Start (player, wolf) | Inputs | State runs (`capture-src/<take>-result.txt`) | sha256 of `capture/<take>.mp4` |
|---|---|---|---|---|---|---|
| `walk-in` | 300 | 301 | 200, 500 (behind the rock) | F3 6–8; D held 40–126 | PATROL@0 x113, TELEGRAPH@113 x45, LUNGE@158 x24, RECOVER@182 x40, IDLE@222 x1, PATROL@223 x1, TELEGRAPH@224 x45, LUNGE@269 x24, RECOVER@293 x7 | `ef0ea33a…464da0` |
| `red-gold-jump` | 180 | 181 | 360, 500 (in the open, in range) | F3 0–2; cast at 4 (click 6–8); A held 66–140; Space 100–130 | TELEGRAPH@0 x22, STAGGER@22 x40, IDLE@62 x1, TELEGRAPH@63 x45 (armoured), LUNGE@108 x24, RECOVER@132 x40, IDLE@172 x1, TELEGRAPH@173 x7 | `a6f86e9a…fe60241` |
| `far-hit-chase` | 320 | 321 | 60, 500 (440 px, behind the rock) | F3 0–2; 12 casts, every 24 ticks from 4 | PATROL@0 x78, CHASE@78 x81, TELEGRAPH@159 x11, STAGGER@170 x40, IDLE@210 x1, TELEGRAPH@211 x31, DEAD@242 x78 | `2da2fed8…4827eff` |
| `sight-chase-lunge-hit` | 150 | 151 | 380, 600 (in sight, beyond 160 px) | F3 0–2; cast at 74 (click 76–78) | IDLE@0 x24, CHASE@24 x8, TELEGRAPH@32 x45, LUNGE@77 x24, RECOVER@101 x40, IDLE@141 x8, TELEGRAPH@149 x1 | `5af44740…2250760` |

Full hashes are in `coverage.json`. All four results end `OK | … | late inputs 0`. The `far-hit-chase` state runs
match the committed rules log's far-shooter case (`TELEGRAPH@211 x31, DEAD@242`): this is the open far-side gap.

## From captures to the film

`capture-src/build_media.py` builds each gameplay beat's `media/<beat>.mp4` from the hashed captures. It decodes
them to 640×360 with a nearest-neighbour downscale. That is exact up to the capture's own x264 quantisation: each
6×6 block is one colour, and the 4:2:0 chroma blocks never straddle two of them. It then picks frames, scales back
up ×6 with nearest-neighbour, and burns on a label. Segments:

- **real**: real time; output frame j (30 fps) shows capture frame `from + 2j`.
- **slow**: a *labelled replay* at 1/2 to 1/8 speed; frame `from + floor(2j / factor)`.
- **hold**: a *held frame*.

The label names the kind, the take, the capture frames, the revision, "game canvas 640×360, ×6 nearest-neighbour"
and "game audio muted". Each beat's last segment is a held frame that fills out the narration. The clip is exactly
`ceil(narration × 30)` frames, the beat's `render_duration_s`, so the compositor neither retimes nor cuts it (ratio
1.000000). Every segment's output frame range is in `capture-src/media-plan.json`. The real-time segments are the
precondition → input → result intervals at normal simulation speed; replays and holds are outside them, and labelled.

## The Try section's terminal output

Real output, run on 2026-12-09 for the film in a scratch copy: `git archive HEAD teach/starter scripts/run-test.sh`,
imported once. The tracked logs were not touched.

1. Untouched starter: `GODOT_PROJECT=teach/starter ./scripts/run-test.sh ex1_sequence.gd 60` →
   `EXERCISE 1: 4 checks / 3 failures`, exit 1 (`try/ex1-starter-fail.log`).
2. `teach/solution/bt/bt_sequence.gd` copied over the starter's `bt/bt_sequence.gd` (the fix), same command →
   `EXERCISE 1: 4 checks / 0 failures`, exit 0 (`try/ex1-starter-fixed-pass.log`).

The film shows the lines verbatim, with the omitted lines counted on screen.

## Not in this film's inventory

This is a walkthrough of the A9 boss room's behaviour (R1–R8, the armour, the debug view), **not a complete
walkthrough of walker-magic-zhefan**. Not shown:

- level 1 and its small wolves (A1–A7);
- pause;
- the player's defeat screen and the R restart in the boss room;
- the Enter transition from level 1 into the boss room.

The boss room's two planned items (the run cycle and the far-side balance) are `planned` in `coverage.json`.
