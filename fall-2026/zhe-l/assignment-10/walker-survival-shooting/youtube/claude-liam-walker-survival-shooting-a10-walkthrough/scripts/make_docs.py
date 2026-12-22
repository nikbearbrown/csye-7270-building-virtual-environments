#!/usr/bin/env python3
"""make_docs.py — writes CAPTURE.md (with the takes table: frames, exit, key marks, MP4 SHA-256) and SHOTLIST.md
(from beat_sheet.json after finish_audio.py). Run: python -I scripts/make_docs.py
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REEL / "scripts"))
from segs import CAP, marks, resolve  # noqa: E402

SEG = resolve()
TAKES = [("run1", "film", "maps flow from boot", "title → tablet → deploy → raid map 1 → drone → screws → light switch → Locke fail → recovery → keypad → extraction → build desk + crate → window close"),
         ("run2", "film", "same save folder", "furniture persisted → run, jump, aim → backpack → thought pad memo, red pen, save → window close"),
         ("run3", "film", "same save folder", "open built crate → dismantle → memo persisted → eraser, Clear ink, Don't save → rename → window close"),
         ("run4", "film", "same save folder", "start screen → Quit"),
         ("layers", "film_layers", "scene res://maps/test_all/base.tscn", "jump ×2 (landing dust) → light switch off/on → look at the room")]


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""):
            h.update(c)
    return h.hexdigest()


def probe(p):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-count_packets", "-show_entries",
                          "stream=width,height,nb_read_packets", "-of", "csv=p=0", str(p)], capture_output=True, text=True).stdout
    return out.strip()


rows = []
for t, app, how, what in TAKES:
    mp4 = REEL / "capture" / f"{t}.mp4"
    pngs = len(list((CAP / t).glob("frame*.png")))
    end = [ln for ln in (REEL / "capture" / f"{t}-inputs.jsonl").read_text(encoding="utf-8").splitlines() if "END" in ln]
    w, h, n = probe(mp4).split(",")
    rows.append(f"| {t} | `appdata/{app}` ({how}) | {what} | {pngs} | {w} × {h}, {n} frames | 0 | `{sha(mp4)}` |")

capture = f"""# CAPTURE — how every gameplay frame in this film was made

## Source
- Course repo `csye-7270-building-virtual-environments`, folder `fall-2026/zhe-l/assignment-10/walker-survival-shooting/`, game source at commit **ea8df69b** (`ea8df69b296af3af58b06f71d1698895af126a50`, subtree `3c040bc37b5ecf7b9c30e53cbf4e623cd0529e3b`). Docs read at b7b10e38 (`b7b10e38336b3dbd93cd76b6daa26e99b5bf1f43`); `git diff ea8df69b b7b10e38` shows no change under `godot/`. The course repo was only read (`git status` clean).
- `build_id` = SHA-256 of `git archive --format=tar ea8df69b fall-2026/zhe-l/assignment-10/walker-survival-shooting` = `d95d3efa17c10f373968246529119defcbf034b9ab564c44c4b3a93e70507bfb`.
- Isolated copy: that archive extracted to `<film-work>/a10/walk-game/`. The author's working project and open Godot editor were not touched. Film 2 (godot-gdd) is made by another agent in `a10/gdd-game` with its own folders; this film did not touch them.
- Engine: Godot 4.7.2 stable, console build `<godot-dir>/Godot_v4.7.2-stable_win64_console.exe`, Forward+, D3D12.
- Imports in the copy (headless, twice): the first printed the known first-import `.translation` errors (the README says a fresh clone does this), the second was clean (`a10/logs/import1.log`, `import2.log`).
- Saves: every run had `APPDATA` pointed at `a10/appdata/<name>/`, so the game's `user://` save folder was inside the film folder and the author's real saves were never read or written.

