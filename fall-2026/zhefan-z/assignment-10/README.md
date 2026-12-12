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