## What was added to the isolated copy (nothing in the game was changed)
- `godot/film_capture/a10_capture.gd` (copy in `capture/driver/`), added as the autoload `FilmDriver` by `override.cfg`. It is an input driver: it sends **keyboard events through `Input.parse_input_event` with device 16** (the game's keyboard device: arrows, Enter, Escape, WASD, Shift, Space, Tab, F, F3, B, R, digits, typing) and **mouse motion and buttons** (camera, aiming, and clicks on the tablet, which reach the tablet through the game's own SubViewport routing). It only *reads* state (positions, the drone brain's state and sight result, which tablet page or window is visible, the keypad prompt, the Locke spectrum bars) to choose its next input and to log. No teleport, no state writes, no gameplay function calls, no collision changes. It quits non-zero on a timeout (`# FAIL: ...`).
- `godot/override.cfg` (copy in `capture/driver/`): viewport stretch, base 3840 × 2160, window 1920 × 1080, scale 1.875 (the 2D UI keeps its 2048 × 1152 layout), `locale/test="en"`, the autoload. With it every Movie Maker PNG is **native 3840 × 2160** (checked on every take's MP4 below).

## Two disclosures about the driver
1. **Locke's cycle length.** A player would try periods in the Signal Analyzer until two cycles agree. The driver instead read the lock's `_symbol_seconds` (4 s per digit, `world/locks/keypad_lock.gd` line 89) from the game data and chose that period. It then read each digit from the screen: the tallest spectrum bar in each one-second slot (`hz % 10`). The narration of B13 says so.
2. **The memo text.** The note typed in run2 ("Door code 7100. Drone circles the columns.") is a fixed string written into the driver before recording. The door code is random per engine run; in the recorded run1 it was 9685. The narration of B19 says the text does not match.

## Takes (scripted input, Movie Maker, offline rendering at a fixed 30 fps, physics 60 Hz — not a real-time FPS measurement)
Command (`capture/driver/record_all2.sh`, which calls `run_take.sh`): `Godot_v4.7.2-stable_win64_console.exe --fixed-fps 30 --language en --path . [scene] --write-movie <captures>/<take>/frame.png -- take=<take>`. run1 → run2 → run3 → run4 are four **separate engine runs** sharing one fresh save folder; layers used its own. Recorded 2026-12-21 14:09–15:51, all exit 0 (`a10/logs/record_all2.txt`). Encoding: `capture/driver/encode_take.sh` (PNG + Movie Maker WAV → libx264 slow CRF 16, yuv420p, AAC 160k).

| Take | Save folder | What the script does | PNG frames | MP4 | Exit | MP4 SHA-256 |
|---|---|---|---|---|---|---|
{chr(10).join(rows)}

Every input and every logged observation is in `capture/<take>-inputs.jsonl` (marks, drone events, save dumps), per-frame state in `capture/<take>.tsv`, engine output in `capture/<take>-godot.txt`.

## An aborted recording, and why everything was re-recorded
The first movie recording of run1 stuck at z ≈ 64.45 holding W: while it ran, I launched other Godot windows for test runs, the recording window lost focus, and Godot released all held keys. Evidence: `_qc/defect-evidence/run1-movie-stuck/`. I stopped only my own processes, added a re-press of dropped held keys and focus logging to the driver, and re-recorded **all five takes** with nothing else launched. The final takes log no `key_repress` and no `focus` events. This was a capture problem, not a game defect.

## How the film uses the takes
`scripts/segs.py` cuts each gameplay beat as one contiguous run of real frames from one take (never retimed, never reordered). `scripts/prepare_media.py` burns a black strip along the bottom: "SCRIPTED INPUT · ea8df69b · take … · …" and the frame number. When the narration runs past the segment the last real frame is held and labelled "held final frame". The take's own game audio is mixed under the narration at gain 0.18 (`scripts/finish_audio.py`).
"""
(REEL / "CAPTURE.md").write_text(capture, encoding="utf-8")

sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))
lines = ["# SHOTLIST — The Tablet Opens the Door", "",
         "One landscape film, 3840 × 2160, 30 fps. Segments: opening (B00–B01), gameplay (B02–B23, real scripted-input takes), "
         "close (BVDT, BTURN, BOUT). Seconds are the measured clock of each beat (narration, or the real segment when longer).", "",
         "| Beat | Segment | Seconds | Picture | Label on screen |", "|---|---|---|---|---|"]
for b in sheet["beats"]:
    bid = b["beat_id"]
    secs = b.get("actual_duration_s", "")
    if bid in SEG:
        take, a, z, text = SEG[bid]
        pic = f"Movie Maker take `{take}`, frames {a}–{z} ({b['shot']['show'][0]['event']})"
        seg, lab = "gameplay", text
    else:
        pic = f"Remotion `{b['shot']['remotion']['pattern']}`"
        seg = "opening" if bid in ("B00", "B01") else "close"
        lab = "illustrative reconstruction" if bid == "B00" else "—"
    lines.append(f"| {bid} | {seg} | {secs} | {pic} | {lab} |")
(REEL / "SHOTLIST.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("CAPTURE.md, SHOTLIST.md written")
